import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../l10n/app_localizations.dart';
import '../models/set_data.dart';
import '../models/exercise.dart';
import '../models/muscle_group.dart';
import '../models/workout_plan.dart';
import '../models/workout_record.dart';

/// 训练进度状态管理
/// 用于跟踪按计划训练时的进度
class TrainingProgressProvider extends ChangeNotifier {
  final Uuid _uuid = const Uuid();

  WorkoutPlan? _currentPlan;
  int _currentExerciseIndex = 0;
  int _currentSetInExercise = 0;
  Map<String, int> _completedSets = {}; // exerciseId -> count
  final Map<String, List<SetData>> _exerciseSetsData =
      {}; // exerciseId -> per-set data
  final Set<String> _completedCardio = {}; // 已完成的有氧动作 exerciseId
  final Set<String> _skippedExerciseIds = {}; // 用户跳过/替换掉的旧动作
  final Map<String, int> _cardioDurationSeconds = {}; // 有氧实际时长（秒）
  final Map<String, double> _cardioDistanceMeters = {}; // 有氧实际距离（米）
  bool _isExpanded = false; // UI expansion state
  DateTime? _startTime;
  String? _autoPlanDismissedDate; // 今天不再自动载入排期计划（用户主动取消/已保存后）

  // Getters
  WorkoutPlan? get currentPlan => _currentPlan;
  int get currentExerciseIndex => _currentExerciseIndex;
  bool get isExpanded => _isExpanded;
  bool get isPlanMode => _currentPlan != null;
  DateTime? get startTime => _startTime;

  /// 获取当前动作
  PlanExercise? get currentExercise {
    final plan = _currentPlan;
    if (plan == null || plan.exercises.isEmpty) return null;
    if (_currentExerciseIndex >= plan.exercises.length) return null;
    return plan.exercises[_currentExerciseIndex];
  }

  /// 获取下一个动作
  PlanExercise? getNextExercise() {
    final plan = _currentPlan;
    if (plan == null || plan.exercises.isEmpty) return null;
    if (_currentExerciseIndex >= plan.exercises.length - 1) {
      return null;
    }
    return plan.exercises[_currentExerciseIndex + 1];
  }

  /// 获取当前动作在当前练习中的组数
  int get currentSetInExercise => _currentSetInExercise;

  /// 获取总完成组数
  int get totalCompletedSets {
    return _completedSets.values.fold(0, (sum, count) => sum + count);
  }

  int get completedCardioCount => _completedCardio.length;

  bool isCardioCompleted(String exerciseId) =>
      _completedCardio.contains(exerciseId);

  /// 某个有氧动作实际记录到的时长（秒）/距离（米）；未记录返回 null。
  int? getCardioDurationSeconds(String exerciseId) =>
      _cardioDurationSeconds[exerciseId];

  double? getCardioDistanceMeters(String exerciseId) =>
      _cardioDistanceMeters[exerciseId];

  Map<String, int> get cardioDurations =>
      Map.unmodifiable(_cardioDurationSeconds);

  Map<String, double> get cardioDistances =>
      Map.unmodifiable(_cardioDistanceMeters);

  /// 获取所有动作的完成组数映射
  Map<String, int> get completedSets => Map.unmodifiable(_completedSets);

  /// 获取总目标组数
  int get totalTargetSets {
    final plan = _currentPlan;
    if (plan == null) return 0;
    return plan.exercises.fold(0, (sum, e) => sum + e.effectiveSets);
  }

  /// 获取进度百分比 (0.0 - 1.0)
  double get progressPercentage {
    // 力量按组计进度；有氧每个动作算一个独立步骤（时长/距离完成即一步）。
    final plan = _currentPlan;
    if (plan == null) return 0.0;
    final active = plan.exercises.where(
      (e) => !_skippedExerciseIds.contains(e.exerciseId),
    );
    final cardioCount = active.where((e) => e.isCardio).length;
    final strengthSteps = active
        .where((e) => !e.isCardio)
        .fold(0, (sum, e) => sum + e.effectiveSets);
    final totalSteps = strengthSteps + cardioCount;
    if (totalSteps == 0) return 0.0;
    return (totalCompletedSets + _completedCardio.length) / totalSteps;
  }

