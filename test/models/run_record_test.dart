import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/models/run_record.dart';

void main() {
  test('Haversine 距离：纬度差 0.001° 约 111 米', () {
    final meters = haversineMeters(39.9000, 116.4000, 39.9010, 116.4000);
    expect(meters, closeTo(111.2, 0.5));
    expect(haversineMeters(39.9, 116.4, 39.9, 116.4), closeTo(0, 0.001));
  });

  test('平均配速 = 秒 / 公里；距离为 0 返回 null', () {
    final record = RunRecord(
      id: 'r1',
      startedAt: DateTime(2026, 12, 19, 8),
      endedAt: DateTime(2026, 12, 19, 8, 30),
      durationSeconds: 1800,
      distanceMeters: 5000,
    );
    expect(record.averagePaceSecondsPerKm, 360); // 6:00 /km
    final zero = RunRecord(
      id: 'r2',
      startedAt: DateTime(2026),
      endedAt: DateTime(2026),
      durationSeconds: 10,
      distanceMeters: 0,
    );
    expect(zero.averagePaceSecondsPerKm, isNull);
  });

  test('RunRecord toMap/fromMap 往返保留计时/距离/GPS 轨迹', () {
    final record = RunRecord(
      id: 'run-1',
      startedAt: DateTime(2026, 12, 19, 8, 1),
      endedAt: DateTime(2026, 12, 19, 8, 31),
      durationSeconds: 1800,
      distanceMeters: 5123.45,
      route: [
        RunPoint(
          latitude: 39.9,
          longitude: 116.4,
          timestamp: DateTime(2026, 12, 19, 8, 1),
          accuracy: 6.5,
        ),
        RunPoint(
          latitude: 39.91,
          longitude: 116.41,
          timestamp: DateTime(2026, 12, 19, 8, 31),
        ),
      ],
    );
    final restored = RunRecord.fromMap(record.toMap());
    expect(restored.id, 'run-1');
    expect(restored.startedAt, record.startedAt);
    expect(restored.durationSeconds, 1800);
    expect(restored.distanceMeters, 5123.45);
    expect(restored.route, hasLength(2));
    expect(restored.route.first.latitude, 39.9);
    expect(restored.route.first.longitude, 116.4);
    expect(restored.route.first.accuracy, 6.5);
    expect(restored.route.last.latitude, 39.91);
  });
}
