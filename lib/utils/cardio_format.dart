import '../l10n/app_localizations.dart';
import '../models/workout_plan.dart';
import '../models/workout_record.dart';

/// 有氧动作统一格式化工具（计划/训练/历史/统计共用，单位随 locale）。

/// 把秒数格式化为 mm:ss（超过一小时为 h:mm:ss）。
String formatCardioClock(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  final h = safe ~/ 3600;
  final m = (safe % 3600) ~/ 60;
  final s = safe % 60;
  final mm = m.toString().padLeft(2, '0');
  final ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
}

String _kmNumber(double meters) {
  final km = meters / 1000.0;
  final oneDecimal = double.parse(km.toStringAsFixed(1));
  if ((km - oneDecimal).abs() < 0.001) return km.toStringAsFixed(1);
  return km.toStringAsFixed(2);
}

/// 距离带单位：>=1km 用公里，否则用米。
String formatCardioDistance(AppLocalizations l10n, double? meters) {
  final value = meters ?? 0;
  if (value >= 1000) {
    return l10n.cardioDistanceKmValue(_kmNumber(value));
  }
  return l10n.cardioDistanceMetersValue(value.round());
}

/// 平均配速（秒/公里）→ `m:ss /公里`；无数据 `--`。
String formatCardioPace(AppLocalizations l10n, num? secondsPerKm) {
  if (secondsPerKm == null || secondsPerKm <= 0 || !secondsPerKm.isFinite) {
    return '--';
  }
  final total = secondsPerKm.round();
  final minutes = total ~/ 60;
  final seconds = (total % 60).toString().padLeft(2, '0');
  return l10n.runningPaceUnit('$minutes:$seconds');
}

/// 计划里有氧动作的目标文本（目标 20 分钟 / 目标 3.0 公里）。
String formatCardioTarget(PlanExercise exercise, AppLocalizations l10n) {
  if (exercise.isDistanceCardio) {
    return l10n.cardioTargetDistanceKm(
      _kmNumber(exercise.effectiveTargetDistanceMeters),
    );
  }
  return l10n.cardioTargetDuration(exercise.effectiveTargetDurationMinutes);
}

/// 有氧动作的目标距离（带单位），用于计划详情。
String formatCardioTargetDistance(
  PlanExercise exercise,
  AppLocalizations l10n,
) => formatCardioDistance(l10n, exercise.effectiveTargetDistanceMeters);

/// 已保存的有氧记录摘要（时长 + 可选距离 + 配速）。
String formatCardioRecordSummary(
  RecordedExercise exercise,
  AppLocalizations l10n,
) {
  final time = formatCardioClock(exercise.durationSeconds ?? 0);
  final distance = exercise.distanceMeters ?? 0;
  if (distance <= 0) return time;
  final pace = (exercise.durationSeconds ?? 0) > 0
      ? (exercise.durationSeconds! / (distance / 1000.0))
      : null;
  return '$time · ${formatCardioDistance(l10n, distance)} · ${formatCardioPace(l10n, pace)}';
}
