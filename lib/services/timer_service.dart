import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class TimerService {
  static const _channel = MethodChannel('com.yhe39658.veloce/timer_service');

  /// Callback for native timer tick events (called from Kotlin side)
  static void Function(Map<String, dynamic>)? onNativeTick;
  static final StreamController<Map<String, dynamic>> hybridLocationController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// Initialize the MethodChannel to receive native → Flutter events.
  /// Call once at app startup (e.g., in main.dart).
  static void initialize() {
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onTimerTick':
          if (call.arguments is Map) {
            final data = Map<String, dynamic>.from(call.arguments as Map);
            onNativeTick?.call(data);
          }
        case 'onHybridLocation':
          if (call.arguments is Map) {
            hybridLocationController.add(
              Map<String, dynamic>.from(call.arguments as Map),
            );
          }
      }
    });
  }

  /// Start the foreground service notification only (no countdown).
  static Future<void> startService() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('startService');
    } on PlatformException catch (e) {
      debugPrint('Failed to start service: $e');
    }
  }

  /// Stop the foreground service.
  static Future<void> stopService() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('stopService');
    } on PlatformException catch (e) {
      debugPrint('Failed to stop service: $e');
    }
  }

  /// Update the foreground service notification with the raw exercise
  /// time (mm:ss). Kotlin composes the localized prefix from resources.
  static Future<void> updateNotification(String time) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('updateNotification', {'time': time});
    } on PlatformException catch (e) {
      debugPrint('Failed to update notification: $e');
    }
  }

  /// Start native countdown timer with given duration and mode.
  /// [duration] in seconds. [mode] is "simple" or "rest".
  static Future<void> startCountdown({
    required int duration,
    String mode = 'simple',
  }) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('startCountdown', {
        'duration': duration,
        'mode': mode,
      });
    } on PlatformException catch (e) {
      debugPrint('Failed to start countdown: $e');
    }
  }

  /// Stop the native countdown timer (service continues for notification).
  static Future<void> stopCountdown() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('stopCountdown');
    } on PlatformException catch (e) {
      debugPrint('Failed to stop countdown: $e');
    }
  }

  /// 休息倒计时结束后的持续闹铃（原生走闹钟音量、循环到停止为止）。
  static Future<void> startRestEndAlarm() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('startRestEndAlarm');
    } catch (e) {
      debugPrint('Failed to start rest-end alarm: $e');
    }
  }

  static Future<void> stopRestEndAlarm() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('stopRestEndAlarm');
    } catch (e) {
      debugPrint('Failed to stop rest-end alarm: $e');
    }
  }

  /// 休息开始/恢复时由系统 AlarmManager 注册精确闹钟：
  /// 到点在锁屏/后台/息屏也能发高优先级通知 + 响铃/振动。
  static Future<void> scheduleRestEndAlarm({required int seconds}) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('scheduleRestEndAlarm', {'seconds': seconds});
    } catch (e) {
      debugPrint('Failed to schedule rest-end alarm: $e');
    }
  }

  /// 只取消尚未触发的系统闹钟（暂停/恢复时用，不清掉已显示的结束通知）。
  static Future<void> cancelRestEndAlarmSchedule() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('cancelRestEndAlarmSchedule');
    } catch (e) {
      debugPrint('Failed to cancel rest-end alarm: $e');
    }
  }

  /// Poll native timer state. Returns {remaining: int, completed: bool, mode: String}.
  static Future<Map<String, dynamic>> getRemainingTime() async {
    if (kIsWeb) return {'remaining': 0, 'completed': false, 'mode': 'none'};
    try {
      final result = await _channel.invokeMethod('getRemainingTime');
      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }
      return {'remaining': 0, 'completed': false, 'mode': 'none'};
    } on PlatformException catch (e) {
      debugPrint('Failed to get remaining time: $e');
      return {'remaining': 0, 'completed': false, 'mode': 'none'};
    }
  }

  static Future<Map<String, dynamic>?> getLastKnownLocation() async {
    if (kIsWeb) return null;
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'getLastKnownLocation',
      );
      return result == null ? null : Map<String, dynamic>.from(result);
    } catch (_) {
      return null;
    }
  }

  static Future<void> startHybridLocationUpdates() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('startHybridLocationUpdates');
    } catch (e) {
      debugPrint('Failed to start hybrid location: $e');
    }
  }

  static Future<void> stopHybridLocationUpdates() async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod('stopHybridLocationUpdates');
    } catch (e) {
      debugPrint('Failed to stop hybrid location: $e');
    }
  }
}