  /// 当前动作是否完成
  bool get isCurrentExerciseComplete {
    final exercise = currentExercise;
    if (exercise == null) return false;
    if (exercise.isCardio) return isCardioCompleted(exercise.exerciseId);
    final completed = _completedSets[exercise.exerciseId] ?? 0;
    return completed >= exercise.effectiveSets;
  }

  /// 所有动作是否完成
  bool get isAllExercisesComplete {
    final plan = _currentPlan;
    if (plan == null || plan.exercises.isEmpty) return false;
    for (var exercise in plan.exercises) {
      if (_skippedExerciseIds.contains(exercise.exerciseId)) continue;
      if (exercise.isCardio) {
        if (!isCardioCompleted(exercise.exerciseId)) return false;
        continue;
      }
      final completed = _completedSets[exercise.exerciseId] ?? 0;
      if (completed < exercise.effectiveSets) return false;
    }
    return true;
  }

  /// 获取某个动作的完成组数
  int getCompletedSets(String exerciseId) {
    return _completedSets[exerciseId] ?? 0;
  }

  /// 获取某个动作的每组数据
  Map<String, List<SetData>> get exerciseSetsData => _exerciseSetsData;

  /// 获取某个动作的每组数据
  List<SetData> getExerciseSetsData(String exerciseId) {
    return _exerciseSetsData[exerciseId] ?? [];
  }

  /// 记录一组的数据
  void addSetData(String exerciseId, SetData setData) {
    (_exerciseSetsData[exerciseId] ??= []).add(setData);
    notifyListeners();
  }

  /// 替换某个动作的所有组数据（用于最终保存时覆盖休息时记录的数据）
  void replaceSetsData(String exerciseId, List<SetData> setsData) {
    _exerciseSetsData[exerciseId] = setsData;
    notifyListeners();
  }

  /// 获取某个动作的最大重量（从setsData计算）
  double? getMaxWeight(String exerciseId) {
    final sets = _exerciseSetsData[exerciseId];
    if (sets == null || sets.isEmpty) return null;
    double? maxWeight;
    for (final set in sets) {
      final weight = set.weight;
      if (weight != null && (maxWeight == null || weight > maxWeight)) {
        maxWeight = weight;
      }
    }
    return maxWeight;
  }

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// 今天是否已被用户主动取消/结束过自动载入的排期计划。
  bool isAutoPlanDismissed(DateTime date) =>
      _autoPlanDismissedDate == _dateKey(date);

  /// 记下「今天不要再自动载入排期计划」，跨页面切换（同一会话）仍有效。
  void dismissAutoPlanForDate(DateTime date) {
    _autoPlanDismissedDate = _dateKey(date);
  }

  /// 开始计划训练
  void startPlan(WorkoutPlan plan) {
    _currentPlan = plan;
    _autoStartRequested = false;
    _currentExerciseIndex = 0;
    _currentSetInExercise = 0;
    _completedSets = {};
    _completedCardio.clear();
    _skippedExerciseIds.clear();
    _cardioDurationSeconds.clear();
    _cardioDistanceMeters.clear();
    _exerciseSetsData.clear();
    _isExpanded = false;
    _startTime = DateTime.now();

    // 初始化所有动作的完成组数为0
    for (var exercise in plan.exercises) {
      _completedSets[exercise.exerciseId] = 0;
    }

    notifyListeners();
  }

  // 计划详情点「开始训练计划」：如果首个动作是跑步/快走/游泳，训练页构建后
  // 自动走一次「开始运动」并切入对应有氧模式。
  bool _autoStartRequested = false;

  void requestAutoStart() {
    _autoStartRequested = true;
    notifyListeners();
  }

  bool consumeAutoStartRequest() {
    if (!_autoStartRequested) return false;
    _autoStartRequested = false;
    return true;
  }

