import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../l10n/app_localizations.dart';
import '../l10n/context_l10n.dart';
import '../services/body_metrics_service.dart';
import '../theme/build_context_text_styles.dart';
import '../theme/theme_provider.dart';
import '../utils/dimensions.dart';
import '../widgets/liquid_glass.dart';

/// 身体数据：体重 / 体脂 / 腰围，趋势图和可删除的历史记录。
class BodyDataScreen extends StatefulWidget {
  const BodyDataScreen({super.key});

  @override
  State<BodyDataScreen> createState() => _BodyDataScreenState();
}

class _BodyDataScreenState extends State<BodyDataScreen> {
  final BodyMetricsService _service = BodyMetricsService();
  List<BodyMetricEntry> _entries = [];
  int _metric = 0; // 0 体重 1 体脂 2 腰围
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entries = await _service.load();
    if (mounted) {
      setState(() {
        _entries = entries;
        _loading = false;
      });
    }
  }

  double? _value(BodyMetricEntry e) => switch (_metric) {
    0 => e.weightKg,
    1 => e.bodyFatPct,
    _ => e.waistCm,
  };

  String _metricLabel(int metric, AppLocalizations l10n) => switch (metric) {
    0 => l10n.bodyDataWeight,
    1 => l10n.bodyDataBodyFat,
    _ => l10n.bodyDataWaist,
  };

  Future<void> _add() async {
    final l10n = context.l10n;
    final theme = context.read<ThemeProvider>().currentTheme;
    final weight = TextEditingController();
    final fat = TextEditingController();
    final waist = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: theme.surfaceColor,
        title: Text(l10n.bodyDataAdd),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('body-data-weight'),
                controller: weight,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.bodyDataWeight),
              ),
              TextField(
                key: const Key('body-data-fat'),
                controller: fat,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.bodyDataBodyFat),
              ),
              TextField(
                key: const Key('body-data-waist'),
                controller: waist,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.bodyDataWaist),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.widgetCancel),
          ),
          TextButton(
            key: const Key('body-data-save'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.widgetConfirmButton),
          ),
        ],
      ),
    );
    if (saved != true) {
      weight.dispose();
      fat.dispose();
      waist.dispose();
      return;
    }
    double? parse(TextEditingController c) {
      final text = c.text.trim().replaceAll(',', '.');
      if (text.isEmpty) return null;
      final v = double.tryParse(text);
      return (v != null && v > 0) ? v : null;
    }

    final w = parse(weight);
    final f = parse(fat);
    final c = parse(waist);
    final anyInput =
        weight.text.trim().isNotEmpty ||
        fat.text.trim().isNotEmpty ||
        waist.text.trim().isNotEmpty;
    weight.dispose();
    fat.dispose();
    waist.dispose();
    if (w == null && f == null && c == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            anyInput ? l10n.bodyDataInvalid : l10n.bodyDataAtLeastOne,
          ),
        ),
      );
      return;
    }
    final entry = BodyMetricEntry(
      id: const Uuid().v4(),
      date: DateTime.now(),
      weightKg: w,
      bodyFatPct: f,
      waistCm: c,
    );
    final next = [..._entries, entry]..sort((a, b) => a.date.compareTo(b.date));
    await _service.saveAll(next);
    if (!mounted) return;
    setState(() => _entries = next);
    // 体重同步到个人资料，热量估算/统计体重保持一致。
    if (w != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble('pref_body_weight', w);
      } catch (_) {}
    }
  }

  Future<void> _delete(BodyMetricEntry entry) async {
    final next = _entries.where((e) => e.id != entry.id).toList();
    await _service.saveAll(next);
    if (mounted) setState(() => _entries = next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>().currentTheme;
    final l10n = context.l10n;
    final points = [
      for (final entry in _entries)
        if (_value(entry) != null) _value(entry)!,
    ];
    return Scaffold(
      backgroundColor: theme.primaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textColor),
        title: Text(
          l10n.statsBodyData,
          style: context.headlineMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.textColor,
          ),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: theme.accentColor))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (var i = 0; i < 3; i++)
                      ChoiceChip(
                        key: Key('body-metric-$i'),
                        label: Text(_metricLabel(i, l10n)),
                        selected: _metric == i,
                        showCheckmark: false,
                        selectedColor: theme.accentColor.withValues(alpha: 0.2),
                        onSelected: (_) => setState(() => _metric = i),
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
                        _metricLabel(_metric, l10n),
                        style: context.titleLarge.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 150,
                        width: double.infinity,
                        child: points.length >= 2
                            ? CustomPaint(
                                key: const Key('body-data-trend'),
                                painter: _TrendPainter(
                                  points: points,
                                  color: theme.accentColor,
                                  gridColor: theme.dividerColor,
                                ),
                              )
                            : Center(
                                child: Text(
                                  l10n.bodyDataNoTrend,
                                  style: context.bodySmall.copyWith(
                                    color: theme.secondaryTextColor,
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        l10n.bodyDataEmpty,
                        style: context.bodyMedium.copyWith(
                          color: theme.secondaryTextColor,
                        ),
                      ),
                    ),
                  ),
                for (final entry in _entries.reversed)
                  ListTile(
                    title: Text(
                      '${entry.weightKg != null ? '${entry.weightKg!.toStringAsFixed(1)} kg' : '—'} · '
                      '${entry.bodyFatPct != null ? '${entry.bodyFatPct!.toStringAsFixed(1)}%' : '—'} · '
                      '${entry.waistCm != null ? '${entry.waistCm!.toStringAsFixed(1)} cm' : '—'}',
                      style: TextStyle(color: theme.textColor),
                    ),
                    subtitle: Text(
                      '${entry.date.year}-${entry.date.month.toString().padLeft(2, '0')}-${entry.date.day.toString().padLeft(2, '0')}',
                      style: context.bodySmall,
                    ),
                    trailing: IconButton(
                      tooltip: l10n.bodyDataDelete,
                      onPressed: () => _delete(entry),
                      icon: Icon(Icons.delete_outline, color: theme.errorColor),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('body-data-add'),
        onPressed: _add,
        backgroundColor: theme.accentColor,
        foregroundColor: theme.onAccentColor,
        icon: const Icon(Icons.add),
        label: Text(l10n.bodyDataAdd),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<double> points;
  final Color color;
  final Color gridColor;

  const _TrendPainter({
    required this.points,
    required this.color,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final minV = points.reduce(math.min);
    final maxV = points.reduce(math.max);
    final span = (maxV - minV).abs() < 0.001 ? 1.0 : maxV - minV;
    final paintLine = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final grid = Paint()
      ..color = gridColor.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = size.width * i / (points.length - 1);
      final y =
          size.height -
          ((points[i] - minV) / span) * (size.height * 0.8) -
          size.height * 0.1;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 3.5, Paint()..color = color);
    }
    canvas.drawPath(path, paintLine);
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.color != color;
}
