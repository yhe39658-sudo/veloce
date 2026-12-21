import 'dart:convert';

/// 训练计划导入的统一入口：优先当 JSON 解析（纯 JSON / 代码块 / 文字里夹 JSON），
/// 不是 JSON 时把「按天写的文字计划」转成 WeeklyPlanImport 需要的 JSON 结构。
///
/// 文字示例：
/// ```
/// 周一：胸 + 三头
/// - 杠铃卧推 4组×10次
/// - 上斜哑铃卧推 3组×12次
/// 周三：背
/// 引体向上 4组×8次
/// ```
Map<String, dynamic>? parsePlanInputToJson(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  return extractJsonFromText(trimmed) ?? parsePlanTextToWeeklyJson(trimmed);
}

/// Tries to extract a valid workout plan JSON from arbitrary text.
///
/// Strategy (in order):
/// 1. Direct `jsonDecode` — works for pure JSON input.
/// 2. Markdown code block — ```json {...} ``` or ``` {...} ```.
/// 3. Brace matching — finds the largest balanced `{...}` substring.
///
/// Each candidate is validated by checking for the required `days` key.
Map<String, dynamic>? extractJsonFromText(String text) {
  // 1. Direct parse
  try {
    final result = jsonDecode(text);
    if (result is Map<String, dynamic> && result.containsKey('days')) {
      return result;
    }
  } catch (_) {}

  // 2. Markdown code blocks (```json ... ``` or ``` ... ```)
  final codeBlockPattern = RegExp(r'```(?:json)?\s*\n?([\s\S]*?)\n?\s*```');
  for (final match in codeBlockPattern.allMatches(text)) {
    final blockContent = match.group(1)?.trim();
    if (blockContent == null) continue;
    try {
      final result = jsonDecode(blockContent);
      if (result is Map<String, dynamic> && result.containsKey('days')) {
        return result;
      }
    } catch (_) {}
  }

  // 3. Brace matching — scan for the outermost balanced { ... } that contains "days"
  int searchFrom = 0;
  while (true) {
    final startIndex = text.indexOf('{', searchFrom);
    if (startIndex == -1) break;

    int depth = 0;
    bool inString = false;
    bool escape = false;

    for (int i = startIndex; i < text.length; i++) {
      final ch = text[i];

      if (escape) {
        escape = false;
        continue;
      }
      if (ch == r'\') {
        escape = true;
        continue;
      }
      if (ch == '"') {
        inString = !inString;
        continue;
      }
      if (inString) continue;

      if (ch == '{') depth++;
      if (ch == '}') {
        depth--;
        if (depth == 0) {
          final candidate = text.substring(startIndex, i + 1);
          try {
            final result = jsonDecode(candidate);
            if (result is Map<String, dynamic> && result.containsKey('days')) {
              return result;
            }
          } catch (_) {}
          break;
        }
      }
    }

    searchFrom = startIndex + 1;
  }

  return null;
}

const Map<String, int> _chineseWeekdays = {
  '一': 1,
  '二': 2,
  '三': 3,
  '四': 4,
  '五': 5,
  '六': 6,
  '日': 7,
  '天': 7,
  '1': 1,
  '2': 2,
  '3': 3,
  '4': 4,
  '5': 5,
  '6': 6,
  '7': 7,
};

const Map<String, int> _englishWeekdays = {
  'mon': 1,
  'monday': 1,
  'tue': 2,
  'tues': 2,
  'tuesday': 2,
  'wed': 3,
  'wednesday': 3,
  'thu': 4,
  'thur': 4,
  'thurs': 4,
  'thursday': 4,
  'fri': 5,
  'friday': 5,
  'sat': 6,
  'saturday': 6,
  'sun': 7,
  'sunday': 7,
};

/// 「组间休 2分钟 / 休息60秒 / rest 90s」→ 秒数。
final RegExp _restDurationPattern = RegExp(
  r'(?:组间|动作间|间歇)?\s*(?:休息|休)\s*[:：]?\s*(\d+(?:\.\d+)?)\s*(秒钟?|秒|sec(?:ond)?s?|s\b|分钟|分|min(?:ute)?s?|m\b)',
  caseSensitive: false,
);

