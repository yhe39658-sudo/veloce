import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/set_data.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/providers/training_progress_provider.dart';

/// 计划里写好每组次数：完成一组自动记 SetData(reps=targetReps)，不再靠弹窗。
void main() {
  WorkoutPlan planWithReps() => WorkoutPlan(
    id: 'plan-reps',
    name: '推举日',
    targetMuscles: const [PrimaryMuscleGroup.chest],
    exercises: const [
      PlanExercise(exerciseId: 'e1', targetSets: 2, targetReps: 10, order: 0),
      PlanExercise(exerciseId: 'e2', targetSets: 1, targetReps: 8, order: 1),
    ],
    createdAt: DateTime(2026, 1, 1),
  );

  test('completeSet 自动按计划次数给当前组记一条 SetData', () {
    final provider = TrainingProgressProvider()..startPlan(planWithReps());

    provider.completeSet();
    expect(provider.getExerciseSetsData('e1'), [
      const SetData(setNumber: 1, reps: 10),
    ]);

    provider.completeSet(); // e1 第 2 组完成 → 自动切到 e2
    expect(provider.getExerciseSetsData('e1').length, 2);
    expect(provider.getExerciseSetsData('e1')[1].reps, 10);
    expect(provider.currentExercise?.exerciseId, 'e2');

    provider.completeSet();
    expect(provider.getExerciseSetsData('e2'), [
      const SetData(setNumber: 1, reps: 8),
    ]);

    final record = provider.generateRecord();
    expect(record.exercises.first.setsData?.map((s) => s.reps), [10, 10]);
    expect(record.exercises.last.setsData?.single.reps, 8);
  });

  test('该组已有手动数据（如重量）时保留原数据，不重复追加', () {
    final provider = TrainingProgressProvider()..startPlan(planWithReps());
    provider.addSetData('e1', const SetData(setNumber: 1, reps: 9, weight: 60));

    provider.completeSet();
    final sets = provider.getExerciseSetsData('e1');
    expect(sets, hasLength(1));
    expect(sets.single.reps, 9);
    expect(sets.single.weight, 60);
    expect(provider.getMaxWeight('e1'), 60);
  });

  test('只有次数没有重量时 maxWeight 为 null（不是 0.0）', () {
    final provider = TrainingProgressProvider()..startPlan(planWithReps());
    provider.completeSet();
    expect(provider.getMaxWeight('e1'), isNull);
    final record = provider.generateRecord();
    expect(record.exercises.first.maxWeight, isNull);
    expect(record.exercises.first.setsData, isNotEmpty);
  });

  test('endPlan 后今天不再自动载入排期计划（除非用户手动重新选）', () {
    final provider = TrainingProgressProvider();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    expect(provider.isAutoPlanDismissed(today), isFalse);
    provider.startPlan(planWithReps());
    provider.endPlan();
    expect(provider.isAutoPlanDismissed(today), isTrue);
    expect(
      provider.isAutoPlanDismissed(today.add(const Duration(days: 1))),
      isFalse,
    );
  });
}