  /// 完成一组
  void completeSet() {
    final exercise = currentExercise;
    if (exercise == null || exercise.isCardio) return;

    // 计划里已经写好每组次数：完成一组时自动记下一条 SetData（reps = targetReps）。
    // 若已有该组数据（例如手动/详细记录预先录入）则不覆盖。
    final setNumber = _currentSetInExercise + 1;
    final sets = _exerciseSetsData[exercise.exerciseId] ??= [];
    if (!sets.any((s) => s.setNumber == setNumber)) {
      sets.add(SetData(setNumber: setNumber, reps: exercise.targetReps));
    }

    _currentSetInExercise++;
    _completedSets[exercise.exerciseId] = _currentSetInExercise;

    // 检查是否完成当前动作的所有组，自动切换到下一个动作
    if (_currentSetInExercise >= exercise.effectiveSets) {
      // 当前动作完成，自动切换到下一个动作
      final plan = _currentPlan;
      if (plan != null && _currentExerciseIndex < plan.exercises.length - 1) {
        _currentExerciseIndex++;
        _currentSetInExercise = 0;
        // 初始化下一个动作的完成组数（如果尚未初始化）
        final nextExercise = currentExercise;
        if (nextExercise != null &&
            !_completedSets.containsKey(nextExercise.exerciseId)) {
          _completedSets[nextExercise.exerciseId] = 0;
        }
      }
    }

    notifyListeners();
  }

  /// 完成当前有氧动作：记录时长（秒）+ 距离（米，仅按距离型），
  /// 不写组数据；若后面还有动作则推进到下一个，否则由调用方结束训练。
  void completeCardio({required int durationSeconds, double? distanceMeters}) {
    final exercise = currentExercise;
    if (exercise == null || !exercise.isCardio) return;
    if (_completedCardio.contains(exercise.exerciseId)) return;

    final safeDuration = durationSeconds < 0 ? 0 : durationSeconds;
    _cardioDurationSeconds[exercise.exerciseId] = safeDuration;
    if (distanceMeters != null && distanceMeters > 0) {
      _cardioDistanceMeters[exercise.exerciseId] = distanceMeters;
    }
    _completedCardio.add(exercise.exerciseId);
    _completedSets[exercise.exerciseId] = 0;

    final plan = _currentPlan;
    if (plan != null && _currentExerciseIndex < plan.exercises.length - 1) {
      _currentExerciseIndex++;
      _currentSetInExercise = 0;
      final nextExercise = currentExercise;
      if (nextExercise != null && !nextExercise.isCardio) {
        _completedSets.putIfAbsent(nextExercise.exerciseId, () => 0);
      }
    }
    notifyListeners();
  }

  /// 跳过当前动作并推进到下一个（不计完成组、不生成该动作记录）。
  void skipCurrentExercise() {
    final exercise = currentExercise;
    final plan = _currentPlan;
    if (exercise == null || plan == null) return;
    _skippedExerciseIds.add(exercise.exerciseId);
    _completedSets[exercise.exerciseId] = 0;
    _exerciseSetsData.remove(exercise.exerciseId);
    if (_currentExerciseIndex < plan.exercises.length - 1) {
      _currentExerciseIndex++;
      _currentSetInExercise = 0;
      final next = currentExercise;
      if (next != null) {
        _completedSets.putIfAbsent(next.exerciseId, () => 0);
      }
    }
    notifyListeners();
  }

  /// 把当前动作替换为另一个动作，保留组数/休息设置，从第 1 组重新开始。
  void replaceCurrentExercise(Exercise replacement) {
    final plan = _currentPlan;
    final old = currentExercise;
    if (plan == null || old == null) return;
    _skippedExerciseIds.add(old.exerciseId);
    _completedSets[old.exerciseId] = 0;
    _exerciseSetsData.remove(old.exerciseId);
    final updated = List<PlanExercise>.from(plan.exercises);
    updated[_currentExerciseIndex] = PlanExercise(
      exerciseId: replacement.id,
      exercise: replacement,
      targetSets: old.effectiveSets > 0 ? old.effectiveSets : 3,
      targetReps: old.targetSecondsPerSet != null ? 12 : old.targetReps,
      targetSecondsPerSet: replacement.isCardio
          ? null
          : old.targetSecondsPerSet,
      targetDurationMinutes: replacement.isCardio
          ? (old.targetDurationMinutes ?? 20)
          : null,
      targetDistanceMeters: replacement.isDistanceCardio
          ? (old.targetDistanceMeters ?? 3000)
          : null,
      customRestSeconds: old.customRestSeconds,
      order: old.order,
      unmatchedName: null,
    );
    _currentPlan = plan.copyWith(exercises: updated);
    _currentSetInExercise = 0;
    _completedSets.putIfAbsent(replacement.id, () => 0);
    notifyListeners();
  }

