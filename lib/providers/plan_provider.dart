import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../core/service_locator.dart';
import '../models/workout_plan.dart';
import '../models/exercise.dart';
import '../models/muscle_group.dart';
import '../models/weekly_plan_import.dart';
import '../services/error_reporter_service.dart';
import '../services/exercise_matcher_service.dart';
import '../services/exercise_service.dart';
import '../services/plan_repository.dart';

class PlanRematchOutcome {
  final WorkoutPlan plan;
  final int matchedCount;

  const PlanRematchOutcome({required this.plan, required this.matchedCount});

  int get remainingUnmatched =>
      plan.exercises.where((exercise) => !exercise.hasDetails).length;
}

/// 目标部位多级兜底：动作主部位 → 动作名/已保存推断 → 计划名推断。
List<PrimaryMuscleGroup> resolvePlanTargetMuscles(
  List<PlanExercise> exercises,
  List<String> inferredMuscles,
  String planName,
) {
  final result = <PrimaryMuscleGroup>{};
  for (final exercise in exercises) {
    final primary = exercise.exercise?.primaryMuscle;
    if (primary != null) {
      result.add(primary);
    } else {
      result.addAll(inferPrimaryMusclesFromText(exercise.name));
    }
  }
  for (final raw in inferredMuscles) {
    final muscle = PrimaryMuscleGroupExtension.fromString(raw);
    if (muscle != null) result.add(muscle);
  }
  if (result.isEmpty) {
    result.addAll(inferPrimaryMusclesFromText(planName));
  }
  return result.toList();
}

/// 训练计划状态管理
class PlanProvider extends ChangeNotifier {
  /// 周循环导入时一次铺开的周数；之后每次 loadPlans 会继续向后补齐。
  static const int weeklyRecurrenceWeeks = 12;

  final PlanRepository _repository;
  final ErrorReporter _errorReporter;

  /// [repository] defaults to the [ServiceLocator] registry; tests inject a mock.
  PlanProvider({PlanRepository? repository, ErrorReporter? errorReporter})
    : _repository = repository ?? ServiceLocator.get<PlanRepository>(),
      _errorReporter = errorReporter ?? ServiceLocator.get<ErrorReporter>();

  List<WorkoutPlan> _plans = [];
  final Map<String, List<WorkoutPlan>> _calendarPlans = {}; // Key: 'yyyy-MM-dd'
  bool _isLoading = false;
  String? _error;

  List<Exercise> _exercises = [];

  // Getters
  List<WorkoutPlan> get plans => _plans;
  List<Exercise> get exercises => _exercises;
  Set<DateTime> get datesWithPlans => getDatesWithPlans();
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get planCount => _plans.length;

  /// 加载所有计划
  Future<void> loadPlans() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 加载完整动作列表（异步加载ExerciseService的873个动作）
      if (!ExerciseService.isLoaded) {
        await ExerciseService.loadExercises();
      }
      _exercises = ExerciseService.exercises;

      // 周循环计划：滚动补齐未来 12 周（已存在/手动删除的日期不会重复塞回）。
      await _repository.ensureRecurringOccurrences(
        weeksAhead: weeklyRecurrenceWeeks,
      );

      // 加载计划
      // 解析旧计划时用全量动作兜底；新计划/AI 匹配仍只用精选常用库。
      _plans = await _repository.getAllPlans(
        exercises: ExerciseService.allExercises,
      );

