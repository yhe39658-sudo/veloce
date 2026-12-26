import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/providers/check_in_provider.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/providers/training_progress_provider.dart';
import 'package:workout_timer/providers/training_provider.dart';
import 'package:workout_timer/services/database_helper.dart';
import 'package:workout_timer/services/notification_service.dart';
import 'package:workout_timer/theme/theme_provider.dart';
import 'package:workout_timer/widgets/training_widget.dart';

/// 每日训练签到：头部手动点签到；点「开始运动」也自动签到。
void main() {
  const timerChannel = MethodChannel('com.yhe39658.veloce/timer_service');

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ServiceLocator.setup();
    await DatabaseHelper.resetForTesting();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(timerChannel, (call) async {
          if (call.method == 'getRemainingTime') {
            return {'remaining': 0, 'completed': false, 'mode': 'none'};
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(timerChannel, null);
  });

  Future<(CheckInProvider, TrainingProvider)> pumpTraining(
    WidgetTester tester,
  ) async {
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    final checkIn = CheckInProvider();
    await checkIn.load();
    final training = TrainingProvider(
      notificationService: _NoopNotificationService(),
    );
    addTearDown(training.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider(create: (_) => PlanProvider()),
          ChangeNotifierProvider.value(value: training),
          ChangeNotifierProvider(create: (_) => TrainingProgressProvider()),
          ChangeNotifierProvider.value(value: checkIn),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: TrainingWidget()),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    return (checkIn, training);
  }

  testWidgets('手动点头部「签到」：当天变为已签到并显示连续天数提示', (tester) async {
    final (checkIn, _) = await pumpTraining(tester);
    expect(checkIn.checkedInToday, isFalse);
    final button = find.byKey(const Key('training-check-in-button'));
    expect(button, findsOneWidget);
    expect(
      find.descendant(of: button, matching: find.text('签到')),
      findsOneWidget,
    );

    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(checkIn.checkedInToday, isTrue);
    expect(
      find.descendant(of: button, matching: find.text('已签到')),
      findsOneWidget,
    );
    expect(find.textContaining('签到成功'), findsOneWidget);

    // 等 SnackBar 自动收起，避免残留计时器。
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('点「开始运动」自动完成当天签到（不需要再手动点）', (tester) async {
    final (checkIn, training) = await pumpTraining(tester);
    expect(checkIn.checkedInToday, isFalse);
    expect(find.text('签到'), findsOneWidget);

    await tester.tap(find.text('开始运动'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(training.isExercising, isTrue);
    expect(checkIn.checkedInToday, isTrue);
    expect(find.text('已签到'), findsOneWidget);

    training.resetWorkout();
    await tester.pump();
  });

  testWidgets('360 宽窄屏：左对齐大标题、同规格图标按钮、签到移到标题下方', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpTraining(tester);

    final title = find.text('训练计时器');
    final tools = find.byKey(const Key('training-tools-button'));
    final plan = find.byKey(const Key('training-plan-button'));
    final checkIn = find.byKey(const Key('training-check-in-button'));
    expect(title, findsOneWidget);
    expect(tools, findsOneWidget);
    expect(plan, findsOneWidget);
    expect(checkIn, findsOneWidget);
    final titleRect = tester.getRect(title);
    final toolsRect = tester.getRect(tools);
    final planRect = tester.getRect(plan);
    final checkInRect = tester.getRect(checkIn);
    expect(titleRect.overlaps(toolsRect), isFalse);
    expect(titleRect.overlaps(planRect), isFalse);
    expect(titleRect.left, lessThanOrEqualTo(21));
    expect(toolsRect.size, const Size(44, 44));
    expect(planRect.size, const Size(44, 44));
    expect((toolsRect.center.dy - planRect.center.dy).abs(), lessThan(0.01));
    expect(checkInRect.top, greaterThan(titleRect.bottom));
    expect(titleRect.width, greaterThan(0));
    expect(tester.takeException(), isNull);
  });
}

class _NoopNotificationService extends NotificationService {
  @override
  Future<void> requestPermissions() async {}
}