  /// 切换展开状态
  void toggleExpanded() {
    _isExpanded = !_isExpanded;
    notifyListeners();
  }

  /// 结束计划训练
  void endPlan() {
    // 保存/放弃/用户取消后，训练页不应立刻又把今天的排期计划自动载入。
    _autoPlanDismissedDate = _dateKey(DateTime.now());
    _currentPlan = null;
    _currentExerciseIndex = 0;
    _currentSetInExercise = 0;
    _completedSets = {};
    _completedCardio.clear();
    _skippedExerciseIds.clear();
    _cardioDurationSeconds.clear();
    _cardioDistanceMeters.clear();
    _exerciseSetsData.clear();
    _isExpanded = false;
    _startTime = null;
    _autoStartRequested = false;
    notifyListeners();
  }

  /// 生成训练记录
  WorkoutRecord generateRecord() {
    final now = DateTime.now();
    final startTime = _startTime;
    final durationSeconds = startTime != null
        ? now.difference(startTime).inSeconds
        : 0;

    final plan = _currentPlan;

    // 构建记录中的动作列表
    final recordedExercises = <RecordedExercise>[];
    for (var planExercise in plan?.exercises ?? const <PlanExercise>[]) {
      if (planExercise.isCardio) {
        final duration = _cardioDurationSeconds[planExercise.exerciseId];
        if (duration != null) {
          recordedExercises.add(
            RecordedExercise(
              exerciseId: planExercise.exerciseId,
              exercise: planExercise.exercise,
              completedSets: 0,
              durationSeconds: duration,
              distanceMeters: _cardioDistanceMeters[planExercise.exerciseId],
            ),
          );
        }
        continue;
      }
      final completedSets = _completedSets[planExercise.exerciseId] ?? 0;
      if (completedSets > 0) {
        final setsData = _exerciseSetsData[planExercise.exerciseId];
        final maxWeight = setsData != null && setsData.isNotEmpty
            ? getMaxWeight(planExercise.exerciseId)
            : null;
        recordedExercises.add(
          RecordedExercise(
            exerciseId: planExercise.exerciseId,
            exercise: planExercise.exercise,
            completedSets: completedSets,
            maxWeight: maxWeight,
            setsData: setsData,
          ),
        );
      }
    }

    final actualMuscles = <PrimaryMuscleGroup>{};
    for (final recorded in recordedExercises) {
      final muscle = recorded.exercise?.primaryMuscle;
      if (muscle != null) actualMuscles.add(muscle);
    }
    return WorkoutRecord(
      id: _uuid.v4(),
      date: now,
      durationSeconds: durationSeconds,
      trainedMuscles: actualMuscles.isNotEmpty
          ? actualMuscles.toList()
          : (plan?.effectiveTargetMuscles ?? const []),
      exercises: recordedExercises,
      planId: plan?.id,
      planName: plan?.name,
      totalSets: totalCompletedSets,
      createdAt: now,
    );
  }

  /// 获取训练时长（秒）
  int get trainingDurationSeconds {
    final startTime = _startTime;
    if (startTime == null) return 0;
    return DateTime.now().difference(startTime).inSeconds;
  }

  /// 获取格式化的训练时长（单位词随 locale）
  String trainingDurationText(AppLocalizations l10n) {
    final seconds = trainingDurationSeconds;
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    if (minutes == 0) {
      return l10n.unitSeconds(remainingSeconds);
    } else if (remainingSeconds == 0) {
      return l10n.unitMinutes(minutes);
    } else {
      return l10n.unitMinutesSeconds(minutes, remainingSeconds);
    }
  }

  @override
  void dispose() {
    _currentPlan = null;
    _completedSets.clear();
    _exerciseSetsData.clear();
    super.dispose();
  }
}
