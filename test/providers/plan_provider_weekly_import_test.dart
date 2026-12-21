import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/models/weekly_plan_import.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/services/plan_repository.dart';

/// 周计划导入后：计划带 repeatWeekday/targetReps，自动排到后续每一周（内存日历同步）。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ServiceLocator.setup();
  });

  test('importWeeklyPlanWithMatches 写入循环星期、计划次数，并直接排上多周', () async {
    final repo = _CapturingRepository();
    final provider = PlanProvider(repository: repo);
    final plan = WeeklyPlanImport(
      name: '三分化',
      days: [
        DailyPlanImport(
          dayOfWeek: 1,
          targetMuscles: const ['chest'],
          exercises: const [
            ExerciseEntryImport(
              exerciseName: '无法匹配的测试动作',
              targetSets: 4,
              targetReps: 9,
            ),
          ],
        ),
      ],
    );
    final startMonday = DateTime(2026, 12, 21);
    await provider.importWeeklyPlanWithMatches(plan, startMonday, {});

    expect(repo.capturedRepeatWeeks, PlanProvider.weeklyRecurrenceWeeks);
    final saved = repo.capturedPlans.single;
    expect(saved.repeatWeekday, 1);
    expect(saved.exercises.single.targetReps, 9);
    expect(saved.exercises.single.targetSets, 4);

    // 内存日历：导入的周一和之后每周一都能直接取到，不用用户再排。
    for (final date in [
      startMonday,
      startMonday.add(const Duration(days: 7)),
      startMonday.add(const Duration(days: 7 * 11)),
    ]) {
      final plans = provider.getPlansForDate(date);
      expect(plans, hasLength(1));
      expect(plans.single.repeatWeekday, 1);
    }
    expect(
      provider.getPlansForDate(startMonday.add(const Duration(days: 7 * 12))),
      isEmpty,
    );
  });

  test('有氧动作导入目标时间/距离；只今天不设循环星期、只排一次', () async {
    final repo = _CapturingRepository();
    final provider = PlanProvider(repository: repo);
    final plan = WeeklyPlanImport(
      name: '有氧日',
      days: [
        DailyPlanImport(
          dayOfWeek: 1,
          targetMuscles: const ['cardio'],
          exercises: const [
            ExerciseEntryImport(
              exerciseName: '无法匹配的测试动作A',
              targetDurationMinutes: 30,
            ),
            ExerciseEntryImport(
              exerciseName: '无法匹配的测试动作B',
              targetDistanceMeters: 3000,
            ),
          ],
        ),
      ],
    );
    final today = DateTime(2026, 12, 21);
    await provider.importWeeklyPlanWithMatches(
      plan,
      today,
      {},
      repeatWeekly: false,
    );
    expect(repo.capturedRepeatWeeks, 1);
    final saved = repo.capturedPlans.single;
    expect(saved.repeatWeekday, isNull);
    expect(saved.exercises[0].targetDurationMinutes, 30);
    expect(saved.exercises[1].targetDistanceMeters, 3000);
    expect(provider.getPlansForDate(today), hasLength(1));
    expect(
      provider.getPlansForDate(today.add(const Duration(days: 7))),
      isEmpty,
    );
  });
}

class _CapturingRepository extends PlanRepository {
  List<WorkoutPlan> capturedPlans = [];
  int capturedRepeatWeeks = 0;

  @override
  Future<List<String>> batchCreatePlansWithCalendar(
    List<WorkoutPlan> plans,
    List<DateTime> dates, {
    int repeatWeeks = 1,
  }) async {
    capturedPlans = plans;
    capturedRepeatWeeks = repeatWeeks;
    return plans.map((p) => p.id).toList();
  }
}
