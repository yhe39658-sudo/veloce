import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/screens/reminder_screen.dart';
import 'package:workout_timer/services/notification_service.dart';
import 'package:workout_timer/services/workout_reminder_service.dart';
import 'package:workout_timer/theme/theme_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpReminder(
    WidgetTester tester,
    WorkoutReminderService service,
  ) async {
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: themeProvider,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ReminderScreen(service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('有提醒时显示时间/重复方式；点添加弹编辑框并可保存新提醒', (tester) async {
    final notifications = _FakeNotifications();
    final service = WorkoutReminderService(notifications: notifications);
    await service.addReminder(hour: 7, minute: 30, repeatDaily: true);
    await pumpReminder(tester, service);

    expect(find.text('07:30'), findsOneWidget);
    expect(find.text('每天'), findsOneWidget);
    expect(find.byKey(const Key('reminder-switch-1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('reminder-add-button')));
    await tester.pumpAndSettle();
    expect(find.text('新建提醒'), findsOneWidget);
    expect(find.byKey(const Key('reminder-time-button')), findsOneWidget);
    expect(find.byKey(const Key('reminder-repeat-daily')), findsOneWidget);
    await tester.tap(find.byKey(const Key('reminder-repeat-once')));
    await tester.pump();
    expect(find.byKey(const Key('reminder-date-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('reminder-save-button')));
    await tester.pumpAndSettle();

    final loaded = await service.loadReminders();
    expect(loaded, hasLength(2));
    expect(loaded.any((r) => r.repeatDaily == false && r.date != null), isTrue);
    expect(notifications.scheduled.length, greaterThanOrEqualTo(2));
    expect(notifications.permissionRequests, greaterThanOrEqualTo(1));
    // 等 SnackBar 消失，避免残留计时器。
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('开关可停用提醒，删除按钮移除提醒', (tester) async {
    final notifications = _FakeNotifications();
    final service = WorkoutReminderService(notifications: notifications);
    await service.addReminder(hour: 7, minute: 30, repeatDaily: true);
    await pumpReminder(tester, service);

    await tester.tap(find.byKey(const Key('reminder-switch-1')));
    await tester.pumpAndSettle();
    expect((await service.loadReminders()).single.enabled, isFalse);

    await tester.tap(find.byKey(const Key('reminder-delete-1')));
    await tester.pumpAndSettle();
    expect(await service.loadReminders(), isEmpty);
    expect(find.byKey(const Key('reminder-item-1')), findsNothing);
    expect(find.text('还没有健身提醒'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
  });
}

class _FakeNotifications extends NotificationService {
  int permissionRequests = 0;
  int scheduleCalls = 0;
  final List<Map<String, Object?>> scheduled = [];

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
    scheduleCalls++;
    scheduled.add({
      'notificationId': notificationId,
      'scheduledDate': scheduledDate,
      'repeatDaily': repeatDaily,
    });
  }

  @override
  Future<void> cancelWorkoutReminder({required int notificationId}) async {}
}