/// 「3组×60秒」——按每组的秒数处理，而不是按次数。
final RegExp _setsThenSeconds = RegExp(
  r'(\d+)\s*(?:组|sets?)\s*(?:[，,、:：]?\s*(?:每组|每侧|单侧|each\s*side|per\s*side|each|of)?\s*[×xX*]?\s*)(\d+(?:\.\d+)?)\s*(秒|sec(?:ond)?s?|s\b|分钟|分|min(?:ute)?s?|m\b)',
  caseSensitive: false,
);

/// 「N组×M次」/「N组，每组M次」/「N sets x M reps」（也兼容「每侧 12 次」「12 次/侧」）。
final RegExp _setsThenReps = RegExp(
  r'(\d+)\s*(?:组|sets?)\s*(?:[，,、:：]?\s*(?:每组|每侧|单侧|each\s*side|per\s*side|each|of)?\s*[×xX*]?\s*)(?:每侧|单侧)?\s*(\d+)(?:\s*[-~～—–到至]\s*\d+)?\s*(?:次(?:\s*(?:/|每)?\s*侧)?|reps?(?:\s*(?:/|per)\s*side)?)',
  caseSensitive: false,
);

/// 「N×M」简写（也允许 NxM reps）。
final RegExp _compactSetsReps = RegExp(
  r'(\d+)\s*[×xX*]\s*(\d+)(?:\s*[-~～—–到至]\s*\d+)?\s*(?:次|reps?)?',
  caseSensitive: false,
);

final RegExp _setsOnly = RegExp(r'(\d+)\s*(?:组|sets?)', caseSensitive: false);
final RegExp _repsOnly = RegExp(
  r'(\d+)(?:\s*[-~～—–到至]\s*\d+)?\s*(?:次|reps?)',
  caseSensitive: false,
);

final RegExp _zhWeekdayPrefix = RegExp(r'^(?:星期|周|礼拜)\s*([一二三四五六日天1-7])');
final RegExp _zhDayOrdinalPrefix = RegExp(r'^第\s*([一二三四五六日天1-7])\s*天');
final RegExp _enWeekdayPrefix = RegExp(
  r'^(mon(?:day)?|tues?(?:day)?|wed(?:nesday)?|thurs?(?:day)?|fri(?:day)?|sat(?:urday)?|sun(?:day)?)\b',
  caseSensitive: false,
);
final RegExp _enDayNumberPrefix = RegExp(
  r'^day\s*([1-7])\b',
  caseSensitive: false,
);

/// 把「周一/星期三/Monday/Day 1」这类行头拆成 (星期几, 剩余文字)。
(int, String)? _splitWeekdayPrefix(String line) {
  RegExpMatch? match = _zhWeekdayPrefix.firstMatch(line);
  if (match != null) {
    return (_chineseWeekdays[match.group(1)]!, line.substring(match.end));
  }
  match = _zhDayOrdinalPrefix.firstMatch(line);
  if (match != null) {
    return (_chineseWeekdays[match.group(1)]!, line.substring(match.end));
  }
  match = _enWeekdayPrefix.firstMatch(line);
  if (match != null) {
    final day = _englishWeekdays[match.group(1)!.toLowerCase()];
    if (day != null) return (day, line.substring(match.end));
  }
  match = _enDayNumberPrefix.firstMatch(line);
  if (match != null) {
    return (int.parse(match.group(1)!), line.substring(match.end));
  }
  return null;
}

String _stripMarkdownAndBullets(String rawLine) {
  var line = rawLine
      .replaceAll('**', '')
      .replaceAll('__', '')
      .replaceAll('`', '')
      .trim();
  var changed = true;
  while (changed) {
    changed = false;
    for (final pattern in [
      RegExp(r'^#{1,6}\s*'),
      RegExp(r'^[-*+•·]\s+'),
      RegExp(r'^\d{1,2}\s*[.、)）]\s*'),
      RegExp(r'^[（(]\d{1,2}[)）]\s*'),
    ]) {
      final next = line.replaceFirst(pattern, '').trim();
      if (next != line) {
        line = next;
        changed = true;
      }
    }
  }
  return line;
}

String _cleanExerciseName(String raw) {
  var name = raw.trim();
  name = name.replaceFirst(RegExp(r'^[：:，,、\-–—\s]+'), '');
  name = name.replaceFirst(RegExp(r'^(?:动作\s*\d*\s*[:：]\s*)'), '');
  name = name.replaceFirst(RegExp(r'[：:，,、\-–—\s（(]+$'), '');
  return name.trim();
}

