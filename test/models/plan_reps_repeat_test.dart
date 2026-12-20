import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/weekly_plan_import.dart';
import 'package:workout_timer/models/workout_plan.dart';

/// 计划每组次数（targetReps）与周循环星期（repeatWeekday）的模型契约。
void main() {
  group('PlanExercise.targetReps', () {
    test('默认每组 12 次；copyWith / 序列化都能保留', () {
      const exercise = PlanExercise(exerciseId: 'e1', targetSets: 3, order: 0);
      expect(exercise.targetReps, 12);

      final withReps = exercise.copyWith(targetReps: 8);
      expect(withReps.targetReps, 8);
      expect(withReps.targetSets, 3);

      final map = withReps.toMap('p1');
      expect(map['target_reps'], 8);
      expect(PlanExercise.fromMap({...map, 'exercise_id': 'e1'}).targetReps, 8);

      final json = PlanExercise.fromJson(withReps.toJson());
      expect(json.targetReps, 8);
      expect(withReps.copyWith(customSets: 4).targetReps, 8);
    });

    test('旧数据没有 target_reps 时回退 12；fromJson 也认 reps 字段', () {
      final legacy = PlanExercise.fromMap({
        'exercise_id': 'e1',
        'target_sets': 3,
        'exercise_order': 0,
      });
      expect(legacy.targetReps, 12);
      expect(
        PlanExercise.fromJson({'exerciseName': 'x', 'reps': 15}).targetReps,
        15,
      );
      expect(
        PlanExercise.fromJson({'targetReps': 6, 'targetSets': 4}).targetReps,
        6,
      );
    });
  });

  group('WorkoutPlan.repeatWeekday', () {
    WorkoutPlan makePlan({int? repeatWeekday}) => WorkoutPlan(
      id: 'p1',
      name: '循环计划',
      targetMuscles: const [PrimaryMuscleGroup.chest],
      exercises: const [
        PlanExercise(exerciseId: 'e1', targetSets: 3, order: 0, targetReps: 10),
      ],
      createdAt: DateTime(2026, 1, 1),
      defaultRestSeconds: 90,
      repeatWeekday: repeatWeekday,
    );

    test('toMap/fromMap、toJson/fromJson 往返保留 repeatWeekday 与 targetReps', () {
      final plan = makePlan(repeatWeekday: 1);
      final map = plan.toMap();
      expect(map['repeat_weekday'], 1);
      final restored = WorkoutPlan.fromMap(map, exercises: plan.exercises);
      expect(restored.repeatWeekday, 1);
      expect(restored.exercises.single.targetReps, 10);

      final fromJson = WorkoutPlan.fromJson(
        jsonDecode(jsonEncode(plan.toJson())) as Map<String, dynamic>,
      );
      expect(fromJson.repeatWeekday, 1);
      expect(fromJson.exercises.single.targetReps, 10);
      expect(fromJson.defaultRestSeconds, 90);
    });

    test('默认非循环（null）；copyWith 会保留', () {
      expect(makePlan().repeatWeekday, isNull);
      expect(makePlan(repeatWeekday: 5).copyWith(name: '改名').repeatWeekday, 5);
      expect(makePlan().copyWith(repeatWeekday: 3).repeatWeekday, 3);
    });

    test('老数据缺列时回退 null', () {
      final map = makePlan(repeatWeekday: 2).toMap()..remove('repeat_weekday');
      expect(WorkoutPlan.fromMap(map).repeatWeekday, isNull);
    });
  });

  group('ExerciseEntryImport.targetReps', () {
    test('缺省 12；可解析 targetReps / reps；toJson 带出', () {
      final legacy = ExerciseEntryImport.fromJson({
        'exerciseName': 'Bench Press',
        'targetSets': 4,
      });
      expect(legacy.targetReps, 12);
      expect(ExerciseEntryImport.fromJson({'targetReps': 8}).targetReps, 8);
      expect(ExerciseEntryImport.fromJson({'reps': 15}).targetReps, 15);
      expect(
        const ExerciseEntryImport(
          exerciseName: 'Squat',
          targetSets: 5,
          targetReps: 6,
        ).toJson()['targetReps'],
        6,
      );
    });
  });
}
