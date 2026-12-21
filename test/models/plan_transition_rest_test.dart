import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/models/workout_plan.dart';

void main() {
  test('动作间休息按衔接取值：单独设覆盖，没设沿用计划默认', () {
    final plan = WorkoutPlan(
      id: 'p',
      name: '推拉',
      targetMuscles: const [],
      exercises: const [],
      createdAt: DateTime(2026),
      defaultRestSeconds: 60,
      transitionRestSeconds: const [120, null, 30],
    );
    expect(plan.transitionRestSecondsFor(0), 120);
    expect(plan.transitionRestSecondsFor(1), 60);
    expect(plan.transitionRestSecondsFor(2), 30);
    expect(plan.transitionRestSecondsFor(3), 60);
    expect(plan.transitionRestSecondsFor(-1), 60);
  });

  test('动作间休息能经 JSON 与数据库 Map 往返', () {
    final plan = WorkoutPlan(
      id: 'p',
      name: '推拉',
      targetMuscles: const [],
      exercises: const [],
      createdAt: DateTime(2026),
      defaultRestSeconds: 45,
      transitionRestSeconds: const [120, null],
    );
    final fromJson = WorkoutPlan.fromJson(plan.toJson());
    expect(fromJson.transitionRestSeconds, [120, null]);
    final map = plan.toMap();
    expect(jsonDecode(map['transition_rest_seconds'] as String), [120, null]);
    final fromDb = WorkoutPlan.fromMap(map);
    expect(fromDb.transitionRestSeconds, [120, null]);
    expect(fromDb.transitionRestSecondsFor(0), 120);
    expect(fromDb.transitionRestSecondsFor(1), 45);
    // v10 旧数据没有该列：按空列表处理，沿用默认。
    final oldMap = Map<String, dynamic>.from(map)
      ..remove('transition_rest_seconds');
    expect(WorkoutPlan.fromMap(oldMap).transitionRestSeconds, isEmpty);
  });
}
