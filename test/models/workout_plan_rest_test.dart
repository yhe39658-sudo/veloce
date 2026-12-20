import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/workout_plan.dart';

/// 每动作休息时长：PlanExercise.customRestSeconds 为空 = 沿用计划默认值。
void main() {
  group('PlanExercise rest override', () {
    test('没有单独设置时沿用计划默认值', () {
      const exercise = PlanExercise(exerciseId: 'e1', targetSets: 3, order: 0);

      expect(exercise.customRestSeconds, isNull);
      expect(exercise.hasCustomRest, isFalse);
      expect(exercise.effectiveRestSeconds(90), 90);
    });

    test('单独设置后用自己的秒数，不受计划默认值影响', () {
      const exercise = PlanExercise(
        exerciseId: 'e1',
        targetSets: 3,
        order: 0,
        customRestSeconds: 30,
      );

      expect(exercise.hasCustomRest, isTrue);
      expect(exercise.effectiveRestSeconds(90), 30);
    });

    test('copyWith 可设置并显式清空自定义休息（恢复跟随默认）', () {
      const exercise = PlanExercise(
        exerciseId: 'e1',
        targetSets: 3,
        customSets: 4,
        order: 2,
        unmatchedName: '自定义动作',
      );

      final customized = exercise.copyWith(customRestSeconds: 45);
      expect(customized.customRestSeconds, 45);
      expect(customized.targetSets, 3);
      expect(customized.customSets, 4);
      expect(customized.order, 2);
      expect(customized.unmatchedName, '自定义动作');

      final reset = customized.copyWith(customRestSeconds: null);
      expect(reset.customRestSeconds, isNull);
      expect(reset.hasCustomRest, isFalse);

      // 不传该参数时保留原值，不影响既有调用点。
      expect(customized.copyWith(targetSets: 5).customRestSeconds, 45);
    });

    test('toMap/fromMap 往返保留 custom_rest_seconds（含 null）', () {
      const withRest = PlanExercise(
        exerciseId: 'e1',
        targetSets: 3,
        order: 0,
        customRestSeconds: 45,
      );
      final map = withRest.toMap('p1');
      expect(map['custom_rest_seconds'], 45);
      expect(
        PlanExercise.fromMap({...map, 'exercise_id': 'e1'}).customRestSeconds,
        45,
      );

      const inherited = PlanExercise(exerciseId: 'e2', targetSets: 3, order: 1);
      expect(inherited.toMap('p1')['custom_rest_seconds'], isNull);
      expect(
        PlanExercise.fromMap({
          ...inherited.toMap('p1'),
          'exercise_id': 'e2',
        }).customRestSeconds,
        isNull,
      );
    });

    test('旧数据没有新字段时 customRestSeconds 视为 null', () {
      final restored = PlanExercise.fromMap({
        'plan_id': 'p1',
        'exercise_id': 'e1',
        'target_sets': 3,
        'custom_sets': null,
        'exercise_order': 0,
        'unmatched_name': null,
      });
      expect(restored.customRestSeconds, isNull);
      expect(restored.effectiveRestSeconds(75), 75);

      final fromJson = PlanExercise.fromJson({
        'exerciseId': 'e1',
        'targetSets': 3,
        'order': 0,
      });
      expect(fromJson.customRestSeconds, isNull);
    });

    test('toJson/fromJson 往返保留 customRestSeconds', () {
      const original = PlanExercise(
        exerciseId: 'e1',
        targetSets: 4,
        order: 0,
        customRestSeconds: 30,
      );
      final restored = PlanExercise.fromJson(original.toJson());
      expect(restored.customRestSeconds, 30);
      expect(restored.targetSets, 4);
    });
  });

  group('WorkoutPlan default rest', () {
    WorkoutPlan buildPlan({int? defaultRestSeconds}) {
      final exercises = [
        const PlanExercise(
          exerciseId: 'e1',
          targetSets: 3,
          order: 0,
          customRestSeconds: 30,
        ),
        const PlanExercise(exerciseId: 'e2', targetSets: 3, order: 1),
      ];
      if (defaultRestSeconds == null) {
        return WorkoutPlan(
          id: 'p1',
          name: '推举日',
          targetMuscles: const [PrimaryMuscleGroup.chest],
          exercises: exercises,
          createdAt: DateTime(2026, 1, 1),
        );
      }
      return WorkoutPlan(
        id: 'p1',
        name: '推举日',
        targetMuscles: const [PrimaryMuscleGroup.chest],
        exercises: exercises,
        createdAt: DateTime(2026, 1, 1),
        defaultRestSeconds: defaultRestSeconds,
      );
    }

    test('默认休息秒数缺省为 60，且按动作取有效值', () {
      final plan = buildPlan();
      expect(plan.defaultRestSeconds, 60);
      expect(plan.restSecondsFor(plan.exercises[0]), 30);
      expect(plan.restSecondsFor(plan.exercises[1]), 60);
    });

    test('计划默认值 90 时：自定义动作 30，未设置动作 90', () {
      final plan = buildPlan(defaultRestSeconds: 90);
      expect(plan.restSecondsFor(plan.exercises[0]), 30);
      expect(plan.restSecondsFor(plan.exercises[1]), 90);
    });

    test('toMap/fromMap 往返保留 default_rest_seconds', () {
      final plan = buildPlan(defaultRestSeconds: 90);
      final map = plan.toMap();
      expect(map['default_rest_seconds'], 90);

      final restored = WorkoutPlan.fromMap(map, exercises: plan.exercises);
      expect(restored.defaultRestSeconds, 90);
      expect(restored.exercises[0].customRestSeconds, 30);
      expect(restored.exercises[1].customRestSeconds, isNull);

      // 老数据 / 老备份里没有该列时回退到 60。
      final legacyMap = Map<String, dynamic>.from(map)
        ..remove('default_rest_seconds');
      expect(WorkoutPlan.fromMap(legacyMap).defaultRestSeconds, 60);
    });

    test('toJson/fromJson 往返保留计划默认休息与动作覆盖', () {
      final plan = buildPlan(defaultRestSeconds: 90);
      final restored = WorkoutPlan.fromJson(
        jsonDecode(jsonEncode(plan.toJson())) as Map<String, dynamic>,
      );
      expect(restored.defaultRestSeconds, 90);
      expect(restored.exercises.first.customRestSeconds, 30);
      expect(restored.exercises.last.customRestSeconds, isNull);
      expect(restored.restSecondsFor(restored.exercises.last), 90);
    });

    test('copyWith 保留或覆盖 defaultRestSeconds', () {
      final plan = buildPlan(defaultRestSeconds: 90);
      expect(plan.copyWith(name: '改名').defaultRestSeconds, 90);
      expect(plan.copyWith(defaultRestSeconds: 120).defaultRestSeconds, 120);
    });
  });
}
