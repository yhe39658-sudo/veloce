import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/services/database_helper.dart';
import 'package:workout_timer/services/exercise_service.dart';
import 'package:workout_timer/services/plan_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await ExerciseService.loadExercises();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ServiceLocator.setup();
    await DatabaseHelper.resetForTesting();
  });

  test('真实数据库：老计划无详情动作重新匹配并持久化，重读有详情/部位', () async {
    final repo = PlanRepository();
    final broken = WorkoutPlan(
      id: 'broken-db-plan',
      name: 'AI 训练计划 - 第4天',
      targetMuscles: const [],
      createdAt: DateTime(2026, 12, 21),
      defaultRestSeconds: 60,
      repeatWeekday: 4,
      repeatWeekdays: const [4],
      exercises: const [
        PlanExercise(
          exerciseId: 'unmatched_1',
          unmatchedName: '标准深蹲',
          targetSets: 4,
          targetReps: 20,
          customRestSeconds: 60,
          order: 0,
        ),
        PlanExercise(
          exerciseId: 'unmatched_2',
          unmatchedName: '保加利亚分腿蹲',
          targetSets: 3,
          targetReps: 24,
          order: 1,
        ),
        PlanExercise(
          exerciseId: 'unmatched_3',
          unmatchedName: '单腿臀桥',
          targetSets: 3,
          targetReps: 30,
          order: 2,
        ),
        PlanExercise(
          exerciseId: 'unmatched_4',
          unmatchedName: '行进弓步',
          targetSets: 3,
          targetReps: 24,
          customRestSeconds: 90,
          order: 3,
        ),
      ],
    );
    await repo.createPlan(broken);
    final provider = PlanProvider(repository: repo);
    await provider.loadPlans();
    final loaded = provider.plans.single;
    expect(loaded.exercises.every((e) => !e.hasDetails), isTrue);
    final outcome = await provider.rematchUnmatchedExercises(loaded.id);
    expect(outcome, isNotNull);
    expect(outcome!.matchedCount, 4);
    expect(outcome.plan.targetMuscles, [PrimaryMuscleGroup.legs]);
    expect(outcome.plan.exercises.map((e) => e.exerciseId), [
      'Bodyweight_Squat',
      'bulgarian_split_squat',
      'Single_Leg_Glute_Bridge',
      'Bodyweight_Walking_Lunge',
    ]);
    final reloaded = (await repo.getAllPlans(
      exercises: ExerciseService.allExercises,
    )).single;
    expect(reloaded.exercises.every((e) => e.exercise != null), isTrue);
    expect(
      reloaded.exercises.every(
        (e) => e.exercise!.primaryMuscle == PrimaryMuscleGroup.legs,
      ),
      isTrue,
    );
    expect(reloaded.targetMuscles, [PrimaryMuscleGroup.legs]);
    expect(reloaded.exercises.map((e) => e.targetReps), [20, 24, 30, 24]);
    expect(reloaded.exercises[0].customRestSeconds, 60);
    expect(reloaded.exercises[3].customRestSeconds, 90);
  });
}
