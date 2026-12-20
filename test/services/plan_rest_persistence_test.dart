import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/services/database_helper.dart';
import 'package:workout_timer/services/plan_repository.dart';

/// 每动作休息时长落到 SQLite：v5→v6 迁移 + PlanRepository 往返。
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  WorkoutPlan restPlan({
    int defaultRestSeconds = 90,
    int? firstCustomRest,
    int? secondCustomRest,
  }) {
    return WorkoutPlan(
      id: 'plan-rest-1',
      name: '推举日',
      targetMuscles: const [PrimaryMuscleGroup.chest],
      defaultRestSeconds: defaultRestSeconds,
      exercises: [
        PlanExercise(
          exerciseId: 'e1',
          targetSets: 3,
          order: 0,
          customRestSeconds: firstCustomRest,
        ),
        PlanExercise(
          exerciseId: 'e2',
          targetSets: 4,
          order: 1,
          customRestSeconds: secondCustomRest,
        ),
      ],
      createdAt: DateTime(2026, 1, 1),
    );
  }

  group('PlanRepository rest round-trip (fresh v6 schema)', () {
    setUp(() async {
      await DatabaseHelper.resetForTesting();
    });

    test('createPlan/getAllPlans 保留计划默认休息和每动作休息覆盖', () async {
      final repository = PlanRepository();
      await repository.createPlan(
        restPlan(firstCustomRest: 30, secondCustomRest: null),
      );

      final loaded = await repository.getAllPlans();
      expect(loaded, hasLength(1));
      expect(loaded.single.defaultRestSeconds, 90);
      expect(loaded.single.exercises, hasLength(2));
      expect(loaded.single.exercises[0].customRestSeconds, 30);
      expect(loaded.single.exercises[1].customRestSeconds, isNull);
      expect(loaded.single.restSecondsFor(loaded.single.exercises[0]), 30);
      expect(loaded.single.restSecondsFor(loaded.single.exercises[1]), 90);
    });

    test('updatePlan 能保存改后的默认值、自定义值，以及清空覆盖回默认', () async {
      final repository = PlanRepository();
      await repository.createPlan(
        restPlan(firstCustomRest: 30, secondCustomRest: null),
      );
      final loaded = (await repository.getAllPlans()).single;

      final updated = loaded.copyWith(
        defaultRestSeconds: 120,
        exercises: [
          loaded.exercises[0].copyWith(customRestSeconds: null),
          loaded.exercises[1].copyWith(customRestSeconds: 45),
        ],
      );
      await repository.updatePlan(updated);

      final reloaded = (await repository.getAllPlans()).single;
      expect(reloaded.defaultRestSeconds, 120);
      expect(reloaded.exercises[0].customRestSeconds, isNull);
      expect(reloaded.exercises[0].effectiveRestSeconds(120), 120);
      expect(reloaded.exercises[1].customRestSeconds, 45);
      expect(reloaded.exercises[1].effectiveRestSeconds(120), 45);
    });
  });

  group('Database v5 → v6 migration (per-exercise rest duration)', () {
    test('v5 老库升级后新增列，老计划默认回退 60 秒、老动作无覆盖', () async {
      final dir = await Directory.systemTemp.createTemp('wt_rest_migration');
      final path = '${dir.path}/v5_to_v6.db';
      final old = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 5,
          onCreate: (db, version) async {
            // v5 真实形态：workout_plans / plan_exercises 都没有休息相关列。
            await db.execute('''
              CREATE TABLE workout_plans (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                target_muscles TEXT NOT NULL,
                estimated_duration INTEGER DEFAULT 30,
                created_at TEXT NOT NULL,
                updated_at TEXT
              )
            ''');
            await db.execute('''
              CREATE TABLE plan_exercises (
                id TEXT PRIMARY KEY,
                plan_id TEXT NOT NULL,
                exercise_id TEXT NOT NULL,
                target_sets INTEGER NOT NULL DEFAULT 3,
                custom_sets INTEGER,
                exercise_order INTEGER NOT NULL,
                unmatched_name TEXT,
                FOREIGN KEY (plan_id) REFERENCES workout_plans(id) ON DELETE CASCADE
              )
            ''');
          },
        ),
      );
      await old.insert('workout_plans', {
        'id': 'legacy-plan',
        'name': '老计划',
        'target_muscles': '["chest"]',
        'estimated_duration': 30,
        'created_at': '2026-01-01T00:00:00.000',
        'updated_at': null,
      });
      await old.insert('plan_exercises', {
        'id': 'legacy-pe',
        'plan_id': 'legacy-plan',
        'exercise_id': 'e1',
        'target_sets': 3,
        'custom_sets': null,
        'exercise_order': 0,
        'unmatched_name': null,
      });
      await old.close();

      final db = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 6,
          onCreate: (db, version) async {
            fail('onCreate must not run when upgrading an existing database');
          },
          onUpgrade: (db, oldVersion, newVersion) => DatabaseHelper.instance
              .debugOnUpgrade(db, oldVersion, newVersion),
        ),
      );

      final planCols = await db.rawQuery('PRAGMA table_info(workout_plans)');
      expect(planCols.map((c) => c['name']), contains('default_rest_seconds'));
      final exerciseCols = await db.rawQuery(
        'PRAGMA table_info(plan_exercises)',
      );
      expect(
        exerciseCols.map((c) => c['name']),
        contains('custom_rest_seconds'),
      );

      final plans = await db.query('workout_plans');
      expect(plans, hasLength(1));
      expect(plans.single['default_rest_seconds'], 60);
      final exercises = await db.query('plan_exercises');
      expect(exercises, hasLength(1));
      expect(exercises.single['custom_rest_seconds'], isNull);
      expect(exercises.single['target_sets'], 3);

      await db.close();
      await dir.delete(recursive: true);
    });
  });
}
