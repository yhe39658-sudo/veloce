import 'package:fuzzy/fuzzy.dart';
import '../models/exercise.dart';

/// Status of an exercise match attempt
enum MatchStatus { success, candidates, failure }

/// Result of matching an exercise name
class MatchResult {
  final MatchStatus status;
  final Exercise? exercise;
  final List<Exercise> candidates;
  final String? error;

  const MatchResult._({
    required this.status,
    this.exercise,
    this.candidates = const [],
    this.error,
  });

  factory MatchResult.success({required Exercise exercise}) => MatchResult._(
    status: MatchStatus.success,
    exercise: exercise,
    candidates: const [],
  );

  factory MatchResult.candidates({required List<Exercise> candidates}) =>
      MatchResult._(
        status: MatchStatus.candidates,
        exercise: null,
        candidates: candidates,
      );

  factory MatchResult.failure({required String error}) => MatchResult._(
    status: MatchStatus.failure,
    exercise: null,
    candidates: const [],
    error: error,
  );

  bool get isSuccess => status == MatchStatus.success;
  bool get hasCandidates => status == MatchStatus.candidates;
  bool get isFailure => status == MatchStatus.failure;
}

/// Service for matching exercise names (English or Chinese) to exercises in the database
/// Uses fuzzy matching with typo tolerance for better user experience
class ExerciseMatcherService {
  final List<Exercise> _exercises;
  late final Map<String, Exercise> _nameEnMap;
  late final Map<String, Exercise> _nameZhMap;
  late final Map<String, Exercise> _normalizedIndex;
  // fuzzy 索引构建代价 O(N)，与精确索引一起在构造时一次性建好，
  // 避免每次 matchExercise 对 870+ 动作全量重建（AI 计划导入循环调用）。
  late final Fuzzy<Exercise> _fuzzy;

  /// Synonym mappings for common exercise name variations
  /// Key: normalized input, Value: normalized canonical name
  static const Map<String, String> _synonyms = {
    // Overhead Press variations
    'overheaddumbbellpress': 'dumbbellshoulderpress',
    'overheadpress': 'shoulderpress',
    'overheaddumbbell': 'dumbbellshoulderpress',
    'militarypress': 'barbellshoulderpress',
    'militarydumbbellpress': 'dumbbellshoulderpress',
    // Lateral raise variations
    'dumbbelllateralraise': 'sidelateralraise',
    'lateralraise': 'sidelateralraise',
    'sidelateralraises': 'sidelateralraise',
    // 键会被 _normalize 去掉全部空格后比对，必须写无空格形态才可能命中
    'dumbbellsideraise': 'sidelateralraise',
    // Row variations
    'bentoverdumbbellrow': 'bentovertwodumbbellrow',
    'bentoverrow': 'bentoverbarbellrow',
    'dumbbellrow': 'bentovertwodumbbellrow',
    // Tricep variations
    'tricepdumbbellextension': 'dumbbellonearmtricepsextension',
    'tricepsextension': 'dumbbellonearmtricepsextension',
    'tricepsdumbbellextension': 'dumbbellonearmtricepsextension',
    'overheadtricepsextension': 'standingoverheadbarbelltricepsextension',
    // Bicep variations
    'dumbbellbicepcurls': 'dumbbellbicepcurl',
    'bicepcurl': 'dumbbellbicepcurl',
    'bicepcurls': 'dumbbellbicepcurl',
    // Romanian deadlift variations
    'dumbbellromaniandeadlift': 'romaniandeadlift',
    'rdl': 'romaniandeadlift',
    'dumbbellrdl': 'romaniandeadlift',
    // Squat variations
    'gobletdumbbellsquat': 'gobletsquat',
    'dumbbellgobletsquat': 'gobletsquat',
    // Calf raise variations
    'dumbbellcalfraise': 'calfraiseonadumbbell',
    // Russian twist variations
    'russiandumbbelltwist': 'russiantwist',
    'dumbbellrussiantwist': 'russiantwist',
    // Plank variations
    'sideplank': 'plank',
    'dumbbellsideplank': 'plank',
    // Lunge variations
    'dumbbellwalkinglunge': 'dumbbellrearlunge',
    'walkinglunge': 'barbellwalkinglunge',
    'dumbbelllunge': 'dumbbellrearlunge',
    // Pullover variations
    'dumbbellpullover': 'bentarmdumbbellpullover',
    'dumbbellpullovers': 'bentarmdumbbellpullover',
    // Incline Press variations (词序差异)
    // 值会被拿去 _nameEnMap（键全部无空格）做 containsKey，必须写无空格形态
    'dumbbellinclinepress': 'inclinedumbbellpress',
    // 中文常见「标准 X」叫法（老大文字计划里使用）
    '标准俯卧撑': 'pushups',
    '标准深蹲': 'bodyweightsquat',
    '自重深蹲': 'bodyweightsquat',
    '徒手深蹲': 'bodyweightsquat',
    '深蹲': 'bodyweightsquat',
    '俯卧撑': 'pushups',
    '保加利亚分腿蹲': 'bulgariansplitsquat',
    '保加利亚蹲': 'bulgariansplitsquat',
    '单腿臀桥': 'singlelegglutebridge',
    '行进箭步蹲': 'bodyweightwalkinglunge',
  };

