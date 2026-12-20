import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/screens/plan_form_screen.dart';
import 'package:workout_timer/services/database_helper.dart';
import 'package:workout_timer/services/plan_repository.dart';
import 'package:workout_timer/theme/theme_provider.dart';

/// 计划编辑第 3 步：计划默认休息 + 每个动作自定义休息（未设置跟随默认）。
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

  WorkoutPlan restPlan({
    int defaultRestSeconds = 90,
    int? firstCustomRest = 30,
  }) {
    return WorkoutPlan(
      id: 'plan-rest-ui',
      name: '推举日',
      targetMuscles: const [PrimaryMuscleGroup.chest],
      defaultRestSeconds: defaultRestSeconds,
      exercises: [
        PlanExercise(
          exerciseId: 'e1',
          targetSets: 3,
          order: 0,
          unmatchedName: '卧推',
          customRestSeconds: firstCustomRest,
        ),
        PlanExercise(
          exerciseId: 'e2',
          targetSets: 2,
          order: 1,
          unmatchedName: '飞鸟',
        ),
      ],
      createdAt: DateTime(2026, 1, 1),
    );
  }

  Finder restButton(String exerciseId) =>
      find.byKey(Key('pf-exercise-rest-$exerciseId'));

  Finder resetButton(String exerciseId) =>
      find.byKey(Key('pf-exercise-rest-reset-$exerciseId'));

  Finder textInside(Finder parent, String text) =>
      find.descendant(of: parent, matching: find.text(text));

  Future<PlanProvider> pumpPlanForm(
    WidgetTester tester,
    WorkoutPlan plan, {
    Size surfaceSize = const Size(430, 2200),
  }) async {
    await tester.binding.setSurfaceSize(surfaceSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    final planProvider = PlanProvider();
    await planProvider.createPlan(plan);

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
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PlanFormScreen(plan: plan),
                    ),
                  ),
                  child: const Text('open-form'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open-form'));
    await tester.pumpAndSettle();
    expect(find.byType(PlanFormScreen), findsOneWidget);
    return planProvider;
  }

  Future<void> pickDurationPreset(
    WidgetTester tester,
    int presetSeconds,
  ) async {
    await tester.tap(find.byKey(Key('duration-preset-$presetSeconds')));
    await tester.pump();
    await tester.tap(find.text('确认'));
    await tester.pumpAndSettle();
  }

  testWidgets('编辑页显示计划默认休息，动作显示继承值或自定义值', (tester) async {
    await pumpPlanForm(tester, restPlan());

    expect(find.byKey(const Key('pf-default-rest')), findsOneWidget);
    expect(
      textInside(find.byKey(const Key('pf-default-rest')), '1分30秒'),
      findsOneWidget,
    );
    expect(textInside(restButton('e1'), '自定义休息 30秒'), findsOneWidget);
    expect(textInside(restButton('e2'), '默认休息 1分30秒'), findsOneWidget);

    expect(resetButton('e1'), findsOneWidget);
    expect(resetButton('e2'), findsNothing);
  });

  testWidgets('窄屏 360 宽下休息按钮和组数控件都不溢出', (tester) async {
    await pumpPlanForm(tester, restPlan(), surfaceSize: const Size(360, 1600));

    expect(tester.takeException(), isNull);
    expect(restButton('e1'), findsOneWidget);
    expect(restButton('e2'), findsOneWidget);
    expect(find.byKey(const Key('pf-default-rest')), findsOneWidget);
  });

  testWidgets('改计划默认休息后，未单独设的动作跟着变，自定义动作不变；保存写入数据库', (tester) async {
    final planProvider = await pumpPlanForm(tester, restPlan());

    await tester.tap(find.byKey(const Key('pf-default-rest')));
    await tester.pumpAndSettle();
    expect(find.text('计划默认休息时长'), findsOneWidget);
    await pickDurationPreset(tester, 120);

    expect(
      textInside(find.byKey(const Key('pf-default-rest')), '2分钟'),
      findsOneWidget,
    );
    expect(textInside(restButton('e2'), '默认休息 2分钟'), findsOneWidget);
    expect(textInside(restButton('e1'), '自定义休息 30秒'), findsOneWidget);

    await tester.tap(find.text('保存修改'));
    await tester.pumpAndSettle();

    final saved = planProvider.plans.single;
    expect(saved.defaultRestSeconds, 120);
    expect(saved.exercises[0].customRestSeconds, 30);
    expect(saved.exercises[1].customRestSeconds, isNull);

    final reloaded = (await PlanRepository().getAllPlans()).single;
    expect(reloaded.defaultRestSeconds, 120);
    expect(reloaded.restSecondsFor(reloaded.exercises[1]), 120);
    expect(reloaded.restSecondsFor(reloaded.exercises[0]), 30);
  });

  testWidgets('动作可单独设休息、可清掉恢复默认；保存后覆盖值持久化', (tester) async {
    final planProvider = await pumpPlanForm(tester, restPlan());
    expect(textInside(restButton('e2'), '默认休息 1分30秒'), findsOneWidget);

    // 单独设 30 秒
    await tester.tap(restButton('e2'));
    await tester.pumpAndSettle();
    expect(find.text('设置动作休息时长'), findsOneWidget);
    await pickDurationPreset(tester, 30);
    expect(textInside(restButton('e2'), '自定义休息 30秒'), findsOneWidget);
    expect(resetButton('e2'), findsOneWidget);

    // 清掉覆盖 → 回到计划默认值
    await tester.tap(resetButton('e2'));
    await tester.pump();
    expect(textInside(restButton('e2'), '默认休息 1分30秒'), findsOneWidget);
    expect(resetButton('e2'), findsNothing);

    // 再设成 2 分钟；e1 原来的 30 秒不受影响
    await tester.tap(restButton('e2'));
    await tester.pumpAndSettle();
    await pickDurationPreset(tester, 120);
    expect(textInside(restButton('e2'), '自定义休息 2分钟'), findsOneWidget);
    expect(textInside(restButton('e1'), '自定义休息 30秒'), findsOneWidget);

    await tester.tap(find.text('保存修改'));
    await tester.pumpAndSettle();

    final saved = planProvider.plans.single;
    expect(saved.defaultRestSeconds, 90);
    expect(saved.exercises[0].customRestSeconds, 30);
    expect(saved.exercises[1].customRestSeconds, 120);

    final reloaded = (await PlanRepository().getAllPlans()).single;
    expect(reloaded.exercises[1].customRestSeconds, 120);
    expect(reloaded.restSecondsFor(reloaded.exercises[0]), 30);
    expect(reloaded.restSecondsFor(reloaded.exercises[1]), 120);
  });

  testWidgets('计划编辑可调整每组次数，保存后写入计划并可回读', (tester) async {
    final planProvider = await pumpPlanForm(tester, restPlan());
    String repsValue(String id) => tester
        .widget<Text>(find.byKey(Key('pf-exercise-reps-value-$id')))
        .data!;

    expect(repsValue('e1'), '12');
    expect(repsValue('e2'), '12');
    expect(find.text('每组次数'), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('pf-exercise-reps-decrease-e1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('pf-exercise-reps-increase-e2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('pf-exercise-reps-increase-e2')));
    await tester.pump();
    expect(repsValue('e1'), '11');
    expect(repsValue('e2'), '14');

    await tester.tap(find.text('保存修改'));
    await tester.pumpAndSettle();

    final saved = planProvider.plans.single;
    expect(saved.exercises[0].targetReps, 11);
    expect(saved.exercises[1].targetReps, 14);
    final reloaded = (await PlanRepository().getAllPlans()).single;
    expect(reloaded.exercises[0].targetReps, 11);
    expect(reloaded.exercises[1].targetReps, 14);
  });
}
