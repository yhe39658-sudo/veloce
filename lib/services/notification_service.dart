import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
// timezone 是 flutter_local_notifications 的传递依赖，这里直接用它的类型。
// ignore: depend_on_referenced_packages
import 'package:timezone/data/latest.dart' as tzdata;
// ignore: depend_on_referenced_packages
import 'package:timezone/timezone.dart' as tz;

import '../core/service_locator.dart';
import '../l10n/app_localizations.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static bool _localTimezoneReady = false;

  /// Resolve the current [AppLocalizations] for service-layer use (services
  /// have no BuildContext). Reads the root locale registered in
  /// [ServiceLocator]; falls back to Chinese if not yet registered.
  AppLocalizations _currentLocalizations() {
    try {
      final locale = ServiceLocator.get<ValueNotifier<Locale>>().value;
      return lookupAppLocalizations(locale);
    } catch (_) {
      return lookupAppLocalizations(const Locale('zh'));
    }
  }

  Future<void> initialize() async {
    try {
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          );
      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      await _notifications.initialize(settings: settings);

      await _createNotificationChannel();
    } catch (e) {
      debugPrint('Failed to initialize notifications: $e');
      rethrow;
    }
  }

  Future<void> _createNotificationChannel() async {
    if (!kIsWeb && Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'timer_channel',
        'Timer Notifications',
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
      );

      await _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
      const reminderChannel = AndroidNotificationChannel(
        'workout_reminder_channel',
        'Workout Reminders',
        description: 'Scheduled workout reminders',
        importance: Importance.high,
      );
      await _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(reminderChannel);
    }
  }

  /// timezone 包默认本地时区是 UTC；这里按设备当前 UTC 偏移构造固定时区
  /// （中国无夏令时，足够；也避免再用额外插件）。
  ///
  /// 注意：Android 原生插件用 `ZoneId.of(timeZoneName)` 解析时区名。
  /// 旧实现用的自定义名 `veloce_device_local` 不是合法 IANA/Java ZoneId，
  /// 保存提醒时原生侧直接抛异常（界面显示「保存提醒失败，请重试」）。
  /// 这里改用 Java 标准可解析的固定偏移 ID，如 `GMT+08:00`。
  void _ensureLocalTimezone() {
    if (_localTimezoneReady) return;
    tzdata.initializeTimeZones();
    final now = DateTime.now();
    final name = javaGmtZoneName(now.timeZoneOffset);
    tz.setLocalLocation(
      tz.Location(name, [0], [0], [
        tz.TimeZone(now.timeZoneOffset, isDst: false, abbreviation: name),
      ]),
    );
    _localTimezoneReady = true;
  }

  /// 设备 UTC 偏移 → Java `ZoneId.of` 可解析的固定偏移时区名（如 GMT+08:00）。
  @visibleForTesting
  static String javaGmtZoneName(Duration offset) {
    final totalMinutes = offset.inMinutes;
    final absMinutes = totalMinutes.abs();
    final hours = (absMinutes ~/ 60).toString().padLeft(2, '0');
    final minutes = (absMinutes % 60).toString().padLeft(2, '0');
    return 'GMT${totalMinutes < 0 ? '-' : '+'}$hours:$minutes';
  }

  Future<bool> _canScheduleExactAlarms() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      final android = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.canScheduleExactNotifications() ?? false;
    } catch (e) {
      debugPrint('Failed to check exact alarm capability: $e');
      return false;
    }
  }

  /// Android 12+ 精确闹钟权限：允许时提醒准点触发；拒绝则安全回退到
  /// inexactAllowWhileIdle（提醒仍会保存，只是系统可能批量延后几分钟）。
  Future<void> requestExactAlarmPermission() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final android = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (await android?.canScheduleExactNotifications() == true) return;
      await android?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('Failed to request exact alarm permission: $e');
    }
  }

  /// 安排一条健身提醒（每天循环，或一次性）。
  Future<void> scheduleWorkoutReminder({
    required int notificationId,
    required DateTime scheduledDate,
    required bool repeatDaily,
  }) async {
    try {
      if (kIsWeb) return;
      _ensureLocalTimezone();
      final l10n = _currentLocalizations();
      final tzDate = tz.TZDateTime(
        tz.local,
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
        scheduledDate.hour,
        scheduledDate.minute,
      );
      final androidDetails = AndroidNotificationDetails(
        'workout_reminder_channel',
        'Workout Reminders',
        channelDescription: 'Scheduled workout reminders',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@drawable/ic_launcher',
      );
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: true,
      );
      final canExact = await _canScheduleExactAlarms();
      await _notifications.zonedSchedule(
        id: notificationId,
        title: l10n.notifWorkoutReminderTitle,
        body: l10n.notifWorkoutReminderBody,
        scheduledDate: tzDate,
        notificationDetails: NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        ),
        // 有精确闹钟权限就用准时模式；没授权也绝不保存失败，回退不精确模式。
        androidScheduleMode: canExact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: repeatDaily ? DateTimeComponents.time : null,
      );
    } catch (e) {
      debugPrint('Failed to schedule workout reminder: $e');
      rethrow;
    }
  }

  Future<void> cancelWorkoutReminder({required int notificationId}) async {
    try {
      if (kIsWeb) return;
      await _notifications.cancel(id: notificationId);
    } catch (e) {
      debugPrint('Failed to cancel workout reminder: $e');
    }
  }

  Future<void> showNotification() async {
    try {
      if (kIsWeb) return;

      final prefs = await SharedPreferences.getInstance();
      final soundEnabled = prefs.getBool('sound_enabled') ?? true;
      final vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
      final l10n = _currentLocalizations();
      final customMessage =
          prefs.getString('custom_message') ?? l10n.notifNextSet;

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'timer_channel',
            'Timer Notifications',
            importance: Importance.high,
            priority: Priority.high,
            playSound: soundEnabled,
            enableVibration: vibrationEnabled,
            vibrationPattern: vibrationEnabled
                ? Int64List.fromList([0, 500, 200, 500])
                : null,
            icon: '@drawable/ic_launcher',
            largeIcon: const DrawableResourceAndroidBitmap(
              '@drawable/ic_launcher',
            ),
          );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: true,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        id: 0,
        title: l10n.notifRestDone,
        body: customMessage,
        notificationDetails: details,
      );
    } catch (e) {
      debugPrint('Failed to show notification: $e');
    }
  }

  Future<void> requestPermissions() async {
    try {
      if (!kIsWeb && Platform.isIOS) {
        await _notifications
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: false, sound: true);
      } else if (!kIsWeb && Platform.isAndroid) {
        await _notifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      }
    } catch (e) {
      debugPrint('Failed to request notification permissions: $e');
    }
  }

  /// 空闲提醒（方案 A）：exercising 持续超过阈值时提醒用户。
  /// 独立通知 id（100），不覆盖休息完成通知（id 0）。
  /// 点击通知默认打开 app（launch intent）。
  Future<void> showIdleReminder({required int minutes}) async {
    try {
      if (kIsWeb) return;

      final l10n = _currentLocalizations();
      final prefs = await SharedPreferences.getInstance();
      final soundEnabled = prefs.getBool('sound_enabled') ?? true;
      final vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;

      final androidDetails = AndroidNotificationDetails(
        'timer_channel',
        'Timer Notifications',
        importance: Importance.high,
        priority: Priority.high,
        playSound: soundEnabled,
        enableVibration: vibrationEnabled,
        icon: '@drawable/ic_launcher',
      );
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: true,
      );
      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        id: 100,
        title: l10n.notifIdleReminderTitle,
        body: l10n.notifIdleReminderBody(minutes),
        notificationDetails: details,
      );
    } catch (e) {
      debugPrint('Failed to show idle reminder: $e');
    }
  }
}
