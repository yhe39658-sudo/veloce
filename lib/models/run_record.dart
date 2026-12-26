import 'dart:convert';
import 'dart:math' as math;

import 'cardio_mode.dart';

/// GPS 轨迹上的一个点。
class RunPoint {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double? accuracy;
  final double? speedMps;
  final double? headingDegrees;

  const RunPoint({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.accuracy,
    this.speedMps,
    this.headingDegrees,
  });

  Map<String, dynamic> toJson() => {
    'lat': latitude,
    'lng': longitude,
    't': timestamp.toIso8601String(),
    if (accuracy != null) 'acc': accuracy,
    if (speedMps != null) 'speed': speedMps,
    if (headingDegrees != null) 'heading': headingDegrees,
  };

  factory RunPoint.fromJson(Map<String, dynamic> json) => RunPoint(
    latitude: (json['lat'] as num).toDouble(),
    longitude: (json['lng'] as num).toDouble(),
    timestamp:
        DateTime.tryParse(json['t'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
    accuracy: (json['acc'] as num?)?.toDouble(),
    speedMps: (json['speed'] as num?)?.toDouble(),
    headingDegrees: (json['heading'] as num?)?.toDouble(),
  );
}

/// 一次已保存的跑步记录（计时/距离/配速 + GPS 轨迹）。
class RunRecord {
  final String id;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSeconds;
  final double distanceMeters;
  final List<RunPoint> route;

  /// 本次记录属于哪个专属有氧模式；旧数据默认跑步。
  final CardioMode mode;

  const RunRecord({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.durationSeconds,
    required this.distanceMeters,
    this.route = const [],
    this.mode = CardioMode.running,
  });

  /// 平均配速（秒/公里）；距离不足 1 米返回 null。
  int? get averagePaceSecondsPerKm {
    if (distanceMeters < 1) return null;
    return (durationSeconds / (distanceMeters / 1000)).round();
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'started_at': startedAt.toIso8601String(),
    'ended_at': endedAt.toIso8601String(),
    'duration_seconds': durationSeconds,
    'distance_meters': distanceMeters,
    'route_json': jsonEncode(route.map((p) => p.toJson()).toList()),
    'mode': mode.name,
  };

  factory RunRecord.fromMap(Map<String, dynamic> map) {
    final points = <RunPoint>[];
    try {
      final decoded = jsonDecode(map['route_json'] as String? ?? '[]');
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map) {
            points.add(RunPoint.fromJson(Map<String, dynamic>.from(item)));
          }
        }
      }
    } catch (_) {
      // 损坏的轨迹不拖垮历史记录列表，其他统计仍可用。
    }
    return RunRecord(
      id: map['id'] as String,
      startedAt:
          DateTime.tryParse(map['started_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      endedAt:
          DateTime.tryParse(map['ended_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      durationSeconds: (map['duration_seconds'] as num?)?.toInt() ?? 0,
      distanceMeters: (map['distance_meters'] as num?)?.toDouble() ?? 0,
      route: points,
      mode: CardioMode.values.firstWhere(
        (value) => value.name == (map['mode'] as String? ?? 'running'),
        orElse: () => CardioMode.running,
      ),
    );
  }
}

/// 球面距离（Haversine），单位米。单独拆出来方便纯单元测试。
double haversineMeters(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusMeters = 6371000.0;
  final dLat = _radians(lat2 - lat1);
  final dLng = _radians(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_radians(lat1)) *
          math.cos(_radians(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return earthRadiusMeters * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double _radians(double degrees) => degrees * math.pi / 180.0;