  ExerciseMatcherService({required List<Exercise> exercises})
    : _exercises = exercises {
    _buildIndex();
  }

  void _buildIndex() {
    _nameEnMap = {};
    _nameZhMap = {};
    _normalizedIndex = {};

    for (final exercise in _exercises) {
      // Index by normalized nameEn
      final normalizedEn = _normalize(exercise.nameEn);
      _nameEnMap[normalizedEn] = exercise;
      _normalizedIndex[normalizedEn] = exercise;

      // Also index by sorted words (handles word order differences)
      final sortedWords = _normalizeAndSort(exercise.nameEn);
      if (sortedWords != normalizedEn) {
        _normalizedIndex[sortedWords] = exercise;
      }

      // Index by nameZh if available
      final nameZh = exercise.nameZh;
      if (nameZh != null && nameZh.isNotEmpty) {
        final normalizedZh = _normalize(nameZh);
        _nameZhMap[normalizedZh] = exercise;
      }
    }

    // Step 5 的 fuzzy 索引一并建好（见 _fuzzy 字段注释）。
    //
    // BUG FIX: weight must be < 1.0 because the fuzzy package computes
    // `1.0 - weight` internally. A weight of 1.0 becomes 0.0, which
    // zeroes out ALL scores regardless of match quality.
    _fuzzy = Fuzzy<Exercise>(
      _exercises,
      options: FuzzyOptions(
        keys: [
          WeightedKey(name: 'nameEn', getter: (e) => e.nameEn, weight: 0.99),
          WeightedKey(
            name: 'nameZh',
            getter: (e) => e.nameZh ?? '',
            weight: 0.79,
          ),
        ],
        threshold: 0.4,
        findAllMatches: true,
        isCaseSensitive: false,
        tokenize: true,
        matchAllTokens: false,
      ),
    );
  }

