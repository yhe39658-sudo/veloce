import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/main.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/providers/training_progress_provider.dart';
import 'package:workout_timer/providers/training_provider.dart';
import 'package:workout_timer/screens/running_screen.dart';
import 'package:workout_timer/theme/theme_provider.dart';

/// v1.12 用户明确要求撤掉「双击中间时钟按钮进跑步模式」入口。
void main() {
  const timerChannel = MethodChannel('com.yhe39658.veloce/timer_service');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(timerChannel, (call) async => null);
    ServiceLocator.setup();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(timerChannel, null);
  });

  testWidgets('训练进行中双击中央时钟：不再切跑步，训练不受影响', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('privacy_policy_accepted', true);
    await prefs.setBool('onboarding_done', true);
    await prefs.setBool('profile_setup_done', true);
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    late final TrainingProvider training;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider(
            create: (_) {
              training = TrainingProvider();
              return training;
            },
          ),
          ChangeNotifierProvider(create: (_) => PlanProvider()),
          ChangeNotifierProvider(create: (_) => TrainingProgressProvider()),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MainNavigation(),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    training.startExercise();
    await tester.pump();
    final center = find.byKey(const Key('nav-center-timer-button'));
    await tester.tap(center);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(center);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(RunningScreen), findsNothing);
    expect(training.isExercising, isTrue);
  });
}
