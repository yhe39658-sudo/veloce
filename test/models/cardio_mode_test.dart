import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/models/cardio_mode.dart';
import 'package:workout_timer/models/exercise.dart';
import 'package:workout_timer/models/muscle_group.dart';

Exercise _exercise(String id, String nameEn) => Exercise(
  id: id,
  name: nameEn,
  nameEn: nameEn,
  primaryMuscle: PrimaryMuscleGroup.cardio,
  secondaryMuscles: const [],
  equipment: 'body only',
  level: 'beginner',
  recommendation: const ExerciseRecommendation(
    recommendedSets: 3,
    minReps: 10,
    maxReps: 12,
    restSeconds: 60,
  ),
);

void main() {
  test('有氧模式跟动作走：跑步→跑步，快走→快走，游泳→游泳', () {
    expect(
      cardioModeForExercise(_exercise('outdoor_running', 'Outdoor Running')),
      CardioMode.running,
    );
    expect(
      cardioModeForExercise(
        _exercise('Running_Treadmill', 'Running, Treadmill'),
      ),
      CardioMode.running,
    );
    expect(
      cardioModeForExercise(_exercise('brisk_walking', 'Brisk Walking')),
      CardioMode.walking,
    );
    expect(
      cardioModeForExercise(_exercise('swimming', 'Swimming')),
      CardioMode.swimming,
    );
  });

  test('其它有氧走通用训练计时流程；力量动作不进入有氧模式', () {
    expect(
      cardioModeForExercise(_exercise('Rope_Jumping', 'Rope Jumping')),
      isNull,
    );
    expect(
      cardioModeForExercise(_exercise('outdoor_cycling', 'Outdoor Cycling')),
      isNull,
    );
    final strength = Exercise(
      id: 'bench',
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
    expect(cardioModeForExercise(strength), isNull);
    expect(cardioModeForExercise(null), isNull);
  });

  test('只有跑步/快走用 GPS，游泳不用 GPS（结束时录入距离）', () {
    expect(CardioMode.running.usesGps, isTrue);
    expect(CardioMode.walking.usesGps, isTrue);
    expect(CardioMode.swimming.usesGps, isFalse);
  });
}
