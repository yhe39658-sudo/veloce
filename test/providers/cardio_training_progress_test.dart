import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/models/exercise.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/providers/training_progress_provider.dart';

Exercise _cardio(String id, {required String name, required String mode}) =>
    Exercise(
      id: id,
      name: name,
      nameEn: name,
      primaryMuscle: PrimaryMuscleGroup.cardio,
      secondaryMuscles: const [],
      equipment: 'body only',
      level: 'beginner',
      cardioMetric: mode,
      tags: const ['cardio'],
      recommendation: const ExerciseRecommendation(
        recommendedSets: 3,
        minReps: 10,
        maxReps: 12,
        restSeconds: 60,
      ),
    );

Exercise _strength(String id, String name) => Exercise(
  id: id,
  name: name,
  nameEn: name,
  primaryMuscle: PrimaryMuscleGroup.chest,
  secondaryMuscles: const [],
  equipment: 'barbell',
  level: 'beginner',
  recommendation: const ExerciseRecommendation(
    recommendedSets: 3,
    minReps: 10,
    maxReps: 12,
    restSeconds: 60,
  ),
);

final _run = _cardio('outdoor_running', name: '户外跑步', mode: 'distance');
final _rope = _cardio('Rope_Jumping', name: '跳绳', mode: 'duration');
final _bench = _strength('bench', '杠铃卧推');
final _row = _strength('row', '杠铃划船');

PlanExercise _exercise(
  Exercise exercise, {
  int index = 0,
  double? targetDistanceMeters,
  int? targetDurationMinutes,
}) => PlanExercise(
  exerciseId: exercise.id,
  exercise: exercise,
  targetSets: 3,
  targetReps: 12,
  targetDistanceMeters: targetDistanceMeters,
  targetDurationMinutes: targetDurationMinutes,
  order: index,
);

WorkoutPlan _plan(List<PlanExercise> exercises) => WorkoutPlan(
  id: 'plan-cardio',
  name: '有氧日',
  targetMuscles: const [PrimaryMuscleGroup.cardio],
  exercises: exercises,
  createdAt: DateTime(2026, 1, 1),
);

void main() {
  test('有氧计划没有组×次数：effectiveSets=0，计划总组数只算力量', () {
    final plan = _plan([
      _exercise(_bench, index: 0),
      _exercise(_run, index: 1, targetDistanceMeters: 5000),
      _exercise(_rope, index: 2, targetDurationMinutes: 15),
    ]);
    expect(plan.exercises[1].isCardio, isTrue);
    expect(plan.exercises[1].isDistanceCardio, isTrue);
    expect(plan.exercises[1].effectiveSets, 0);
    expect(plan.exercises[1].effectiveTargetDistanceMeters, 5000);
    expect(plan.exercises[2].isDistanceCardio, isFalse);
    expect(plan.exercises[2].effectiveSets, 0);
    expect(plan.exercises[2].effectiveTargetDurationMinutes, 15);
    expect(plan.totalSets, 3);
  });

  test('距离型有氧：完成记录时长+距离+配速，不写组数据/不算 1RM', () {
    final provider = TrainingProgressProvider()
      ..startPlan(_plan([_exercise(_run, targetDistanceMeters: 5000)]));
    expect(provider.totalTargetSets, 0);
    expect(provider.progressPercentage, 0);

    provider.completeCardio(durationSeconds: 1500, distanceMeters: 5000);

    expect(provider.isAllExercisesComplete, isTrue);
    expect(provider.isCurrentExerciseComplete, isTrue);
    expect(provider.progressPercentage, 1.0);
    expect(provider.totalCompletedSets, 0);
    expect(provider.getExerciseSetsData('outdoor_running'), isEmpty);
    expect(provider.getCardioDurationSeconds('outdoor_running'), 1500);
    expect(provider.getCardioDistanceMeters('outdoor_running'), 5000);

    final record = provider.generateRecord();
    expect(record.totalSets, 0);
    expect(record.exercises, hasLength(1));
    final e = record.exercises.single;
    expect(e.isCardio, isTrue);
    expect(e.completedSets, 0);
    expect(e.setsData, isNull);
    expect(e.durationSeconds, 1500);
    expect(e.distanceMeters, 5000);
    expect(e.totalVolume, 0);
    expect(record.cardioDurationSeconds, 1500);
    expect(record.cardioDistanceMeters, 5000);
    expect(record.cardioAveragePaceSecondsPerKm, 300); // 5:00 /km
    expect(record.hasCardio, isTrue);
  });

  test('时长型有氧：只记时长，没有距离/配速；完整保存字段往返', () {
    final provider = TrainingProgressProvider()
      ..startPlan(_plan([_exercise(_rope, targetDurationMinutes: 15)]));
    provider.completeCardio(durationSeconds: 840);
    final record = provider.generateRecord();
    final e = record.exercises.single;
    expect(e.durationSeconds, 840);
    expect(e.distanceMeters, isNull);
    expect(e.setsData, isNull);
    expect(record.cardioDistanceMeters, 0);
    expect(record.cardioAveragePaceSecondsPerKm, isNull);
    expect(record.totalSets, 0);
    expect(e.totalVolume, 0);
  });

  test('混合计划：力量→有氧→力量 按组/有氧步骤分别推进，不串组', () {
    final plan = _plan([
      _exercise(_bench, index: 0),
      _exercise(_run, index: 1, targetDistanceMeters: 3000),
      _exercise(_row, index: 2),
    ]);
    final provider = TrainingProgressProvider()..startPlan(plan);
    expect(provider.currentExercise?.exerciseId, 'bench');
    provider.completeSet();
    provider.completeSet();
    provider.completeSet();
    expect(provider.currentExercise?.exerciseId, 'outdoor_running');
    expect(provider.isCurrentExerciseComplete, isFalse);
    expect(provider.progressPercentage, closeTo(3 / 7, 0.0001));

    // 有氧不能调用 completeSet 记一组。
    provider.completeSet();
    expect(provider.getExerciseSetsData('outdoor_running'), isEmpty);

    provider.completeCardio(durationSeconds: 900, distanceMeters: 3000);
    expect(provider.isAllExercisesComplete, isFalse);
    expect(provider.currentExercise?.exerciseId, 'row');
    expect(provider.progressPercentage, closeTo(4 / 7, 0.0001));
    for (var i = 0; i < 3; i++) {
      provider.completeSet();
    }
    expect(provider.isAllExercisesComplete, isTrue);
    expect(provider.progressPercentage, 1.0);
    expect(provider.getExerciseSetsData('row').length, 3);
    final record = provider.generateRecord();
    expect(record.totalSets, 6);
    expect(record.cardioExercises, hasLength(1));
    expect(record.cardioExercises.single.exerciseId, 'outdoor_running');
    expect(record.exercises.where((e) => e.exerciseId == 'row'), isNotEmpty);

    provider.endPlan();
    expect(provider.isPlanMode, isFalse);
    expect(provider.cardioDurations, isEmpty);
  });

  test('有氧未完成时不生成有氧记录；完成后 endPlan 清空', () {
    final provider = TrainingProgressProvider()
      ..startPlan(_plan([_exercise(_run, targetDistanceMeters: 3000)]));
    expect(provider.generateRecord().exercises, isEmpty);
    provider.completeCardio(durationSeconds: 600, distanceMeters: 2000);
    provider.endPlan();
    expect(provider.isPlanMode, isFalse);
    expect(provider.completedCardioCount, 0);
  });
}
