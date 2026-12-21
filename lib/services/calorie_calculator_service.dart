import 'dart:math' as math;

import '../models/cardio_mode.dart';
import '../models/workout_record.dart';
import 'user_preferences_service.dart';

/// 每日能量平衡（摄入 / 消耗 / 缺口）。
class DailyEnergyBalance {
  final double? bmrKcal;
  final double? dailyActivityKcal;
  final int workoutKcal;
  final int intakeKcal;

  const DailyEnergyBalance({
    required this.bmrKcal,
    required this.dailyActivityKcal,
    required this.workoutKcal,
    required this.intakeKcal,
  });

  /// 基础代谢 + 日常活动 + 当天训练；资料不全时为 null。
  double? get totalExpenditureKcal => bmrKcal == null
      ? null
      : bmrKcal! + (dailyActivityKcal ?? 0) + workoutKcal;

  /// 缺口 = 消耗 − 摄入；负值表示盈余。
  int? get deficitKcal => totalExpenditureKcal == null
      ? null
      : totalExpenditureKcal!.round() - intakeKcal;
}

/// 热量估算（全部是估算值，仅供健身参考，不构成医疗/营养建议）。
///
/// 活动消耗公式：`kcal = MET × 3.5 × 体重(kg) ÷ 200 × 分钟`。
class CalorieCalculatorService {
  /// 日常活动系数（轻度活动，基础代谢之外的日常走动/家务等）。
  static const double dailyActivityFactor = 1.375;

  /// Mifflin-St Jeor 基础代谢公式（kcal/天）。
  static double? calculateBmr({
    required String gender,
    required int age,
    required double heightCm,
    required double weightKg,
  }) {
    if (weightKg <= 0 || heightCm <= 0 || age <= 0) return null;
    final base = 10 * weightKg + 6.25 * heightCm - 5 * age;
    if (gender == 'male') return base + 5;
    if (gender == 'female') return base - 161;
    return null;
  }

  /// 力量动作 MET：中等约 3.5、剧烈约 6.0；再用总负荷
  ///（组 × 次 × 重量）和实际分钟数做连续修正。
  static double strengthMet({
    required RecordedExercise exercise,
    required double weightKg,
    required double minutes,
  }) {
    final sets = exercise.setsData;
    double totalLoad = 0;
    double maxWeight = 0;
    if (sets != null && sets.isNotEmpty) {
      for (final s in sets) {
        final reps = (s.reps ?? 0).clamp(0, 1000);
        final weight = (s.weight ?? 0).clamp(0.0, 1000.0);
        totalLoad += reps * weight;
        if (weight > maxWeight) maxWeight = weight;
      }
    } else {
      final w = (exercise.maxWeight ?? 0).clamp(0.0, 1000.0);
      totalLoad = exercise.completedSets.clamp(0, 100) * 10.0 * w;
      maxWeight = w;
    }
    if (weightKg <= 0) return 3.5;
    final safeMinutes = math.max(minutes, 1.0);
    final relativeLoad = totalLoad / (weightKg * safeMinutes);
    final vigorous = relativeLoad >= 1.0 || maxWeight >= weightKg * 0.5;
    final base = vigorous ? 6.0 : 3.5;
    final correction = 1.0 + (relativeLoad / 3.0).clamp(0.0, 0.25);
    return base * correction;
  }

  /// 有氧 MET：优先按项目（跑步/快走/游泳）与实际速度，缺速度用项目常见值。
  static double cardioMet(RecordedExercise exercise) {
    final durationSeconds = exercise.durationSeconds ?? 0;
    final distanceM = exercise.distanceMeters ?? 0;
    final speedKmh = durationSeconds > 0 && distanceM > 0
        ? (distanceM / 1000) / (durationSeconds / 3600)
        : 0.0;
    final text = '${exercise.exerciseId} ${exercise.name} ${exercise.nameEn}'
        .toLowerCase();
    var mode = cardioModeForExercise(exercise.exercise);
    mode ??= text.contains('swim')
        ? CardioMode.swimming
        : (text.contains('walk')
              ? CardioMode.walking
              : ((text.contains('run') || text.contains('jog'))
                    ? CardioMode.running
                    : null));
    if (mode == CardioMode.running) {
      if (speedKmh <= 0) return 8.3;
      if (speedKmh < 8.0) return 8.0;
      if (speedKmh < 9.7) return 9.8;
      if (speedKmh < 11.3) return 11.0;
      return 11.8;
    }
    if (mode == CardioMode.walking) {
      if (speedKmh <= 0) return 3.5;
      if (speedKmh < 4.0) return 2.8;
      if (speedKmh < 5.0) return 3.5;
      if (speedKmh < 6.5) return 4.3;
      return 5.0;
    }
    if (mode == CardioMode.swimming) return 5.8;
    if (text.contains('jump rope') ||
        text.contains('rope jump') ||
        text.contains('跳绳')) {
      return 11.0;
    }
    if (text.contains('stair') ||
        text.contains('爬楼') ||
        text.contains('climb')) {
      return 8.0;
    }
    if (text.contains('rowing') || text.contains('划船')) return 7.0;
    if (text.contains('cycling') ||
        text.contains('bik') ||
        text.contains('单车') ||
        text.contains('骑行')) {
      if (speedKmh >= 25.6) return 10.0;
      if (speedKmh >= 19.3) return 8.0;
      if (speedKmh >= 16.1) return 6.8;
      return 4.0;
    }
    if (text.contains('elliptical') || text.contains('椭圆')) return 5.0;
    if (text.contains('burpee') || text.contains('波比')) return 8.0;
    if (text.contains('high knee') || text.contains('mountain climber')) {
      return 8.0;
    }
    if (text.contains('aerob') || text.contains('有氧')) return 5.3;
    return 5.0;
  }

