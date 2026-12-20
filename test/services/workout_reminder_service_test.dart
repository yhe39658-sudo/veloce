import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/models/workout_reminder.dart';
import 'package:workout_timer/services/notification_service.dart';
import 'package:workout_timer/services/workout_reminder_service.dart';

/// 健身提醒：下次触发时间（每天/一次性）、持久化、通知排程/取消。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('WorkoutReminder.nextOccurrence', () {
    test('每天提醒：今天时间未到就今天，已过就明天', () {
      const reminder = WorkoutReminder(
        id: 1,
        hour: 20,
        minute: 30,
        repeatDaily: true,
      );
      final before = reminder.nextOccurrence(DateTime(2026, 12, 19, 19, 0));
      expect(before, DateTime(2026, 12, 19, 20, 30));
      final after = reminder.nextOccurrence(DateTime(2026, 12, 19, 21, 0));
      expect(after, DateTime(2026, 12, 20, 20, 30));
      // 跨月
      final monthEnd = reminder.nextOccurrence(DateTime(2026, 12, 31, 23, 59));
      expect(monthEnd, DateTime(2027, 1, 1, 20, 30));
    });

    test('一次性提醒：未来返回指定日期时间，过期返回 null', () {
      final reminder = WorkoutReminder(
        id: 2,
        hour: 9,
        minute: 15,
        repeatDaily: false,
        date: DateTime(2026, 12, 21),
      );
      expect(
        reminder.nextOccurrence(DateTime(2026, 12, 19, 8)),
        DateTime(2026, 12, 21, 9, 15),
      );
      expect(reminder.nextOccurrence(DateTime(2026, 12, 21, 10)), isNull);
    });

    test('JSON 往返保留全部字段', () {
      final reminder = WorkoutReminder(
        id: 7,
        hour: 6,
        minute: 5,
        repeatDaily: false,
        date: DateTime(2026, 12, 31),
        enabled: false,
      );
      final restored = WorkoutReminder.fromJson(reminder.toJson());
      expect(restored, reminder);
      expect(restored.date, DateTime(2026, 12, 31));
    });
  });

  group('WorkoutReminderService', () {
    test('新增每天提醒会排程并持久化；下次 load 读回', () async {
      final notifications = _FakeNotificationService();
      final service = WorkoutReminderService(notifications: notifications);
      final reminder = await service.addReminder(
        hour: 7,
        minute: 30,
        repeatDaily: true,
      );
      expect(reminder.id, 1);
      expect(notifications.scheduled, hasLength(1));
      expect(
        notifications.scheduled.single['notificationId'],
        WorkoutReminderService.notificationIdFor(1),
      );
      expect(notifications.scheduled.single['repeatDaily'], isTrue);
      final scheduled =
          notifications.scheduled.single['scheduledDate'] as DateTime;
      expect(scheduled.hour, 7);
      expect(scheduled.minute, 30);
      expect(scheduled.isAfter(DateTime.now()), isTrue);

      final loaded = await WorkoutReminderService(
        notifications: notifications,
      ).loadReminders();
      expect(loaded, [reminder]);
    });

    test('更新时先取消旧提醒再按新时间重排；停用后不再排程', () async {
      final notifications = _FakeNotificationService();
      final service = WorkoutReminderService(notifications: notifications);
      final first = await service.addReminder(
        hour: 7,
        minute: 30,
        repeatDaily: true,
      );
      final updated = first.copyWith(hour: 21, minute: 0);
      await service.updateReminder(updated);
      expect(updated.hour, 21);
      expect(
        notifications.canceled,
        contains(WorkoutReminderService.notificationIdFor(first.id)),
      );
      expect(notifications.scheduled.last['scheduledDate'], isA<DateTime>());
      expect(
        (notifications.scheduled.last['scheduledDate'] as DateTime).hour,
        21,
      );

      await service.updateReminder(updated.copyWith(enabled: false));
      final loaded = await service.loadReminders();
      expect(loaded.single.enabled, isFalse);
      expect(notifications.scheduled.length, 2, reason: '停用不应新增排程');
    });

    test('一次性提醒排程 repeatDaily=false；删除时取消通知并持久化', () async {
      final notifications = _FakeNotificationService();
      final service = WorkoutReminderService(notifications: notifications);
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final reminder = await service.addReminder(
        hour: 8,
        minute: 0,
        repeatDaily: false,
        date: DateTime(tomorrow.year, tomorrow.month, tomorrow.day),
      );
      expect(notifications.scheduled.single['repeatDaily'], isFalse);
      expect(
        (notifications.scheduled.single['scheduledDate'] as DateTime).day,
        tomorrow.day,
      );

      await service.deleteReminder(reminder.id);
      expect(await service.loadReminders(), isEmpty);
      expect(
        notifications.canceled.last,
        WorkoutReminderService.notificationIdFor(reminder.id),
      );
    });
  });
}

class _FakeNotificationService extends NotificationService {
  final List<Map<String, Object?>> scheduled = [];
  final List<int> canceled = [];
  int permissionRequests = 0;

  @override
  Future<void> requestPermissions() async {
    permissionRequests++;
  }

  @override
  Future<void> scheduleWorkoutReminder({
    required int notificationId,
    required DateTime scheduledDate,
    required bool repeatDaily,
  }) async {
    scheduled.add({
      'notificationId': notificationId,
      'scheduledDate': scheduledDate,
      'repeatDaily': repeatDaily,
    });
  }

  @override
  Future<void> cancelWorkoutReminder({required int notificationId}) async {
    canceled.add(notificationId);
  }
}
