import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/set_data.dart';
import 'package:workout_timer/models/workout_record.dart';
import 'package:workout_timer/services/calorie_calculator_service.dart';
import 'package:workout_timer/services/user_preferences_service.dart';

void main() {
  test('Mifflin-St Jeor：男 +5、女 -161，缺性别或资料返回 null', () {
    expect(
      CalorieCalculatorService.calculateBmr(
        gender: 'male',
        age: 30,
        heightCm: 175,
        weightKg: 70,
      ),
      closeTo(1648.75, 0.01),
    );
    expect(
      CalorieCalculatorService.calculateBmr(
        gender: 'female',
        age: 30,
        heightCm: 165,
        weightKg: 60,
      ),
      closeTo(1320.25, 0.01),
    );
    expect(
      CalorieCalculatorService.calculateBmr(
        gender: '',
        age: 30,
        heightCm: 175,
        weightKg: 70,
      ),
      isNull,
    );
    expect(
      CalorieCalculatorService.calculateBmr(
        gender: 'male',
        age: 30,
        heightCm: 0,
        weightKg: 70,
      ),
      isNull,
    );
  });

  test('有氧热量的 MET 公式与跑步/快走/游泳取项', () {
    const running = RecordedExercise(
      exerciseId: 'outdoor_running',
      completedSets: 0,
      durationSeconds: 1800,
      distanceMeters: 5000,
    );
    // 10 km/h → MET 11.0；11×3.5×70/200×30 = 404.25
    expect(CalorieCalculatorService.cardioMet(running), 11.0);
    expect(
      CalorieCalculatorService.estimateCardioKcal(running, 70),
      closeTo(404.25, 0.01),
    );
    const walking = RecordedExercise(
      exerciseId: 'brisk_walking',
      completedSets: 0,
      durationSeconds: 1800,
      distanceMeters: 3000,
    );
    expect(CalorieCalculatorService.cardioMet(walking), 4.3);
    const swimming = RecordedExercise(
      exerciseId: 'swimming',
      completedSets: 0,
      durationSeconds: 1200,
      distanceMeters: 500,
    );
    expect(CalorieCalculatorService.cardioMet(swimming), 5.8);
  });

  test('力量以总负荷+时长修正 MET；负荷越大 MET 越高', () {
    RecordedExercise ex(double weight) => RecordedExercise(
      exerciseId: 'bench',
      completedSets: 3,
      setsData: List.generate(
        3,
        (i) => SetData(setNumber: i + 1, reps: 10, weight: weight),
      ),
    );
    final light = CalorieCalculatorService.strengthMet(
      exercise: ex(10),
      weightKg: 70,
      minutes: 10,
    );
    final heavy = CalorieCalculatorService.strengthMet(
      exercise: ex(80),
      weightKg: 70,
      minutes: 10,
    );
    expect(light, greaterThanOrEqualTo(3.5));
    expect(heavy, greaterThan(light));
    expect(heavy, greaterThanOrEqualTo(6.0));
    expect(heavy, lessThanOrEqualTo(7.5));
  });

  test('记录里每个动作都有估算，总消耗与每日缺口一致', () {
    final record = WorkoutRecord(
      id: 'r1',
      date: DateTime(2026, 12, 21),
      durationSeconds: 1800,
      trainedMuscles: [PrimaryMuscleGroup.chest],
      exercises: [
        RecordedExercise(
          exerciseId: 'bench',
          completedSets: 2,
          setsData: [
            SetData(setNumber: 1, reps: 10, weight: 50),
            SetData(setNumber: 2, reps: 10, weight: 50),
          ],
        ),
        RecordedExercise(
          exerciseId: 'outdoor_running',
          completedSets: 0,
          durationSeconds: 600,
          distanceMeters: 2000,
        ),
      ],
      totalSets: 2,
      createdAt: DateTime(2026, 12, 21, 10),
    );
    final per = CalorieCalculatorService.estimateRecordExercises(record, 70)!;
    expect(per, hasLength(2));
    expect(per[0], greaterThan(0));
    expect(per[1], greaterThan(0));
    final total = CalorieCalculatorService.estimateRecordTotalKcal(record, 70);
    expect(total, greaterThan(per[0]));
    expect(CalorieCalculatorService.estimateRecordExercises(record, 0), isNull);

    const prefs = UserPreferences(
      gender: 'male',
      age: 30,
      heightCm: 175,
      bodyWeight: 70,
    );
    final balance = CalorieCalculatorService.dailyBalance(
      preferences: prefs,
      records: [record],
      date: DateTime(2026, 12, 21),
      intakeKcal: 1800,
    );
    expect(balance.bmrKcal, isNotNull);
    expect(balance.workoutKcal, total);
    expect(balance.totalExpenditureKcal, greaterThan(balance.bmrKcal!));
    expect(balance.deficitKcal, balance.totalExpenditureKcal!.round() - 1800);
    // 其他日期的记录不计入当天训练消耗。
    final otherDay = CalorieCalculatorService.dailyBalance(
      preferences: prefs,
      records: [record],
      date: DateTime(2026, 12, 22),
      intakeKcal: 1800,
    );
    expect(otherDay.workoutKcal, 0);
  });
}