  static double _activityKcal(double met, double weightKg, double minutes) {
    if (met <= 0 || weightKg <= 0 || minutes <= 0) return 0;
    return met * 3.5 * weightKg / 200 * minutes;
  }

  static double estimateCardioKcal(RecordedExercise exercise, double weightKg) {
    final seconds = exercise.durationSeconds ?? 0;
    if (seconds <= 0 || weightKg <= 0) return 0;
    return _activityKcal(cardioMet(exercise), weightKg, seconds / 60);
  }

  static double estimateStrengthKcal(
    RecordedExercise exercise,
    double weightKg, {
    required double minutes,
  }) {
    if (minutes <= 0 || weightKg <= 0) return 0;
    return _activityKcal(
      strengthMet(exercise: exercise, weightKg: weightKg, minutes: minutes),
      weightKg,
      minutes,
    );
  }

  /// 一条历史记录里每个动作的估算消耗（kcal，整数），顺序与记录动作一致。
  /// 体重未填时返回 null（界面提示完善体重）。
  static List<int>? estimateRecordExercises(
    WorkoutRecord record,
    double weightKg,
  ) {
    if (weightKg <= 0) return null;
    final raw = _rawRecordExercises(record, weightKg);
    return raw.map((v) => v.round()).toList();
  }

  static List<double> _rawRecordExercises(
    WorkoutRecord record,
    double weightKg,
  ) {
    final result = List<double>.filled(record.exercises.length, 0);
    var cardioSeconds = 0;
    for (final e in record.exercises) {
      if (e.isCardio) cardioSeconds += e.durationSeconds ?? 0;
    }
    final strengthIndices = <int>[];
    var strengthSets = 0;
    for (var i = 0; i < record.exercises.length; i++) {
      final e = record.exercises[i];
      if (e.isCardio) {
        result[i] = estimateCardioKcal(e, weightKg);
      } else {
        strengthIndices.add(i);
        strengthSets += math.max(0, e.completedSets);
      }
    }
    if (strengthIndices.isEmpty) return result;
    var strengthSeconds = math.max(0, record.durationSeconds - cardioSeconds);
    if (strengthSeconds <= 0) strengthSeconds = record.durationSeconds;
    if (strengthSeconds <= 0) return result;
    for (var j = 0; j < strengthIndices.length; j++) {
      final i = strengthIndices[j];
      final e = record.exercises[i];
      final share = strengthSets > 0
          ? math.max(0, e.completedSets) / strengthSets
          : 1.0 / strengthIndices.length;
      final minutes = strengthSeconds / 60 * share;
      result[i] = estimateStrengthKcal(e, weightKg, minutes: minutes);
    }
    return result;
  }

  static int estimateRecordTotalKcal(WorkoutRecord record, double weightKg) {
    if (weightKg <= 0) return 0;
    return _rawRecordExercises(
      record,
      weightKg,
    ).fold<double>(0, (sum, v) => sum + v).round();
  }

  static DailyEnergyBalance dailyBalance({
    required UserPreferences preferences,
    required List<WorkoutRecord> records,
    required DateTime date,
    required int intakeKcal,
  }) {
    final bmr = calculateBmr(
      gender: preferences.gender,
      age: preferences.age,
      heightCm: preferences.heightCm,
      weightKg: preferences.bodyWeight,
    );
    final activity = bmr == null ? null : bmr * (dailyActivityFactor - 1);
    final workout = records
        .where((r) => _sameDay(r.date, date))
        .fold<int>(
          0,
          (sum, r) => sum + estimateRecordTotalKcal(r, preferences.bodyWeight),
        );
    return DailyEnergyBalance(
      bmrKcal: bmr,
      dailyActivityKcal: activity,
      workoutKcal: workout,
      intakeKcal: intakeKcal,
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
