import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/providers/locale_provider.dart';
import 'package:workout_timer/screens/profile_setup_screen.dart';
import 'package:workout_timer/screens/settings_screen.dart';
import 'package:workout_timer/services/user_preferences_service.dart';
import 'package:workout_timer/theme/theme_provider.dart';

/// 首次进入填年龄/身高/体重/伤病；可跳过；设置里有入口可补填或修改。
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ServiceLocator.setup();
  });

  Future<void> openProfile(
    WidgetTester tester, {
    bool isFirstRun = true,
  }) async {
    await tester.binding.setSurfaceSize(const Size(480, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: themeProvider,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ProfileSetupScreen(isFirstRun: isFirstRun),
                    ),
                  ),
                  child: const Text('open-profile'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open-profile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileSetupScreen), findsOneWidget);
  }

  testWidgets('首次资料可填年龄/身高/体重/伤病，保存落盘并标记已完成', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pref_goal', 'strength');
    await openProfile(tester);
    expect(find.text('先认识一下你'), findsOneWidget);
    expect(find.byKey(const Key('profile-skip-button')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('profile-age-field')), '28');
    await tester.enterText(
      find.byKey(const Key('profile-height-field')),
      '175',
    );
    await tester.enterText(
      find.byKey(const Key('profile-weight-field')),
      '70.5',
    );
    await tester.tap(find.byKey(const Key('profile-has-injury')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('profile-injury-notes-field')),
      '右膝旧伤',
    );

    await tester.ensureVisible(find.byKey(const Key('profile-save-button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileSetupScreen), findsNothing);
    final loaded = await UserPreferencesService().loadPreferences();
    expect(loaded.age, 28);
    expect(loaded.heightCm, 175);
    expect(loaded.bodyWeight, 70.5);
    expect(loaded.hasInjury, isTrue);
    expect(loaded.injuryNotes, '右膝旧伤');
    expect(loaded.goal, 'strength', reason: '填资料不能丢掉原训练偏好');
    expect(prefs.getBool(UserPreferencesService.profileSetupDoneKey), isTrue);
  });

  testWidgets('首次资料可以跳过：标记已完成且不写入未填资料', (tester) async {
    await openProfile(tester);
    await tester.tap(find.byKey(const Key('profile-skip-button')));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileSetupScreen), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(UserPreferencesService.profileSetupDoneKey), isTrue);
    final loaded = await UserPreferencesService().loadPreferences();
    expect(loaded.age, 0);
    expect(loaded.bodyWeight, 0);
    expect(loaded.hasInjury, isFalse);
  });

  testWidgets('设置入口可再打开个人资料补填/修改（无跳过按钮，有原值预填）', (tester) async {
    await UserPreferencesService().savePreferences(
      const UserPreferences(age: 30, bodyWeight: 68, hasInjury: false),
    );
    await openProfile(tester, isFirstRun: false);
    expect(find.byKey(const Key('profile-skip-button')), findsNothing);
    final ageField = tester.widget<TextField>(
      find.byKey(const Key('profile-age-field')),
    );
    expect(ageField.controller?.text, '30');
    await tester.enterText(
      find.byKey(const Key('profile-weight-field')),
      '67.5',
    );
    await tester.ensureVisible(find.byKey(const Key('profile-save-button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();
    expect((await UserPreferencesService().loadPreferences()).bodyWeight, 67.5);
  });

  testWidgets('设置页有个人资料入口，点击进入 ProfileSetupScreen', (tester) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(UserPreferencesService.profileSetupDoneKey, true);
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    final localeProvider = LocaleProvider();
    await localeProvider.initialize();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider.value(value: localeProvider),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    final entry = find.byKey(const Key('settings-profile-entry'));
    expect(entry, findsOneWidget);
    await tester.scrollUntilVisible(
      entry,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(entry);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ProfileSetupScreen), findsOneWidget);
  });
}
