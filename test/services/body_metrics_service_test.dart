import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/services/body_metrics_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('身体数据可保存/读回，按日期升序', () async {
    final service = BodyMetricsService();
    expect(await service.load(), isEmpty);
    await service.saveAll([
      BodyMetricEntry(
        id: 'b',
        date: DateTime(2026, 12, 21),
        weightKg: 70,
        bodyFatPct: 18.5,
        waistCm: 80,
      ),
      BodyMetricEntry(id: 'a', date: DateTime(2026, 12, 20), weightKg: 70.5),
    ]);
    final loaded = await service.load();
    expect(loaded.map((e) => e.id), ['a', 'b']);
    expect(loaded.last.bodyFatPct, 18.5);
    expect(loaded.last.waistCm, 80);
  });
}
