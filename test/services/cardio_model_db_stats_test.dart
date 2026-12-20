import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/models/exercise.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/set_data.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/models/workout_record.dart';
import 'package:workout_timer/services/database_helper.dart';
import 'package:workout_timer/services/plan_repository.dart';
import 'package:workout_timer/services/stats_calculator_service.dart';

Exercise _cardio(String id, String name, String mode) => Exercise(
  id: id,
  name: name,
  nameEn: name,
  primaryMuscle: PrimaryMuscleGroup.cardio,
  secondaryMuscles: const [],
  equipment: 'body only',
  level: 'beginner',
  cardioMetric: mode,
  recommendation: const ExerciseRecommendation(
    recommendedSets: 3,
    minReps: 10,
    maxReps: 12,
    restSeconds: 60,
  ),
);

Exercise _chest(String id) => Exercise(
  id: id,
  name: '卧推',
  nameEn: 'Bench Press',
  primaryMuscle: PrimaryMuscleGroup.chest,
  secondaryMuscles: const [],
  equipment: 'barbell',
  level: 'beginner',
  recommendation: const ExerciseRecommendation(
    recommendedSets: 3,
    minReps: 8,
    maxReps: 12,
    restSeconds: 60,
  ),
);

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('Exercise cardioMetric：6 条按距离、9 条按时长', () async {
    // 直接读精选资产在 exercise_library_test 已测加载；这里验证模型 getter。
    final run = _cardio('outdoor_running', '户外跑步', 'distance');
    expect(run.isCardio, isTrue);
    expect(run.cardioTrackingMode, 'distance');
    expect(run.isDistanceCardio, isTrue);
    final rope = _cardio('Rope_Jumping', '跳绳', 'duration');
    expect(rope.cardioTrackingMode, 'duration');
    expect(rope.isDistanceCardio, isFalse);
    expect(_chest('bench').cardioTrackingMode, isNull);
  });

  test('PlanExercise 有氧字段 JSON/Map 往返；组数次数不再参与', () {
    final run = _cardio('outdoor_running', '户外跑步', 'distance');
    final original = PlanExercise(
      exerciseId: run.id,
      exercise: run,
      targetSets: 3,
      targetReps: 12,
      targetDurationMinutes: null,
      targetDistanceMeters: 5000,
      order: 1,
    );
    final fromJson = PlanExercise.fromJson(original.toJson());
    expect(fromJson.targetDistanceMeters, 5000);
    expect(fromJson.targetDurationMinutes, isNull);
    expect(fromJson.copyWith(exercise: run).effectiveSets, 0);

    final fromMap = PlanExercise.fromMap(original.toMap('p1'), exercise: run);
    expect(fromMap.targetDistanceMeters, 5000);
    expect(fromMap.effectiveSets, 0);
    expect(
      original.copyWith(targetDurationMinutes: 30).targetDurationMinutes,
      30,
    );

    final rope = PlanExercise(
      exerciseId: 'Rope_Jumping',
      exercise: _cardio('Rope_Jumping', '跳绳', 'duration'),
      targetSets: 3,
      targetDurationMinutes: 20,
      order: 2,
    );
    expect(PlanExercise.fromJson(rope.toJson()).targetDurationMinutes, 20);
  });

  test('RecordedExercise 有氧字段：JSON/Map 往返，容量=0、不参与迁移', () {
    final run = _cardio('outdoor_running', '户外跑步', 'distance');
    final e = RecordedExercise(
      exerciseId: run.id,
      exercise: run,
      completedSets: 0,
      durationSeconds: 1500,
      distanceMeters: 5000,
    );
    final map = e.toMap('rec1');
    expect(map['duration_seconds'], 1500);
    expect(map['distance_meters'], 5000);
    expect(map['completed_sets'], 0);
    expect(map['per_set_data'], isNull);

    final restored = RecordedExercise.fromMap({
      ...map,
      'id': 're1',
    }, exercise: run);
    expect(restored.isCardio, isTrue);
    expect(restored.durationSeconds, 1500);
    expect(restored.distanceMeters, 5000);
    expect(restored.totalVolume, 0);
    expect(restored.bodyweightAdjustedVolume(70), 0);
    expect(restored.needsMigration, isFalse);

    final jsonBack = RecordedExercise.fromJson({
      ...e.toJson(),
      'sets_data': null,
    });
    expect(jsonBack.durationSeconds, 1500);
    expect(jsonBack.distanceMeters, 5000);
  });

  test('统计：有氧只算总时长/总距离/平均配速，不算组数、容量和 1RM', () {
    final calc = StatsCalculatorService();
    final run = _cardio('outdoor_running', '户外跑步', 'distance');
    final rope = _cardio('Rope_Jumping', '跳绳', 'duration');
    final bench = _chest('bench');
    final date = DateTime(2026, 12, 20);

    final record = WorkoutRecord(
      id: 'r1',
      date: date,
      durationSeconds: 2400,
      trainedMuscles: const [PrimaryMuscleGroup.cardio],
      planId: 'p1',
      planName: '有氧日',
      totalSets: 0,
      createdAt: date,
      exercises: [
        RecordedExercise(
          exerciseId: run.id,
          exercise: run,
          completedSets: 0,
          durationSeconds: 1200,
          distanceMeters: 4000,
          // 即使有脏的组数据，有氧也不参与 1RM/容量。
          setsData: const [SetData(setNumber: 1, reps: 10, weight: 80)],
        ),
        RecordedExercise(
          exerciseId: rope.id,
          exercise: rope,
          completedSets: 0,
          durationSeconds: 600,
        ),
        RecordedExercise(
          exerciseId: bench.id,
          exercise: bench,
          completedSets: 1,
          maxWeight: 60,
          setsData: const [SetData(setNumber: 1, reps: 10, weight: 60)],
        ),
      ],
    );

    final summary = calc.calculateCardioSummary([record]);
    expect(summary.totalDurationSeconds, 1800);
    expect(summary.totalDistanceMeters, 4000);
    expect(summary.averagePaceSecondsPerKm, 300); // 只按有距离的：1200s / 4km
    expect(summary.hasData, isTrue);

    final sets = calc.calculateSetsPerMuscleGroup([record]);
    expect(sets[PrimaryMuscleGroup.chest], 1);
    expect(sets.containsKey(PrimaryMuscleGroup.cardio), isFalse);

    final volume = calc.calculateTotalVolume([record]);
    expect(volume, closeTo(600, 0.01)); // 只有卧推 60×10；有氧 0

    final trends = calc.calculateEstimated1RMTrend([record]);
    expect(trends.keys, ['卧推']);
    expect(trends.values.single, hasLength(1));
  });

  test('DB v8→v9：plan_exercises / record_exercises 加有氧列，旧数据保留', () async {
    final dir = await Directory.systemTemp.createTemp('wt_v9_migration');
    final path = '${dir.path}/v8_to_v9.db';
    final old = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 8,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE plan_exercises (
              id TEXT PRIMARY KEY,
              plan_id TEXT NOT NULL,
              exercise_id TEXT NOT NULL,
              target_sets INTEGER NOT NULL DEFAULT 3,
              target_reps INTEGER NOT NULL DEFAULT 12,
              custom_sets INTEGER,
              custom_rest_seconds INTEGER,
              exercise_order INTEGER NOT NULL,
              unmatched_name TEXT
            )
          ''');
          await db.execute('''
            CREATE TABLE record_exercises (
              id TEXT PRIMARY KEY,
              record_id TEXT NOT NULL,
              exercise_id TEXT NOT NULL,
              completed_sets INTEGER NOT NULL,
              max_weight REAL,
              per_set_data TEXT
            )
          ''');
        },
      ),
    );
    await old.insert('plan_exercises', {
      'id': 'pe-old',
      'plan_id': 'p-old',
      'exercise_id': 'bench',
      'target_sets': 4,
      'target_reps': 9,
      'exercise_order': 0,
      'unmatched_name': '老动作',
    });
    await old.insert('record_exercises', {
      'id': 're-old',
      'record_id': 'r-old',
      'exercise_id': 'bench',
      'completed_sets': 4,
      'max_weight': 62.5,
    });
    await old.close();

    final db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 9,
        onCreate: (db, version) {
          fail('onCreate must not run when upgrading an existing database');
        },
        onUpgrade: (db, oldVersion, newVersion) =>
            DatabaseHelper.instance.debugOnUpgrade(db, oldVersion, newVersion),
      ),
    );
    final planCols = (await db.rawQuery(
      'PRAGMA table_info(plan_exercises)',
    )).map((c) => c['name']).toSet();
    expect(
      planCols,
      containsAll(['target_duration_minutes', 'target_distance_meters']),
    );
    final recCols = (await db.rawQuery(
      'PRAGMA table_info(record_exercises)',
    )).map((c) => c['name']).toSet();
    expect(recCols, containsAll(['duration_seconds', 'distance_meters']));

    final oldPlan = (await db.query('plan_exercises')).single;
    expect(oldPlan['target_sets'], 4);
    expect(oldPlan['target_reps'], 9);
    expect(oldPlan['unmatched_name'], '老动作');
    expect(oldPlan['target_duration_minutes'], isNull);
    expect(oldPlan['target_distance_meters'], isNull);
    final oldRec = (await db.query('record_exercises')).single;
    expect(oldRec['completed_sets'], 4);
    expect(oldRec['max_weight'], 62.5);
    expect(oldRec['duration_seconds'], isNull);

    await db.update(
      'plan_exercises',
      {'target_duration_minutes': 30, 'target_distance_meters': 5000},
      where: 'id = ?',
      whereArgs: ['pe-old'],
    );
    await db.update(
      'record_exercises',
      {'duration_seconds': 1800, 'distance_meters': 6000},
      where: 'id = ?',
      whereArgs: ['re-old'],
    );
    final updatedPlan = (await db.query('plan_exercises')).single;
    expect(updatedPlan['target_duration_minutes'], 30);
    expect(updatedPlan['target_distance_meters'], 5000);
    final updatedRec = (await db.query('record_exercises')).single;
    expect(updatedRec['duration_seconds'], 1800);
    expect(updatedRec['distance_meters'], 6000);

    await db.close();
    await dir.delete(recursive: true);
  });

  test('PlanRepository 保存并回读有氧目标距离/目标时长（新 schema）', () async {
    await DatabaseHelper.resetForTesting();
    final repo = PlanRepository();
    final run = _cardio('outdoor_running', '户外跑步', 'distance');
    final rope = _cardio('Rope_Jumping', '跳绳', 'duration');
    final plan = WorkoutPlan(
      id: 'p-cardio',
      name: '有氧计划',
      targetMuscles: const [PrimaryMuscleGroup.cardio],
      exercises: [
        PlanExercise(
          exerciseId: run.id,
          targetSets: 3,
          targetDistanceMeters: 5000,
          order: 0,
        ),
        PlanExercise(
          exerciseId: rope.id,
          targetSets: 3,
          targetDurationMinutes: 20,
          order: 1,
        ),
      ],
      createdAt: DateTime(2026, 1, 1),
    );
    await repo.createPlan(plan);
    final loaded = await repo.getAllPlans(exercises: [run, rope]);
    expect(loaded, hasLength(1));
    final loadedPlan = loaded.single;
    expect(loadedPlan.totalSets, 0);
    final loadedRun = loadedPlan.exercises.firstWhere(
      (e) => e.exerciseId == 'outdoor_running',
    );
    expect(loadedRun.targetDistanceMeters, 5000);
    expect(loadedRun.targetDurationMinutes, isNull);
    expect(loadedRun.isCardio, isTrue);
    expect(loadedRun.effectiveSets, 0);
    final loadedRope = loadedPlan.exercises.firstWhere(
      (e) => e.exerciseId == 'Rope_Jumping',
    );
    expect(loadedRope.targetDurationMinutes, 20);
    expect(loadedRope.targetDistanceMeters, isNull);
  });
}
