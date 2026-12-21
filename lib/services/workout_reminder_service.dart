import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/service_locator.dart';
import '../models/workout_reminder.dart';
import 'notification_service.dart';

/// 健身提醒的本地持久化 + 通知排程。
///
/// 用 SharedPreferences 保存提醒列表；通知本身交给 flutter_local_notifications
/// 的 zonedSchedule，插件重启后由 boot receiver 恢复。
class WorkoutReminderService {
  static const String storageKey = 'workout_reminders_v1';
  static const int notificationIdBase = 2000;

  final NotificationService _notifications;

  WorkoutReminderService({NotificationService? notifications})
    : _notifications =
          notifications ??
          (ServiceLocator.isRegistered<NotificationService>()
              ? ServiceLocator.get<NotificationService>()
              : NotificationService());

  static int notificationIdFor(int reminderId) =>
      notificationIdBase + reminderId;

  Future<List<WorkoutReminder>> loadReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final reminders = <WorkoutReminder>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          reminders.add(WorkoutReminder.fromJson(item));
        } else if (item is Map) {
          reminders.add(
            WorkoutReminder.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
      reminders.sort((a, b) {
        final byTime = (a.hour * 60 + a.minute).compareTo(
          b.hour * 60 + b.minute,
        );
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
      return reminders;
    } catch (e) {
      debugPrint('Failed to load workout reminders: $e');
      return [];
    }
  }

  Future<void> saveReminders(List<WorkoutReminder> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(reminders.map((r) => r.toJson()).toList()),
    );
  }

  Future<void> requestNotificationPermission() async {
    await _notifications.requestPermissions();
  }

  Future<void> requestExactAlarmPermission() async {
    await _notifications.requestExactAlarmPermission();
  }

  Future<bool> _scheduleIfNeeded(WorkoutReminder reminder) async {
    final id = notificationIdFor(reminder.id);
    await _notifications.cancelWorkoutReminder(notificationId: id);
    if (!reminder.enabled) return false;
    final next = reminder.nextOccurrence(DateTime.now());
    if (next == null) return false;
    await _notifications.scheduleWorkoutReminder(
      notificationId: id,
      scheduledDate: next,
      repeatDaily: reminder.repeatDaily,
    );
    return true;
  }

  Future<WorkoutReminder> addReminder({
    required int hour,
    required int minute,
    required bool repeatDaily,
    DateTime? date,
    bool enabled = true,
  }) async {
    final reminders = await loadReminders();
    var nextId = 1;
    for (final r in reminders) {
      if (r.id >= nextId) nextId = r.id + 1;
    }
    final reminder = WorkoutReminder(
      id: nextId,
      hour: hour,
      minute: minute,
      repeatDaily: repeatDaily,
      date: repeatDaily ? null : date,
      enabled: enabled,
    );
    await _scheduleIfNeeded(reminder);
    reminders.add(reminder);
    await saveReminders(reminders);
    return reminder;
  }

  Future<void> updateReminder(WorkoutReminder reminder) async {
    final reminders = await loadReminders();
    final index = reminders.indexWhere((r) => r.id == reminder.id);
    if (index == -1) return;
    await _scheduleIfNeeded(reminder);
    reminders[index] = reminder;
    await saveReminders(reminders);
  }

  Future<void> deleteReminder(int id) async {
    final reminders = await loadReminders();
    reminders.removeWhere((r) => r.id == id);
    await _notifications.cancelWorkoutReminder(
      notificationId: notificationIdFor(id),
    );
    await saveReminders(reminders);
  }

  /// 启动时重新排一遍已启用的提醒（设备时区/插件状态变化后保持一致）。
  Future<void> rescheduleAll() async {
    final reminders = await loadReminders();
    for (final reminder in reminders) {
      try {
        await _scheduleIfNeeded(reminder);
      } catch (e) {
        debugPrint('Failed to reschedule reminder ${reminder.id}: $e');
      }
    }
  }
}
