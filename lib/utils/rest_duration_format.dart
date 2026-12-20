import '../l10n/app_localizations.dart';

/// 按当前语言格式化休息秒数：如 90 →「1分30秒」/「1m 30s」。
String formatRestDuration(AppLocalizations l10n, int seconds) {
  final minutes = seconds ~/ 60;
  final remainingSeconds = seconds % 60;
  if (minutes > 0 && remainingSeconds > 0) {
    return l10n.unitMinutesSeconds(minutes, remainingSeconds);
  }
  if (minutes > 0) {
    return l10n.unitMinutes(minutes);
  }
  return l10n.unitSeconds(remainingSeconds);
}
