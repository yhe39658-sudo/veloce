import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/services/notification_service.dart';

void main() {
  test('本地固定时区名是 Java ZoneId 可解析的 GMT±HH:MM', () {
    final plus = NotificationService.javaGmtZoneName(const Duration(hours: 8));
    expect(plus, 'GMT+08:00');
    expect(RegExp(r'^GMT[+-]\d{2}:\d{2}$').hasMatch(plus), isTrue);
    expect(
      NotificationService.javaGmtZoneName(
        const Duration(hours: -3, minutes: -30),
      ),
      'GMT-03:30',
    );
    expect(NotificationService.javaGmtZoneName(Duration.zero), 'GMT+00:00');
    // 旧实现的自定义名不是合法 ZoneId，Android 原生会抛异常。
    expect(plus, isNot('veloce_device_local'));
  });
}
