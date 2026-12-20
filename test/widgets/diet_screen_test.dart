import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/providers/diet_provider.dart';
import 'package:workout_timer/screens/diet_ai_import_screen.dart';
import 'package:workout_timer/screens/diet_screen.dart';
import 'package:workout_timer/services/database_helper.dart';
import 'package:workout_timer/theme/theme_provider.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ServiceLocator.setup();
    await DatabaseHelper.resetForTesting();
  });

  Future<DietProvider> pumpDiet(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    final dietProvider = DietProvider();
    await dietProvider.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider.value(value: dietProvider),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DietScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return dietProvider;
  }

  testWidgets('手动添加：填名称/热量/选午餐并保存后显示、计入总热量', (tester) async {
    final provider = await pumpDiet(tester);
    expect(find.text('还没有饮食计划') /* empty body text differs */, findsNothing);
    expect(find.text('手动添加'), findsOneWidget);

    await tester.tap(find.byKey(const Key('diet-add-button')));
    await tester.pumpAndSettle();
    expect(find.text('添加食物'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('diet-name-field')), '鸡胸肉');
    await tester.enterText(find.byKey(const Key('diet-calories-field')), '250');
    await tester.enterText(find.byKey(const Key('diet-protein-field')), '40');
    await tester.tap(find.byKey(const Key('diet-meal-lunch')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('diet-save-button')));
    await tester.pumpAndSettle();

    final entries = provider.entries;
    expect(entries, hasLength(1));
    expect(entries.single.mealType, 'lunch');
    expect(entries.single.name, '鸡胸肉');
    expect(entries.single.calories, 250);
    expect(entries.single.proteinG, 40);
    expect(find.text('鸡胸肉'), findsOneWidget);
    expect(find.text('250 千卡'), findsWidgets);
  });

  testWidgets('AI 导入：贴文字 → 解析预览 → 确认导入后列表更新', (tester) async {
    final provider = await pumpDiet(tester);
    await tester.tap(find.byKey(const Key('diet-ai-button')));
    await tester.pumpAndSettle();
    expect(find.byType(DietAiImportScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('diet-ai-input')),
      '早餐：燕麦粥 300千卡 蛋白质12g 碳水50g 脂肪6g\n午餐：鸡胸肉 250千卡 蛋白质40g',
    );
    await tester.ensureVisible(find.byKey(const Key('diet-ai-parse-button')));
    await tester.tap(find.byKey(const Key('diet-ai-parse-button')));
    await tester.pumpAndSettle();
    expect(find.text('将导入 2 条食物'), findsOneWidget);
    expect(find.text('燕麦粥'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('diet-ai-import-button')));
    await tester.tap(find.byKey(const Key('diet-ai-import-button')));
    await tester.pumpAndSettle();

    expect(provider.entries, hasLength(2));
    expect(provider.totalCalories, 550);
    expect(find.text('燕麦粥'), findsOneWidget);
    expect(find.byType(DietAiImportScreen), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
  });
}