int? _durationToSeconds(String number, String unit) {
  final value = double.tryParse(number);
  if (value == null || value <= 0) return null;
  final isMinute =
      unit.startsWith('分') ||
      unit.toLowerCase().startsWith('min') ||
      unit.toLowerCase() == 'm';
  return (isMinute ? value * 60 : value).round().clamp(1, 7200);
}

String? _canonicalCardioName(String text) {
  final lower = text.toLowerCase();
  if (RegExp(r'游泳|swim').hasMatch(lower)) return 'Swimming';
  if (RegExp(r'快走|walk').hasMatch(lower)) return 'Brisk Walking';
  if (RegExp(r'骑行|单车|cycl|bik').hasMatch(lower)) return 'Outdoor Cycling';
  if (RegExp(r'跳绳|jump\s*rope|rope\s*jump').hasMatch(lower)) {
    return 'Rope Jumping';
  }
  if (RegExp(r'跑|慢跑|稳跑|jog|\brun\b|\brunning\b').hasMatch(lower)) {
    return 'Outdoor Running';
  }
  return null;
}

/// 解析一行里的动作，返回可并入 WeeklyPlanImport JSON 的 Map。
Map<String, dynamic>? _parseExerciseLine(String line) {
  var work = line;
  int? restSeconds;
  final rest = _restDurationPattern.firstMatch(work);
  if (rest != null) {
    restSeconds = _durationToSeconds(rest.group(1)!, rest.group(2)!);
    work = work.replaceRange(rest.start, rest.end, '');
  }
  work = work.replaceAll(RegExp(r'[｜|]+'), ' ').trim();

  // 有氧：距离优先（3 公里稳跑 / 3km run），也支持按分钟的跑步目标。
  final cardioName = _canonicalCardioName(work);
  if (cardioName != null) {
    final distanceMatch = RegExp(
      r'(\d+(?:\.\d+)?)\s*(?:公里|千米|km|kilometers?)',
      caseSensitive: false,
    ).firstMatch(work);
    final durationMatch = RegExp(
      r'(\d+)\s*(?:分钟|分|min(?:ute)?s?|m\b)',
      caseSensitive: false,
    ).firstMatch(work);
    if (distanceMatch != null) {
      final km = double.tryParse(distanceMatch.group(1)!);
      if (km != null && km > 0) {
        final result = <String, dynamic>{
          'exerciseName': cardioName,
          'targetDistanceMeters': km * 1000,
        };
        if (restSeconds != null) result['customRestSeconds'] = restSeconds;
        return result;
      }
    }
    if (durationMatch != null) {
      final mins = int.tryParse(durationMatch.group(1)!);
      if (mins != null && mins > 0) {
        final result = <String, dynamic>{
          'exerciseName': cardioName,
          'targetDurationMinutes': mins,
        };
        if (restSeconds != null) result['customRestSeconds'] = restSeconds;
        return result;
      }
    }
  }

  String? matchText;
  int sets = 3;
  int reps = 12;
  int? secondsPerSet;
  int start = -1;

  final timed = _setsThenSeconds.firstMatch(work);
  if (timed != null) {
    matchText = timed.group(0);
    start = timed.start;
    sets = int.parse(timed.group(1)!);
    secondsPerSet = _durationToSeconds(timed.group(2)!, timed.group(3)!);
  } else {
    final setsReps = _setsThenReps.firstMatch(work);
    if (setsReps != null) {
      matchText = setsReps.group(0);
      start = setsReps.start;
      sets = int.parse(setsReps.group(1)!);
      reps = int.parse(setsReps.group(2)!);
    } else {
      final compact = _compactSetsReps.firstMatch(work);
      if (compact != null) {
        matchText = compact.group(0);
        start = compact.start;
        sets = int.parse(compact.group(1)!);
        reps = int.parse(compact.group(2)!);
      } else {
        final onlySets = _setsOnly.firstMatch(work);
        if (onlySets != null) {
          matchText = onlySets.group(0);
          start = onlySets.start;
          sets = int.parse(onlySets.group(1)!);
        } else {
          final onlyReps = _repsOnly.firstMatch(work);
          if (onlyReps != null) {
            matchText = onlyReps.group(0);
            start = onlyReps.start;
            reps = int.parse(onlyReps.group(1)!);
          }
        }
      }
    }
  }

  if (matchText == null || start <= 0) return null;
  final name = _cleanExerciseName(work.substring(0, start));
  if (name.length < 2 || !RegExp(r'[A-Za-z\u4e00-\u9fff]').hasMatch(name)) {
    return null;
  }
  // 防止把 "Day 3 4 sets" 的说明误当动作；合法的组/次范围做个兜底。
  if (sets < 1 || sets > 20 || reps < 1 || reps > 200) return null;
  final result = <String, dynamic>{
    'exerciseName': name,
    'targetSets': sets,
    'targetReps': secondsPerSet == null ? reps : 1,
  };
  if (secondsPerSet != null) result['targetSecondsPerSet'] = secondsPerSet;
  if (restSeconds != null) result['customRestSeconds'] = restSeconds;
  return result;
}