  /// Match an exercise name (English or Chinese) to the exercise database
  Future<MatchResult> matchExercise(String inputName) async {
    if (inputName.trim().isEmpty) {
      return MatchResult.failure(error: 'Exercise name cannot be empty');
    }

    final variants = _normalizedInputVariants(inputName);
    for (final normalizedInput in variants) {
      // Step 1: Exact match on nameEn
      final exactEn = _nameEnMap[normalizedInput];
      if (exactEn != null) {
        return MatchResult.success(exercise: exactEn);
      }

      // Step 2: Exact match on nameZh
      final exactZh = _nameZhMap[normalizedInput];
      if (exactZh != null) {
        return MatchResult.success(exercise: exactZh);
      }

      // Step 3: Check synonym mapping
      final synonymMatch = _checkSynonyms(normalizedInput);
      final synonymTarget = synonymMatch == null
          ? null
          : _nameEnMap[synonymMatch];
      if (synonymTarget != null) {
        return MatchResult.success(exercise: synonymTarget);
      }

      // Step 4: Check sorted word order match (handles "Dumbbell Incline Press" vs "Incline Dumbbell Press")
      final sortedHit = _normalizedIndex[_normalizeAndSort(normalizedInput)];
      if (sortedHit != null) {
        return MatchResult.success(exercise: sortedHit);
      }
    }

    // Step 5: Fuzzy search using fuzzy package (index built once in
    // _buildIndex; see _fuzzy field comment)
    final result = _fuzzy.search(inputName);

    if (result.isNotEmpty) {
      // Re-rank results by token coverage to prevent false-positive matches.
      //
      // The fuzzy package with tokenize=true, matchAllTokens=false gives
      // disproportionately high scores to entries matching only 1 of N tokens.
      // Token coverage = (matched input tokens / total input tokens).
      // We require >= 50% coverage for auto-success.
      final inputTokens = _tokenize(inputName);
      final ranked =
          result.map((r) {
            final coverage = _calculateTokenCoverage(
              inputTokens,
              r.item.nameEn,
            );
            return (result: r, coverage: coverage);
          }).toList()..sort((a, b) {
            // Sort by coverage DESC, then by fuzzy score ASC
            final covCmp = b.coverage.compareTo(a.coverage);
            if (covCmp != 0) return covCmp;
            return a.result.score.compareTo(b.result.score);
          });

      final topCandidates = ranked.take(5).map((r) => r.result.item).toList();
      final best = ranked.first;

      // Auto-success requires BOTH low fuzzy score AND high token coverage.
      // This prevents matching "Overhead Dumbbell Triceps Extension" to
      // "Dumbbell Step Ups" (25% coverage) even if fuzzy score is 0.0.
      if (best.result.score < 0.15 && best.coverage >= 0.5) {
        return MatchResult.success(exercise: best.result.item);
      }

      return MatchResult.candidates(candidates: topCandidates);
    }

    // Step 6: No matches found
    return MatchResult.failure(
      error: 'No matching exercise found for "$inputName"',
    );
  }

  /// Check if normalized input matches any synonym
  String? _checkSynonyms(String normalizedInput) {
    // Direct synonym match
    if (_synonyms.containsKey(normalizedInput)) {
      return _synonyms[normalizedInput];
    }

    // Try removing common prefixes/suffixes for partial matches
    // e.g., "standingdumbbellcalfraise" -> check "dumbbellcalfraise"
    final variations = _generateInputVariations(normalizedInput);
    for (final variation in variations) {
      if (_synonyms.containsKey(variation)) {
        return _synonyms[variation];
      }
    }

    return null;
  }

  /// Generate variations of input for more flexible matching
  List<String> _generateInputVariations(String input) {
    final variations = <String>[];

    // Remove common prefixes
    const prefixes = [
      'standing',
      'seated',
      'lying',
      'onearm',
      'twoarm',
      'alternating',
    ];
    for (final prefix in prefixes) {
      if (input.startsWith(prefix)) {
        variations.add(input.substring(prefix.length));
      }
    }

    // Also try the input as-is with common suffixes removed
    const suffixes = ['s', 'es'];
    for (final suffix in suffixes) {
      if (input.endsWith(suffix) && input.length > 3) {
        variations.add(input.substring(0, input.length - suffix.length));
      }
    }

    return variations;
  }

  /// Normalize and sort words for word-order-insensitive matching
  String _normalizeAndSort(String s) {
    final words =
        s
            .toLowerCase()
            .replaceAll(RegExp(r'[-_/\(\)]'), ' ')
            .trim()
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .toList()
          ..sort();
    return words.join('');
  }