      // 加载当前月份的日历计划
      await loadMonthPlans(DateTime.now());

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      debugPrint('Error loading plans: $e');
      notifyListeners();
    }
  }

  /// 加载某月的计划
  Future<void> loadMonthPlans(DateTime month) async {
    try {
      final planMap = await _repository.getPlansForMonth(month);

      // 更新日历计划映射
      planMap.forEach((date, planIds) {
        final key = _dateToKey(date);
        // 只存储planId列表，实际计划数据从_plans中获取
        _calendarPlans[key] = _plans
            .where((p) => planIds.contains(p.id))
            .toList();
      });

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading month plans: $e');
    }
  }

  /// 创建计划
  Future<void> createPlan(WorkoutPlan plan) async {
    try {
      await _repository.createPlan(plan);
      _plans.insert(0, plan);
      notifyListeners();
    } catch (e, st) {
      _error = e.toString();
      _errorReporter.report(
        e,
        severity: ErrorSeverity.userWarning,
        stackTrace: st,
        message: '计划创建失败，请重试',
      );
      notifyListeners();
      rethrow;
    }
  }

  /// 更新计划
  Future<void> updatePlan(WorkoutPlan plan) async {
    try {
      await _repository.updatePlan(plan);

      final index = _plans.indexWhere((p) => p.id == plan.id);
      if (index != -1) {
        _plans[index] = plan;
      }
      // 日历排期里缓存的是同一个计划的引用；重新匹配/编辑后同步替换，
      // 否则「今日计划」/训练页仍会拿旧的 unmatched 计划对象。
      for (final dayPlans in _calendarPlans.values) {
        final dayIndex = dayPlans.indexWhere((p) => p.id == plan.id);
        if (dayIndex != -1) dayPlans[dayIndex] = plan;
      }

      notifyListeners();
    } catch (e, st) {
      _error = e.toString();
      _errorReporter.report(
        e,
        severity: ErrorSeverity.userWarning,
        stackTrace: st,
        message: '计划更新失败，请重试',
      );
      notifyListeners();
      rethrow;
    }
  }

  /// 删除计划
  Future<void> deletePlan(String planId) async {
    try {
      await _repository.deletePlan(planId);
      _plans.removeWhere((p) => p.id == planId);

      // 从日历中移除
      _calendarPlans.forEach((key, plans) {
        plans.removeWhere((p) => p.id == planId);
      });

      notifyListeners();
    } catch (e, st) {
      _error = e.toString();
      _errorReporter.report(
        e,
        severity: ErrorSeverity.userWarning,
        stackTrace: st,
        message: '计划删除失败，请重试',
      );
      notifyListeners();
      rethrow;
    }
  }

  /// 获取某日期的计划列表
  List<WorkoutPlan> getPlansForDate(DateTime date) {
    final key = _dateToKey(date);
    return _calendarPlans[key] ?? [];
  }

  /// 安排计划到日期
  Future<void> assignPlanToDate(String planId, DateTime date) async {
    try {
      await _repository.assignPlanToDate(planId, date);

      final plan = _plans.where((p) => p.id == planId).firstOrNull;
      if (plan != null) {
        final key = _dateToKey(date);
        final dayPlans = _calendarPlans.putIfAbsent(key, () => []);
        // repository 侧已存在时会跳过插入，内存同步也要对齐，
        // 否则计划页按 plan.id 生成的 key 重复直接崩。
        if (!dayPlans.any((p) => p.id == planId)) {
          dayPlans.add(plan);
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error assigning plan to date: $e');
      rethrow;
    }
  }

  /// 手动新建「每周同步」后补齐未来排期（不触发 ExerciseService 资产加载）。
  Future<void> ensureRecurringOccurrences() async {
    try {
      await _repository.ensureRecurringOccurrences(
        weeksAhead: weeklyRecurrenceWeeks,
      );
      await loadMonthPlans(DateTime.now());
      notifyListeners();
    } catch (e) {
      debugPrint('Error ensuring recurring occurrences: $e');
    }
  }

  /// 手动新建「每周同步」：给选中的星期首次排期并补齐未来 12 周。
  Future<void> scheduleWeeklyWeekdays(String planId, List<int> weekdays) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sorted = weekdays.where((d) => d >= 1 && d <= 7).toSet().toList()
      ..sort();
    for (final weekday in sorted) {
      final delta = (weekday - today.weekday + 7) % 7;
      await assignPlanToDate(planId, today.add(Duration(days: delta)));
    }
    await ensureRecurringOccurrences();
  }

  /// 从日期移除计划
  Future<void> removePlanFromDate(String planId, DateTime date) async {
    try {
      await _repository.removePlanFromDate(planId, date);

      final key = _dateToKey(date);
      _calendarPlans[key]?.removeWhere((p) => p.id == planId);

      notifyListeners();
    } catch (e) {
      debugPrint('Error removing plan from date: $e');
      rethrow;
    }
  }

  /// Import weekly plan with pre-resolved match selections
  ///
  /// [manualSelections] maps "day{N}-{exerciseName}" → user-selected Exercise.
  /// Entries in this map use the user's choice; all others fall back to
  /// auto-matching, and remaining failures are saved as "无详情".
  Future<List<String>> importWeeklyPlanWithMatches(
    WeeklyPlanImport weeklyPlan,
    DateTime startDate,
    Map<String, Exercise> manualSelections, {
    bool repeatWeekly = true,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 真机导入不能依赖 provider 早期的快照：确保用当前已加载的完整精选库，
      // 否则可能拿空列表/旧列表重新匹配，把确认页已匹配的动作全部降级成无详情。
      if (!ExerciseService.isLoaded) {
        try {
          await ExerciseService.loadExercises();
        } catch (e) {
          debugPrint('Exercise library load failed during import: $e');
        }
      }
      if (ExerciseService.exercises.isNotEmpty) {
        _exercises = ExerciseService.exercises;
      }
      final matcher = ExerciseMatcherService(exercises: _exercises);
      final List<WorkoutPlan> plans = [];
      final List<DateTime> dates = [];

      for (final dayPlan in weeklyPlan.days) {
        if (dayPlan.exercises.isEmpty) continue;

        final daysToAdd = dayPlan.dayOfWeek - 1;
        final planDate = startDate.add(Duration(days: daysToAdd));

        final List<PlanExercise> matchedExercises = [];

        for (final exerciseEntry in dayPlan.exercises) {
          final key = 'day${dayPlan.dayOfWeek}-${exerciseEntry.exerciseName}';

          // Check manual selection first
          final manual = manualSelections[key];
          if (manual != null) {
            matchedExercises.add(
              PlanExercise(
                exerciseId: manual.id,
                exercise: manual,
                targetSets: exerciseEntry.targetSets,
                targetReps: manual.isCardio
                    ? exerciseEntry.targetReps
                    : (manual.isTimeBased &&
                              exerciseEntry.targetSecondsPerSet == null
                          ? 1
                          : exerciseEntry.targetReps),
                targetSecondsPerSet: manual.isCardio
                    ? null
                    : (exerciseEntry.targetSecondsPerSet ??
                          (manual.isTimeBased ? 60 : null)),
                customRestSeconds: exerciseEntry.customRestSeconds,
                targetDurationMinutes: manual.isCardio
                    ? exerciseEntry.targetDurationMinutes
                    : null,
                targetDistanceMeters: manual.isCardio
                    ? exerciseEntry.targetDistanceMeters
                    : null,
                order: matchedExercises.length,
              ),
            );
            continue;
          }

          // Fall back to auto-matching
          final result = await matcher.matchExercise(
            exerciseEntry.exerciseName,
          );

          final resolvedExercise = result.exercise;
          if (result.isSuccess && resolvedExercise != null) {
            matchedExercises.add(
              PlanExercise(
                exerciseId: resolvedExercise.id,
                exercise: resolvedExercise,
                targetSets: exerciseEntry.targetSets,
                targetReps: resolvedExercise.isCardio
                    ? exerciseEntry.targetReps
                    : (resolvedExercise.isTimeBased &&
                              exerciseEntry.targetSecondsPerSet == null
                          ? 1
                          : exerciseEntry.targetReps),
                targetSecondsPerSet: resolvedExercise.isCardio
                    ? null
                    : (exerciseEntry.targetSecondsPerSet ??
                          (resolvedExercise.isTimeBased ? 60 : null)),
                customRestSeconds: exerciseEntry.customRestSeconds,
                targetDurationMinutes: resolvedExercise.isCardio
                    ? exerciseEntry.targetDurationMinutes
                    : null,
                targetDistanceMeters: resolvedExercise.isCardio
                    ? exerciseEntry.targetDistanceMeters
                    : null,
                order: matchedExercises.length,
              ),
            );
          } else {
            matchedExercises.add(
              PlanExercise(
                exerciseId: 'unmatched_${const Uuid().v4()}',
                exercise: null,
                unmatchedName: exerciseEntry.exerciseName,
                targetSets: exerciseEntry.targetSets,
                targetReps: exerciseEntry.targetReps,
                targetSecondsPerSet: exerciseEntry.targetSecondsPerSet,
                customRestSeconds: exerciseEntry.customRestSeconds,
                targetDurationMinutes: exerciseEntry.targetDurationMinutes,
                targetDistanceMeters: exerciseEntry.targetDistanceMeters,
                order: matchedExercises.length,
              ),
            );
            debugPrint('未匹配动作已保留为"无详情": ${exerciseEntry.exerciseName}');
          }
        }

        final planId = const Uuid().v4();
        final planName = '${weeklyPlan.name} - 第${dayPlan.dayOfWeek}天';
        final targetMuscles = resolvePlanTargetMuscles(
          matchedExercises,
          dayPlan.targetMuscles,
          planName,
        );
        final plan = WorkoutPlan(
          id: planId,
          name: planName,
          targetMuscles: targetMuscles,
          exercises: matchedExercises,
          createdAt: DateTime.now(),
          repeatWeekday: repeatWeekly ? dayPlan.dayOfWeek : null,
          repeatWeekdays: repeatWeekly ? [dayPlan.dayOfWeek] : const [],
        );

        plans.add(plan);
        dates.add(planDate);
      }

      final createdIds = await _repository.batchCreatePlansWithCalendar(
        plans,
        dates,
        repeatWeeks: repeatWeekly ? weeklyRecurrenceWeeks : 1,
      );

      _plans.insertAll(0, plans);
      for (int i = 0; i < plans.length; i++) {
        final weeks = repeatWeekly ? weeklyRecurrenceWeeks : 1;
        for (int week = 0; week < weeks; week++) {
          final key = _dateToKey(dates[i].add(Duration(days: 7 * week)));
          final dayPlans = _calendarPlans.putIfAbsent(key, () => []);
          if (!dayPlans.any((p) => p.id == plans[i].id)) {
            dayPlans.add(plans[i]);
          }
        }
      }

      _isLoading = false;
      notifyListeners();

      debugPrint('从周计划导入了 ${plans.length} 个计划（含手动选择）');
      return createdIds;
    } catch (e, st) {
      _error = e.toString();
      _isLoading = false;
      _errorReporter.report(
        e,
        severity: ErrorSeverity.userWarning,
        stackTrace: st,
        message: '计划导入失败，请重试',
      );
      notifyListeners();
      rethrow;
    }
  }

  /// 对已经导入的计划重新匹配所有「无详情」动作：补 exerciseId/详情/主部位，
  /// 并按多级兜底重算目标部位；原计划的训练参数、排期、循环星期保持不变。
  Future<PlanRematchOutcome?> rematchUnmatchedExercises(
    String planId, {
    WorkoutPlan? fallbackPlan,
  }) async {
    final index = _plans.indexWhere((plan) => plan.id == planId);
    final WorkoutPlan? plan = index != -1
        ? _plans[index]
        : (fallbackPlan?.id == planId ? fallbackPlan : null);
    // 弹层可能拿着计划库刷新前的 plan 对象；有 fallback 就仍能修复，不静默返回。
    if (plan == null) return null;
    if (!ExerciseService.isLoaded) {
      try {
        await ExerciseService.loadExercises();
      } catch (e) {
        debugPrint('Exercise library load failed during rematch: $e');
      }
    }
    if (ExerciseService.exercises.isNotEmpty) {
      _exercises = ExerciseService.exercises;
    }
    final matcher = ExerciseMatcherService(exercises: _exercises);
    var matchedCount = 0;
    final updatedExercises = <PlanExercise>[];
    for (final old in plan.exercises) {
      if (old.hasDetails) {
        updatedExercises.add(old);
        continue;
      }
      final name = old.unmatchedName ?? old.name;
      final result = await matcher.matchExercise(name);
      final matched = result.exercise;
      if (matched == null || !result.isSuccess) {
        updatedExercises.add(old);
        continue;
      }
      matchedCount++;
      updatedExercises.add(
        PlanExercise(
          exerciseId: matched.id,
          exercise: matched,
          targetSets: old.targetSets,
          targetReps: matched.isCardio
              ? old.targetReps
              : (matched.isTimeBased && old.targetSecondsPerSet == null
                    ? 1
                    : old.targetReps),
          targetSecondsPerSet: matched.isCardio
              ? null
              : (old.targetSecondsPerSet ?? (matched.isTimeBased ? 60 : null)),
          customSets: old.customSets,
          customRestSeconds: old.customRestSeconds,
          targetDurationMinutes: matched.isCardio
              ? old.targetDurationMinutes
              : null,
          targetDistanceMeters: matched.isCardio
              ? old.targetDistanceMeters
              : null,
          order: old.order,
        ),
      );
    }
    final targetMuscles = resolvePlanTargetMuscles(
      updatedExercises,
      plan.targetMuscles.map((muscle) => muscle.name).toList(),
      plan.name,
    );
    final updated = plan.copyWith(
      exercises: updatedExercises,
      targetMuscles: targetMuscles,
      updatedAt: DateTime.now(),
    );
    await updatePlan(updated);
    if (index == -1) {
      _plans.insert(0, updated);
      for (final dayPlans in _calendarPlans.values) {
        final dayIndex = dayPlans.indexWhere((p) => p.id == planId);
        if (dayIndex != -1) dayPlans[dayIndex] = updated;
      }
      notifyListeners();
    }
    return PlanRematchOutcome(plan: updated, matchedCount: matchedCount);
  }

  /// 最近创建的计划（创建流程头插 + createdAt 兜底）。
  /// 「创建后自动排期」用它定位刚建的计划。
  WorkoutPlan? get newestPlan {
    WorkoutPlan? newest;
    for (final p in _plans) {
      if (newest == null || p.createdAt.isAfter(newest.createdAt)) {
        newest = p;
      }
    }
    return newest;
  }

  /// 根据ID获取计划
  WorkoutPlan? getPlanById(String id) {
    return _plans.where((p) => p.id == id).firstOrNull;
  }

  /// 获取有计划的日期集合
  Set<DateTime> getDatesWithPlans() {
    return _calendarPlans.keys.map((key) => _keyToDate(key)).toSet();
  }

  /// 日期转换为key
  String _dateToKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// key转换为日期
  DateTime _keyToDate(String key) {
    final parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// 清除错误
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _plans.clear();
    _calendarPlans.clear();
    super.dispose();
  }
}
