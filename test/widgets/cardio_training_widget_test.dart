import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/models/exercise.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/providers/training_progress_provider.dart';
import 'package:workout_timer/providers/training_provider.dart';
import 'package:workout_timer/theme/theme_provider.dart';
import 'package:workout_timer/widgets/training_widget.dart';

/// 有氧计划训练：开始→计时→（按距离型录入距离）→结束，记录时长+距离，
/// 不出现组×次数、不会写 SetData。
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

  Exercise cardio(String id, String name, String mode) => Exercise(
    id: id,
    name: name,
    nameEn: name,
    primaryMuscle: PrimaryMuscleGroup.cardio,
    secondaryMuscles: const [],
    equipment: 'body only',
    level: 'beginner',
    cardioMetric: mode,
    recommendation: const ExerciseRecommendation(
      recommendedSets: 3,
      minReps: 10,
      maxReps: 12,
      restSeconds: 60,
    ),
  );

  WorkoutPlan planWith(Exercise exercise, PlanExercise planExercise) =>
      WorkoutPlan(
        id: 'cardio-plan',
        name: '有氧日',
        targetMuscles: const [PrimaryMuscleGroup.cardio],
        exercises: [planExercise],
        createdAt: DateTime(2026, 1, 1),
      );

  Future<(TrainingProvider, TrainingProgressProvider)> pumpCardio(
    WidgetTester tester,
    WorkoutPlan plan,
  ) async {
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    final progress = TrainingProgressProvider()..startPlan(plan);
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
    return (training, progress);
  }

  testWidgets('距离型有氧：目标距离→开始→结束并录入距离（公里）→记录时长+距离', (tester) async {
    // 户外跑步现在会跟动作自动进入跑步模式；通用距离录入用非专属有氧（骑行）验证。
    final run = cardio('outdoor_cycling', '户外骑行', 'distance');
    final planExercise = PlanExercise(
      exerciseId: run.id,
      exercise: run,
      targetSets: 3,
      targetReps: 12,
      targetDistanceMeters: 5000,
      order: 0,
    );
    final (training, progress) = await pumpCardio(
      tester,
      planWith(run, planExercise),
    );

    // 空闲：显示有氧目标距离，没有组×次数。
    expect(find.text('目标 5.0 公里'), findsOneWidget);
    expect(find.text('有氧目标'), findsOneWidget);
    expect(find.textContaining('次/组'), findsNothing);

    training.startExercise();
    await tester.pump(const Duration(milliseconds: 100));
    expect(training.isExercising, isTrue);
    expect(find.text('结束有氧'), findsOneWidget);
    expect(find.text('休息'), findsNothing);
    expect(find.textContaining('次/组'), findsNothing);

    await tester.tap(find.text('结束有氧'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('记录本次距离'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('training-cardio-distance-field')),
      '2.5',
    );
    await tester.tap(find.byKey(const Key('training-cardio-distance-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 100));

    expect(progress.completedCardioCount, 1);
    expect(progress.getCardioDistanceMeters('outdoor_cycling'), 2500);
    expect(progress.getCardioDurationSeconds('outdoor_cycling'), isNotNull);
    expect(progress.getExerciseSetsData('outdoor_cycling'), isEmpty);
    expect(progress.totalCompletedSets, 0);
    expect(progress.isAllExercisesComplete, isTrue);
    expect(training.isCompleted, isTrue);

    final record = progress.generateRecord();
    final recorded = record.exercises.single;
    expect(recorded.completedSets, 0);
    expect(recorded.durationSeconds, isNotNull);
    expect(recorded.distanceMeters, 2500);
    expect(recorded.setsData, isNull);
    expect(record.totalSets, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('时长型有氧：目标 15 分钟→开始→结束直接记录时长，没有组/次数', (tester) async {
    final rope = cardio('Rope_Jumping', '跳绳', 'duration');
    final planExercise = PlanExercise(
      exerciseId: rope.id,
      exercise: rope,
      targetSets: 3,
      targetReps: 12,
      targetDurationMinutes: 15,
      order: 0,
    );
    final (training, progress) = await pumpCardio(
      tester,
      planWith(rope, planExercise),
    );
    expect(find.text('目标 15 分钟'), findsOneWidget);
    expect(find.textContaining('次/组'), findsNothing);

    training.startExercise();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('结束有氧'), findsOneWidget);
    await tester.tap(find.text('结束有氧'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // 时长型不弹距离录入框，直接结束并记录。
    expect(find.text('记录本次距离'), findsNothing);
    expect(progress.completedCardioCount, 1);
    expect(progress.getCardioDurationSeconds('Rope_Jumping'), isNotNull);
    expect(progress.getCardioDistanceMeters('Rope_Jumping'), isNull);
    expect(progress.getExerciseSetsData('Rope_Jumping'), isEmpty);
    expect(training.isCompleted, isTrue);
    final recorded = progress.generateRecord().exercises.single;
    expect(recorded.isCardio, isTrue);
    expect(recorded.durationSeconds, isNotNull);
    expect(recorded.distanceMeters, isNull);
    expect(recorded.setsData, isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
