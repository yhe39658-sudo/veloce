import 'package:flutter/material.dart';

import '../l10n/context_l10n.dart';
import '../services/stats_calculator_service.dart';
import '../theme/app_theme.dart';
import '../theme/build_context_text_styles.dart';
import '../utils/cardio_format.dart';
import '../utils/dimensions.dart';

/// 统计页「有氧统计」：总时长 / 总距离 / 平均配速。
/// 有氧不算组数、不算 1RM，所以单独成卡，不混入力量剂量和进步曲线。
class StatsCardioSection extends StatelessWidget {
  final CardioSummary summary;
  final AppThemeData theme;

  const StatsCardioSection({
    super.key,
    required this.summary,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!summary.hasData) return const SizedBox.shrink();
    return Column(
      key: const Key('stats-cardio-section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.directions_run_rounded,
              size: 20,
              color: theme.accentColor,
            ),
            const SizedBox(width: 8),
            Text(
              l10n.statsCardioSection,
              style: context.headlineMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.textColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
          decoration: BoxDecoration(
            color: theme.surfaceColorRaised,
            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
            boxShadow: AppElevation.resting(theme.shadowColor),
          ),
          child: Row(
            children: [
              Expanded(
                child: _metric(
                  context,
                  value: formatCardioClock(summary.totalDurationSeconds),
                  label: l10n.statsCardioTotalDuration,
                  valueKey: const Key('stats-cardio-duration'),
                ),
              ),
              _divider(),
              Expanded(
                child: _metric(
                  context,
                  value: formatCardioDistance(
                    l10n,
                    summary.totalDistanceMeters,
                  ),
                  label: l10n.statsCardioTotalDistance,
                  valueKey: const Key('stats-cardio-distance'),
                ),
              ),
              _divider(),
              Expanded(
                child: _metric(
                  context,
                  value: formatCardioPace(
                    l10n,
                    summary.averagePaceSecondsPerKm,
                  ),
                  label: l10n.statsCardioAvgPace,
                  valueKey: const Key('stats-cardio-pace'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _divider() =>
      Container(width: 1, height: 44, color: theme.dividerColor);

  Widget _metric(
    BuildContext context, {
    required String value,
    required String label,
    required Key valueKey,
  }) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            key: valueKey,
            style: context.headlineLarge.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: theme.accentColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
        ),
      ],
    );
  }
}
