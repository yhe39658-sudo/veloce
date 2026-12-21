import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// 身体数据：体重、体脂率、腰围（可只填其中任意几项）。
class BodyMetricEntry {
  final String id;
  final DateTime date;
  final double? weightKg;
  final double? bodyFatPct;
  final double? waistCm;

  const BodyMetricEntry({
    required this.id,
    required this.date,
    this.weightKg,
    this.bodyFatPct,
    this.waistCm,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'weightKg': weightKg,
    'bodyFatPct': bodyFatPct,
    'waistCm': waistCm,
  };

  factory BodyMetricEntry.fromJson(Map<String, dynamic> json) =>
      BodyMetricEntry(
        id: json['id'] as String? ?? '',
        date:
            DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        weightKg: (json['weightKg'] as num?)?.toDouble(),
        bodyFatPct: (json['bodyFatPct'] as num?)?.toDouble(),
        waistCm: (json['waistCm'] as num?)?.toDouble(),
      );
}

class BodyMetricsService {
  static const String _key = 'body_metrics_v1';

  Future<List<BodyMetricEntry>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final entries =
          decoded
              .whereType<Map>()
              .map(
                (e) => BodyMetricEntry.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
            ..sort((a, b) => a.date.compareTo(b.date));
      return entries;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAll(List<BodyMetricEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }
}
