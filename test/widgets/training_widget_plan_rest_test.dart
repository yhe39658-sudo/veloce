import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/providers/training_progress_provider.dart';
import 'package:workout_timer/providers/training_provider.dart';
import 'package:workout_timer/theme/theme_provider.dart';
import 'package:workout_timer/widgets/training_widget.dart';

/// 计划模式点「休息」后：倒计时采用刚完成动作的 customRestSeconds；没设置则用计划默认值。
void main() {
  const timerChannel = MethodChannel('com.yhe39658.veloce/timer_service');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ServiceLocator.setup();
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

  WorkoutPlan restPlan() {
    return WorkoutPlan(
      id: 'plan-rest-training',
      name: '推举日',
      targetMuscles: const [PrimaryMuscleGroup.chest],
      defaultRestSeconds: 75,
      transitionRestSeconds: const [45],
      exercises: const [
        PlanExercise(
          exerciseId: 'e1',
          targetSets: 2,
          targetReps: 10,
          order: 0,
          unmatchedName: '卧推',
          customRestSeconds: 30,
        ),
        PlanExercise(
          exerciseId: 'e2',
          targetSets: 2,
          targetReps: 8,
          order: 1,
          unmatchedName: '飞鸟',
        ),
      ],
      createdAt: DateTime(2026, 1, 1),
    );
  }

  Future<TrainingProvider> pumpPlanTraining(WidgetTester tester) async {
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    final progress = TrainingProgressProvider()..startPlan(restPlan());

    late final TrainingProvider training;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider(create: (_) => PlanProvider()),
          ChangeNotifierProvider(
            create: (_) {
              training = TrainingProvider();
              return training;
            },
          ),
          ChangeNotifierProvider.value(value: progress),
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
    training.startExercise();
    await tester.pump(const Duration(milliseconds: 100));
    return training;
  }

  testWidgets('休息倒计时按动作取值；训练时按计划显示次数，休息不再弹窗', (tester) async {
    final training = await pumpPlanTraining(tester);
    final progress = tester
        .element(find.byType(TrainingWidget))
        .read<TrainingProgressProvider>();

    expect(training.restDuration, 60, reason: '自由训练默认值不应被计划改动');
    // 计划模式显示动作、组进度和计划次数。
    expect(find.textContaining('卧推'), findsWidgets);
    expect(find.textContaining('10次/组'), findsOneWidget);

    // e1 第 1 组：自定义 30 秒
    await tester.tap(find.text('休息'));
    await tester.pump();
    expect(training.isResting, isTrue);
    expect(find.text('跳过'), findsNothing, reason: '不应再弹出次数记录对话框');
    expect(find.text('休息中'), findsNothing);
    expect(progress.getExerciseSetsData('e1').single.reps, 10);
    expect(training.restDuration, 30);
    expect(training.restRemaining, 30);
    expect(training.restDuration, 30);
    training.skipRest();
    await tester.pump();
    expect(training.isExercising, isTrue);
    expect(training.restDuration, 60, reason: '休息结束后回到自由训练默认值');

    // e1 第 2 组（最后一组）：动作已切到 e2，此后再休息属于
    // e1 → e2 的动作过渡，没单独设过渡就用计划默认 75 秒。
    await tester.tap(find.text('休息'));
    await tester.pump();
    expect(progress.currentExercise?.exerciseId, 'e2');
    expect(training.isResting, isTrue);
    expect(training.restDuration, 45, reason: 'e1 → e2 单独设置的过渡休息');
    expect(training.restRemaining, 45);
    expect(progress.getExerciseSetsData('e1').length, 2);
    expect(progress.getExerciseSetsData('e1').last.reps, 10);
    expect(find.textContaining('8次/组'), findsOneWidget);
    training.skipRest();
    await tester.pump();
    expect(training.isExercising, isTrue);

    // e2 第 1 组：没有 customRestSeconds → 用计划默认 75 秒，不是上一动作的 30 秒。
    await tester.tap(find.text('休息'));
    await tester.pump();
    expect(progress.currentExercise?.exerciseId, 'e2');
    expect(training.isResting, isTrue);
    expect(training.restDuration, 75);
    expect(training.restRemaining, 75);
    expect(progress.getExerciseSetsData('e2').single.reps, 8);

    // 卸掉组件树触发 provider.dispose，取消训练计时器。
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
