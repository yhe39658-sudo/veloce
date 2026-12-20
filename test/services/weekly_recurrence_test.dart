import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/services/database_helper.dart';
import 'package:workout_timer/services/plan_repository.dart';

/// 周循环排期：导入时铺多周；每次 loadPlans 的滚动补齐；删某一天不影响其它周。
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.resetForTesting();
  });

  WorkoutPlan planFixture({
    required int? repeatWeekday,
    String id = 'p-recur',
  }) {
    return WorkoutPlan(
      id: id,
      name: '周一推举',
      targetMuscles: const [PrimaryMuscleGroup.chest],
      exercises: const [
        PlanExercise(exerciseId: 'e1', targetSets: 3, targetReps: 10, order: 0),
      ],
      createdAt: DateTime(2026, 1, 1),
      repeatWeekday: repeatWeekday,
    );
  }

  test('batchCreatePlansWithCalendar 的 repeatWeeks 会铺到后续每周同一时刻', () async {
    final repo = PlanRepository();
    final monday = DateTime(2026, 12, 21);
    final plan = planFixture(repeatWeekday: 1);
    await repo.batchCreatePlansWithCalendar([plan], [monday], repeatWeeks: 3);

    for (final date in [
      monday,
      monday.add(const Duration(days: 7)),
      monday.add(const Duration(days: 14)),
    ]) {
      final loaded = await repo.getPlansForDate(date);
      expect(loaded.map((p) => p.id), ['p-recur'], reason: '$date');
      expect(loaded.single.repeatWeekday, 1);
      expect(loaded.single.exercises.single.targetReps, 10);
    }
    expect(
      await repo.getPlansForDate(monday.add(const Duration(days: 21))),
      isEmpty,
    );
  });

  test('ensureRecurringOccurrences 滚动补到 horizon，且不把删掉的某天塞回', () async {
    final repo = PlanRepository();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final plan = planFixture(repeatWeekday: today.weekday);
    await repo.batchCreatePlansWithCalendar([plan], [today]);

    final inserted = await repo.ensureRecurringOccurrences(weeksAhead: 4);
    expect(inserted, 4);
    expect(
      (await repo.getPlansForDate(
        today.add(const Duration(days: 7)),
      )).map((p) => p.id),
      ['p-recur'],
    );
    expect(
      (await repo.getPlansForDate(
        today.add(const Duration(days: 28)),
      )).map((p) => p.id),
      ['p-recur'],
    );
    expect(
      await repo.getPlansForDate(today.add(const Duration(days: 35))),
      isEmpty,
    );

    // 用户主动删掉下周这一天：只影响这一天，之后几周还在，补齐也不会塞回。
    final nextWeek = today.add(const Duration(days: 7));
    await repo.removePlanFromDate(plan.id, nextWeek);
    expect(await repo.getPlansForDate(nextWeek), isEmpty);
    expect(
      (await repo.getPlansForDate(
        today.add(const Duration(days: 14)),
      )).map((p) => p.id),
      ['p-recur'],
    );
    await repo.ensureRecurringOccurrences(weeksAhead: 4);
    expect(await repo.getPlansForDate(nextWeek), isEmpty);
  });

  test('非循环计划（repeatWeekday=null）不会被补齐到别的日期', () async {
    final repo = PlanRepository();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final plan = planFixture(repeatWeekday: null, id: 'p-once');
    await repo.batchCreatePlansWithCalendar([plan], [today]);

    expect(await repo.ensureRecurringOccurrences(weeksAhead: 4), 0);
    expect(
      await repo.getPlansForDate(today.add(const Duration(days: 7))),
      isEmpty,
    );
  });
}
