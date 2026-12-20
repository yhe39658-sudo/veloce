import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/services/database_helper.dart';

/// v6 → v7：计划动作增加 target_reps（老数据默认 12）、计划增加 repeat_weekday、
/// 新增 daily_check_ins 表；旧数据必须原样保留。
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('v6 老库升级到 v7：加列/建表且老数据不丢', () async {
    final dir = await Directory.systemTemp.createTemp('wt_v7_migration');
    final path = '${dir.path}/v6_to_v7.db';
    final old = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 6,
        onCreate: (db, version) async {
          // v6 真实形态（已有 v6 的休息时长列，没有 v7 的次数/循环/签到）。
          await db.execute('''
            CREATE TABLE workout_plans (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              target_muscles TEXT NOT NULL,
              estimated_duration INTEGER DEFAULT 30,
              default_rest_seconds INTEGER NOT NULL DEFAULT 60,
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
              custom_rest_seconds INTEGER,
              exercise_order INTEGER NOT NULL,
              unmatched_name TEXT,
              FOREIGN KEY (plan_id) REFERENCES workout_plans(id) ON DELETE CASCADE
            )
          ''');
        },
      ),
    );
    await old.insert('workout_plans', {
      'id': 'p-v6',
      'name': '老计划',
      'target_muscles': '["chest"]',
      'estimated_duration': 45,
      'default_rest_seconds': 90,
      'created_at': '2026-01-01T00:00:00.000',
      'updated_at': null,
    });
    await old.insert('plan_exercises', {
      'id': 'pe-v6',
      'plan_id': 'p-v6',
      'exercise_id': 'e1',
      'target_sets': 4,
      'custom_sets': null,
      'custom_rest_seconds': 30,
      'exercise_order': 0,
      'unmatched_name': '老动作',
    });
    await old.close();

    final db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 7,
        onCreate: (db, version) async {
          fail('onCreate must not run when upgrading an existing database');
        },
        onUpgrade: (db, oldVersion, newVersion) =>
            DatabaseHelper.instance.debugOnUpgrade(db, oldVersion, newVersion),
      ),
    );

    final planCols = await db.rawQuery('PRAGMA table_info(workout_plans)');
    expect(planCols.map((c) => c['name']), contains('repeat_weekday'));
    final exerciseCols = await db.rawQuery('PRAGMA table_info(plan_exercises)');
    expect(exerciseCols.map((c) => c['name']), contains('target_reps'));
    final checkInCols = await db.rawQuery('PRAGMA table_info(daily_check_ins)');
    expect(
      checkInCols.map((c) => c['name']),
      containsAll(['date', 'checked_at']),
    );

    final plan = (await db.query('workout_plans')).single;
    expect(plan['name'], '老计划');
    expect(plan['default_rest_seconds'], 90);
    expect(plan['repeat_weekday'], isNull);
    final exercise = (await db.query('plan_exercises')).single;
    expect(exercise['target_sets'], 4);
    expect(exercise['custom_rest_seconds'], 30);
    expect(exercise['target_reps'], 12, reason: '老动作次数回退默认 12');
    expect(exercise['unmatched_name'], '老动作');

    // 新表可正常写入。
    await db.insert('daily_check_ins', {
      'date': '2026-12-19',
      'checked_at': '2026-12-19T08:00:00.000',
      'source': 'manual',
    });
    expect(await db.query('daily_check_ins'), hasLength(1));

    await db.close();
    await dir.delete(recursive: true);
  });
}
