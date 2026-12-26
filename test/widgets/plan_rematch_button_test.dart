import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/models/exercise.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/providers/training_progress_provider.dart';
import 'package:workout_timer/providers/training_provider.dart';
import 'package:workout_timer/services/exercise_service.dart';
import 'package:workout_timer/services/plan_repository.dart';
import 'package:workout_timer/theme/theme_provider.dart';
import 'package:workout_timer/widgets/plan_detail_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => ExerciseService.loadExercises());

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ServiceLocator.setup();
  });

  testWidgets('已导入计划：点重新匹配 → 转圈 → 内联成功 → 按钮消失/动作补全', (tester) async {
    final broken = WorkoutPlan(
      id: 'broken-plan',
      name: 'AI 训练计划 - 第4天',
      targetMuscles: const [],
      createdAt: DateTime(2026, 12, 21),
      exercises: const [
        PlanExercise(
          exerciseId: 'unmatched_1',
          unmatchedName: '标准深蹲',
          targetSets: 4,
          targetReps: 20,
          order: 0,
        ),
        PlanExercise(
          exerciseId: 'unmatched_2',
          unmatchedName: '保加利亚分腿蹲',
          targetSets: 3,
          targetReps: 24,
          order: 1,
        ),
        PlanExercise(
          exerciseId: 'unmatched_3',
          unmatchedName: '单腿臀桥',
          targetSets: 3,
          targetReps: 30,
          order: 2,
        ),
        PlanExercise(
          exerciseId: 'unmatched_4',
          unmatchedName: '行进弓步',
          targetSets: 3,
          targetReps: 24,
          order: 3,
        ),
      ],
    );
    final repo = _FakeRepo()..existing = [broken];
    final provider = PlanProvider(repository: repo);
    await provider.loadPlans();
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();

    await tester.binding.setSurfaceSize(const Size(700, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider(create: (_) => TrainingProvider()),
          ChangeNotifierProvider(create: (_) => TrainingProgressProvider()),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) =>
                      PlanDetailSheet(plan: broken, onAddToDate: () {}),
                ),
                child: const Text('open-sheet'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open-sheet'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('plan-rematch-button')), findsOneWidget);

    final gate = Completer<void>();
    repo.updateGate = gate;
    await tester.tap(find.byKey(const Key('plan-rematch-button')));
    await tester.pump();
    expect(find.text('正在重新匹配…'), findsOneWidget, reason: '应立刻显示转圈/处理中状态');
    expect(tester.takeException(), isNull);

    gate.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const Key('plan-rematch-button')),
      findsNothing,
      reason: '全部补全后按钮消失',
    );
    expect(
      find.byKey(const Key('plan-rematch-feedback')),
      findsOneWidget,
      reason: '成功提示要在弹层内可见，不能只发被挡住的 SnackBar',
    );
    expect(repo.updated, hasLength(1));
    final saved = repo.updated.single;
    expect(saved.targetMuscles.map((e) => e.name), ['legs']);
    expect(saved.exercises.every((e) => e.exercise != null), isTrue);
    expect(
      saved.exercises.every((e) => e.exercise!.imageUrl?.isNotEmpty ?? false),
      isTrue,
    );
    expect(
      provider.plans.single.exercises.every((e) => e.exercise != null),
      isTrue,
    );
  });
}

class _FakeRepo extends PlanRepository {
  List<WorkoutPlan> existing = [];
  List<WorkoutPlan> updated = [];
  Completer<void>? updateGate;

  @override
  Future<int> ensureRecurringOccurrences({int weeksAhead = 12}) async => 0;

  @override
  Future<Map<DateTime, List<String>>> getPlansForMonth(DateTime month) async =>
      {};

  @override
  Future<List<WorkoutPlan>> getAllPlans({List<Exercise>? exercises}) async =>
      List.of(existing);

  @override
  Future<void> updatePlan(WorkoutPlan plan) async {
    final gate = updateGate;
    if (gate != null) await gate.future;
    updated.add(plan);
  }
}
