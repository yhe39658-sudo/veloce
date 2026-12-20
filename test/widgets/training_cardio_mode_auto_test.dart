import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/models/cardio_mode.dart';
import 'package:workout_timer/models/exercise.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/run_record.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/providers/training_progress_provider.dart';
import 'package:workout_timer/providers/training_provider.dart';
import 'package:workout_timer/services/notification_service.dart';
import 'package:workout_timer/theme/theme_provider.dart';
import 'package:workout_timer/widgets/training_widget.dart';

/// v1.12：有氧模式跟动作走，不再需要独立「跑步模式」/双击时钟入口。
void main() {
  const timerChannel = MethodChannel('com.yhe39658.veloce/timer_service');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ServiceLocator.setup();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(timerChannel, (call) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(timerChannel, null);
  });

  Exercise cardio(String id, String name, String nameEn) => Exercise(
    id: id,
    name: name,
    nameEn: nameEn,
    primaryMuscle: PrimaryMuscleGroup.cardio,
    secondaryMuscles: const [],
    equipment: 'body only',
    level: 'beginner',
    cardioMetric: 'distance',
    recommendation: const ExerciseRecommendation(
      recommendedSets: 3,
      minReps: 10,
      maxReps: 12,
      restSeconds: 60,
    ),
  );

  PlanExercise planExercise(Exercise exercise, {double distance = 5000}) =>
      PlanExercise(
        exerciseId: exercise.id,
        exercise: exercise,
        targetSets: 3,
        targetReps: 12,
        targetDistanceMeters: distance,
        order: 0,
      );

  testWidgets('今日计划是跑步：点「开始运动」自动进跑步模式，保存后写回计划时长/距离', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final exercise = cardio('outdoor_running', '户外跑步', 'Outdoor Running');
    final plan = WorkoutPlan(
      id: 'p-run',
      name: '跑步日',
      targetMuscles: const [PrimaryMuscleGroup.cardio],
      createdAt: DateTime(2026, 1, 1),
      exercises: [planExercise(exercise)],
    );
    final themeProvider = ThemeProvider();
    await themeProvider.initialize();
    final progress = TrainingProgressProvider()..startPlan(plan);
    final training = TrainingProvider(
      notificationService: _NoopNotificationService(),
    );
    final opened = <CardioMode>[];
    final flags = <String, bool>{};
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider(create: (_) => PlanProvider()),
          ChangeNotifierProvider.value(value: training),
          ChangeNotifierProvider.value(value: progress),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TrainingWidget(
              cardioScreenBuilder:
                  (mode, {autoStart = false, returnResultOnSave = false}) {
                    opened.add(mode);
                    flags['autoStart'] = autoStart;
                    flags['returnResultOnSave'] = returnResultOnSave;
                    return _FakeCardioScreen(mode: mode);
                  },
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('开始运动'), findsOneWidget);

    await tester.tap(find.text('开始运动'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('fake-cardio-running')), findsOneWidget);
    expect(opened, [CardioMode.running]);
    expect(flags['autoStart'], isTrue);
    expect(flags['returnResultOnSave'], isTrue);
    expect(training.isExercising, isTrue);

    await tester.tap(find.byKey(const Key('fake-cardio-finish')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('fake-cardio-running')), findsNothing);
    expect(training.isCompleted, isTrue);
    expect(progress.isAllExercisesComplete, isTrue);
    expect(progress.getCardioDurationSeconds('outdoor_running'), 600);
    expect(progress.getCardioDistanceMeters('outdoor_running'), 2000);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('快走/游泳计划：requestAutoStart（计划详情开始训练）自动进各自模式', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final entry in <(String, String, String, CardioMode)>[
      ('brisk_walking', '快走', 'Brisk Walking', CardioMode.walking),
      ('swimming', '游泳', 'Swimming', CardioMode.swimming),
    ]) {
      final exercise = cardio(entry.$1, entry.$2, entry.$3);
      final plan = WorkoutPlan(
        id: 'p-${entry.$1}',
        name: entry.$2,
        targetMuscles: const [PrimaryMuscleGroup.cardio],
        createdAt: DateTime(2026, 1, 1),
        exercises: [planExercise(exercise)],
      );
      final themeProvider = ThemeProvider();
      await themeProvider.initialize();
      final progress = TrainingProgressProvider()..startPlan(plan);
      progress.requestAutoStart();
      final training = TrainingProvider(
        notificationService: _NoopNotificationService(),
      );
      final opened = <CardioMode>[];
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: themeProvider),
            ChangeNotifierProvider(create: (_) => PlanProvider()),
            ChangeNotifierProvider.value(value: training),
            ChangeNotifierProvider.value(value: progress),
          ],
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TrainingWidget(
                cardioScreenBuilder:
                    (mode, {autoStart = false, returnResultOnSave = false}) {
                      opened.add(mode);
                      return _FakeCardioScreen(mode: mode);
                    },
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byKey(Key('fake-cardio-${entry.$4.name}')), findsOneWidget);
      expect(opened, [entry.$4]);
      expect(training.isExercising, isTrue);

      await tester.tap(find.byKey(const Key('fake-cardio-finish')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        progress.getCardioDistanceMeters(entry.$1),
        entry.$4 == CardioMode.swimming ? 1500 : 2000,
      );
      expect(training.isCompleted, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));
      training.dispose();
    }
  });
}

class _FakeCardioScreen extends StatelessWidget {
  final CardioMode mode;

  const _FakeCardioScreen({required this.mode});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('FAKE ${mode.name}', key: Key('fake-cardio-${mode.name}')),
            ElevatedButton(
              key: const Key('fake-cardio-finish'),
              onPressed: () {
                Navigator.of(context).pop<RunRecord>(
                  RunRecord(
                    id: 'fake-${mode.name}',
                    startedAt: DateTime(2026, 12, 20, 9),
                    endedAt: DateTime(2026, 12, 20, 9, 10),
                    durationSeconds: 600,
                    distanceMeters: mode == CardioMode.swimming ? 1500 : 2000,
                    mode: mode,
                  ),
                );
              },
              child: const Text('finish-fake'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoopNotificationService extends NotificationService {
  @override
  Future<void> requestPermissions() async {}
}