  /// Normalize a string by removing hyphens, underscores, spaces, and lowercasing
  List<String> _normalizedInputVariants(String input) {
    final trimmed = input
        .replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), '')
        .trim();
    final raw = <String>{trimmed};
    // AI 常带「（自重）」「(徒手)」等括注；先整体匹配，再退回去掉括注的主名。
    final noNotes = trimmed
        .replaceAll(RegExp(r'[（(\[【［「『][^（()）\[\]【】［］「」『』]*[）)\]】］」』]'), '')
        .trim();
    if (noNotes.isNotEmpty) raw.add(noNotes);
    // 「标准深蹲 / 自重深蹲」这类并列表述，每一段都作为候选主名。
    for (final item in raw.toList()) {
      for (final part in item.split(RegExp(r'[/｜|—–：:]|\s+-\s+|或者|或'))) {
        if (part.trim().isNotEmpty) raw.add(part.trim());
      }
    }
    // 真实 AI 文本常在名称前后加限定词（标准/自重/徒手/基础/普通…）。
    // 逐个去掉限定词后再查精确/同义词表；不直接做模糊吞并，避免认错别的动作。
    const modifiers = [
      '标准动作',
      '基础动作',
      '自重训练',
      '徒手训练',
      '标准',
      '自重',
      '徒手',
      '无器械',
      '不用器械',
      '基础',
      '入门',
      '新手',
      '初级',
      '常规',
      '普通',
      'bodyweight',
      'body weight',
    ];
    for (final item in raw.toList()) {
      var allRemoved = item.toLowerCase();
      for (final modifier in modifiers) {
        final lower = item.toLowerCase();
        final removed = lower.replaceAll(modifier, '').trim();
        if (removed.isNotEmpty && removed != lower) raw.add(removed);
        allRemoved = allRemoved.replaceAll(modifier, '');
      }
      if (allRemoved.trim().isNotEmpty) raw.add(allRemoved.trim());
    }
    return raw.map(_normalize).where((v) => v.isNotEmpty).toSet().toList();
  }

  /// 全半角、大小写、空白、中英文标点统一后再比对；AI 输出带括注也能落到同一主名。
  String _normalize(String s) {
    final buffer = StringBuffer();
    final ignored = RegExp(
      r'''[\s\-_/\\()\[\]{}（）【】［］《》〈〉「」『』,，.。:：;；、·•`~!！?？+＋*#=<>=_"“”'‘’]''',
    );
    for (final rune in s.toLowerCase().runes) {
      var code = rune;
      if (code >= 0xFF01 && code <= 0xFF5E) code -= 0xFEE0;
      if (code == 0x3000) code = 0x20;
      final ch = String.fromCharCode(code);
      if (!ignored.hasMatch(ch)) buffer.write(ch);
    }
    return buffer.toString().trim();
  }

  /// Batch match multiple exercise names in parallel
  Future<List<MatchResult>> matchAll(List<String> exerciseNames) async {
    return Future.wait(exerciseNames.map((name) => matchExercise(name)));
  }

  /// Tokenize a string into lowercase word tokens for coverage calculation.
  List<String> _tokenize(String s) {
    return s
        .toLowerCase()
        .replaceAll(RegExp(r'[-_/\(\)]'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
  }

  /// Calculate what fraction of [inputTokens] appear in the exercise name.
  /// Uses substring matching so "tricep" matches "triceps" and vice versa.
  double _calculateTokenCoverage(
    List<String> inputTokens,
    String exerciseName,
  ) {
    if (inputTokens.isEmpty) return 0.0;

    final nameLower = exerciseName.toLowerCase();
    final nameWords = nameLower
        .replaceAll(RegExp(r'[-_/\(\)]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toSet();

    int matched = 0;
    for (final token in inputTokens) {
      // Check if any word in the exercise name contains this token
      // (or vice versa, for short tokens like "tricep" vs "triceps")
      if (nameWords.any((w) => w.contains(token) || token.contains(w))) {
        matched++;
      }
    }

    return matched / inputTokens.length;
  }
}
