import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/context_l10n.dart';
import '../models/workout_record.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';
import '../widgets/liquid_glass.dart';

/// 训练统计二级页：连续打卡 + 周报 / 月报 / 年报（纯数据汇总，无成就徽章）。
class TrainingReportsScreen extends StatefulWidget {
  final List<WorkoutRecord> records;
  final int streakDays;

  const TrainingReportsScreen({
    super.key,
    required this.records,
    required this.streakDays,
  });

  @override
  State<TrainingReportsScreen> createState() => _TrainingReportsScreenState();
}

class _TrainingReportsScreenState extends State<TrainingReportsScreen> {
  int _period = 0; // 0 周报(近7天) 1 月报(本月) 2 年报(今年)

  DateTime _start(DateTime now) => switch (_period) {
    0 => DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 6)),
    1 => DateTime(now.year, now.month, 1),
    _ => DateTime(now.year, 1, 1),
  };

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    final now = DateTime.now();
    final start = _start(now);
    final filtered = widget.records.where((r) {
      final d = DateTime(r.date.year, r.date.month, r.date.day);
      return !d.isBefore(start) && !d.isAfter(now);
    }).toList();
    final duration = filtered.fold<int>(0, (s, r) => s + r.durationSeconds);
    final sets = filtered.fold<int>(0, (s, r) => s + r.totalSets);
    final volume = filtered.fold<double>(
      0,
      (sum, r) =>
          sum +
          r.exercises.fold<double>(
            0,
            (s, e) =>
                s +
                (e.setsData ?? const []).fold<double>(
                  0,
                  (a, set) => a + set.volume,
                ),
          ),
    );
    final periodLabel = switch (_period) {
      0 => l10n.reportsWeekly,
      1 => l10n.reportsMonthly,
      _ => l10n.reportsYearly,
    };
    Widget metric(String label, String value) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: context.titleLarge.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: context.bodySmall.copyWith(color: theme.secondaryTextColor),
          ),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: theme.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textColor),
        title: Text(
          l10n.reportsTitle,
          style: context.headlineMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.textColor,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          LiquidGlassCard(
            borderRadius: AppDimensions.radiusSheet,
            tint: const Color(0xA6161514),
            child: Row(
              children: [
                Icon(Icons.local_fire_department, color: theme.accentColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.reportsStreakDays(widget.streakDays),
                    key: const Key('reports-streak-days'),
                    style: context.titleLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < 3; i++)
                ChoiceChip(
                  key: Key('report-period-$i'),
                  label: Text(switch (i) {
                    0 => l10n.reportsWeekly,
                    1 => l10n.reportsMonthly,
                    _ => l10n.reportsYearly,
                  }),
                  selected: _period == i,
                  showCheckmark: false,
                  selectedColor: theme.accentColor.withValues(alpha: 0.2),
                  onSelected: (_) => setState(() => _period = i),
                ),
            ],
          ),
          const SizedBox(height: 16),
          LiquidGlassCard(
            borderRadius: AppDimensions.radiusSheet,
            tint: const Color(0xA6161514),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  periodLabel,
                  style: context.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    metric(l10n.reportsSessions, '${filtered.length}'),
                    metric(
                      l10n.reportsDuration,
                      '${duration ~/ 60} ${l10n.cardioMinutesShort}',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    metric(l10n.reportsTotalSets, '$sets'),
                    metric(
                      l10n.reportsVolume,
                      '${(volume / 1000).toStringAsFixed(1)}t',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
