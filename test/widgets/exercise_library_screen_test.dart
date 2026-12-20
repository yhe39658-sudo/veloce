import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/screens/exercise_selection_screen.dart';
import 'package:workout_timer/services/database_helper.dart';
import 'package:workout_timer/services/exercise_service.dart';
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
    await ExerciseService.loadExercises();
  });

  testWidgets('动作选择页：8 大类/三组筛选/新手推荐/有氧无单独跑步入口', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final planProvider = PlanProvider();
    await planProvider.loadPlans();
    expect(planProvider.exercises, hasLength(100));
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider.value(value: planProvider),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ExerciseSelectionScreen(
            selectedMuscles: [PrimaryMuscleGroup.chest],
          ),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // 8 个一级分类 chips 全部存在。
    for (final muscle in PrimaryMuscleGroup.values) {
      expect(
        find.byKey(Key('ex-muscle-filter-${muscle.name}')),
        findsOneWidget,
      );
    }
    expect(find.text('新手推荐'), findsOneWidget);
    expect(find.text('全部动作'), findsOneWidget);

    // 三组筛选存在（难度/动作模式 in view; equipment key verified).
    expect(find.byKey(const Key('ex-level-filter-all')), findsOneWidget);
    expect(find.byKey(const Key('ex-level-filter-beginner')), findsOneWidget);
    expect(find.byKey(const Key('ex-pattern-filter-push')), findsOneWidget);
    expect(
      find.byKey(const Key('ex-equipment-filter-bodyweight')),
      findsOneWidget,
    );

    // 选动作模式「推」→ 新手推荐区隐藏（有筛选条件时）。
    await tester.ensureVisible(find.byKey(const Key('ex-pattern-filter-push')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ex-pattern-filter-push')));
    await tester.pump();
    expect(find.text('新手推荐'), findsNothing);
    // 恢复全部后又有推荐。
    await tester.tap(find.byKey(const Key('ex-pattern-filter-all')));
    await tester.pump();
    expect(find.text('新手推荐'), findsOneWidget);

    // 切到有氧分类：不再有单独的「跑步模式」入口，有氧模式由动作本身决定。
    await tester.ensureVisible(
      find.byKey(const Key('ex-muscle-filter-cardio')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('ex-muscle-filter-cardio')));
    await tester.pump();
    expect(find.byKey(const Key('ex-running-entry')), findsNothing);
    expect(find.text('跑步模式'), findsNothing);
  });
}