List<String> _inferMuscles(String text) {
  final muscles = <String>[];
  final lower = text.toLowerCase();
  void add(String canonical, String pattern) {
    if (RegExp(pattern).hasMatch(lower) && !muscles.contains(canonical)) {
      muscles.add(canonical);
    }
  }

  add('chest', r'胸|chest|pec');
  add('back', r'背|背肌|back|lat');
  add('shoulders', r'肩|shoulder|三角肌');
  add('arms', r'手臂|二头|三头|肱|臂|arms?|bicep|tricep');
  add('legs', r'腿|臀|股|legs?|glute|quad|hamstring|calf|小腿|大腿');
  add('core', r'核心|腹肌|腹部|核心肌群|core|abs?');
  add('cardio', r'有氧|心肺|跑步|慢跑|稳跑|快走|游泳|骑行|跳绳|cardio');
  return muscles;
}

/// 把「周一：胸\n卧推 4组×10次\n…」这种文字计划转成 WeeklyPlanImport 的 JSON 形状。
/// 认不出来（没有可用的动作行）返回 null。
Map<String, dynamic>? parsePlanTextToWeeklyJson(String text) {
  final dayExercises = <int, List<Map<String, dynamic>>>{};
  final dayMuscles = <int, List<String>>{};
  String? planName;
  int? currentDay;
  bool currentDayIsRest = false;

  for (final rawLine in text.split(RegExp(r'\r?\n'))) {
    final line = _stripMarkdownAndBullets(rawLine);
    if (line.isEmpty) continue;
    if (line.startsWith('```')) continue;

    final weekday = _splitWeekdayPrefix(line);
    String exerciseText = line;
    if (weekday != null) {
      currentDay = weekday.$1;
      final rest = weekday.$2.trim();
      exerciseText = rest;
      currentDayIsRest = RegExp(
        r'休息|恢复|休息日|\brest\b|\boff\b',
        caseSensitive: false,
      ).hasMatch(rest);
      if (currentDayIsRest) continue;
      final inferred = _inferMuscles(rest);
      if (inferred.isNotEmpty) {
        dayMuscles.putIfAbsent(currentDay, () => []).addAll(inferred);
      }
      if (rest.isEmpty) continue;
    } else if (currentDayIsRest) {
      // 「周二：休息日」「周五：完全休息日」下若还有零散文字，一律跳过。
      continue;
    }

    // 同一行用分号隔开多个动作时，逐个解析。
    final parts = exerciseText.split(RegExp(r'[；;]'));
    var parsedAny = false;
    for (final part in parts) {
      final parsed = _parseExerciseLine(part.trim());
      if (parsed == null) continue;
      parsedAny = true;
      currentDay ??= 1;
      final day = currentDay;
      dayExercises.putIfAbsent(day, () => []).add(parsed);
      final inferred = _inferMuscles(parsed['exerciseName'] as String);
      if (inferred.isNotEmpty) {
        final existing = dayMuscles.putIfAbsent(day, () => []);
        for (final muscle in inferred) {
          if (!existing.contains(muscle)) existing.add(muscle);
        }
      }
    }
    if (parsedAny) continue;

    // 既不是星期行也不是动作行的第一段短文字，可当作计划名。
    if (weekday == null && currentDay == null && planName == null) {
      final candidate = line.replaceAll(RegExp(r'^[#\s]+|[#\s]+$'), '');
      if (candidate.length >= 2 && candidate.length <= 40) {
        planName = candidate;
      }
    }
  }

  if (dayExercises.isEmpty) return null;
  final days = dayExercises.keys.toList()..sort();
  return {
    'name': planName ?? 'AI 训练计划',
    'days': [
      for (final day in days)
        {
          'dayOfWeek': day,
          'targetMuscles': dayMuscles[day] ?? <String>[],
          'exercises': dayExercises[day]!,
        },
    ],
  };
}
