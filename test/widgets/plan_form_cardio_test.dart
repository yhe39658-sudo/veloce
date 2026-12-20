import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/l10n/app_localizations.dart';
import 'package:workout_timer/models/exercise.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/theme/app_theme.dart';
import 'package:workout_timer/widgets/plan_form_components.dart';

Exercise _cardio(String id, String name, String mode) => Exercise(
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

void main() {
  testWidgets('计划编辑有氧动作：显示目标时长/距离，不出现组数/次数/休息', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var rope = PlanExercise(
      exerciseId: 'Rope_Jumping',
      exercise: _cardio('Rope_Jumping', '跳绳', 'duration'),
      targetSets: 3,
      targetReps: 12,
      targetDurationMinutes: 20,
      order: 0,
    );
    var run = PlanExercise(
      exerciseId: 'outdoor_running',
      exercise: _cardio('outdoor_running', '户外跑步', 'distance'),
      targetSets: 3,
      targetReps: 12,
      targetDistanceMeters: 3000,
      order: 1,
    );

    Future<void> pumpItems() async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) {
                  return Column(
                    children: [
                      buildPlanFormExerciseSetItem(
                        context,
                        key: const ValueKey('rope'),
                        index: 0,
                        planExercise: rope,
                        theme: amberGoldTheme,
                        defaultRestSeconds: 60,
                        onSetsChanged: (_) {},
                        onRepsChanged: (_) {},
                        onCardioDurationChanged: (minutes) {
                          setState(
                            () => rope = rope.copyWith(
                              targetDurationMinutes: minutes,
                            ),
                          );
                        },
                        onCardioDistanceChanged: (_) {},
                        onRestPressed: () {},
                        onRestReset: () {},
                        onRemove: () {},
                      ),
                      buildPlanFormExerciseSetItem(
                        context,
                        key: const ValueKey('run'),
                        index: 1,
                        planExercise: run,
                        theme: amberGoldTheme,
                        defaultRestSeconds: 60,
                        onSetsChanged: (_) {},
                        onRepsChanged: (_) {},
                        onCardioDurationChanged: (_) {},
                        onCardioDistanceChanged: (meters) {
                          setState(
                            () => run = run.copyWith(
                              targetDistanceMeters: meters,
                            ),
                          );
                        },
                        onRestPressed: () {},
                        onRestReset: () {},
                        onRemove: () {},
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await pumpItems();
    expect(find.text('目标时长'), findsOneWidget);
    expect(
      find.byKey(const Key('pf-exercise-duration-value-Rope_Jumping')),
      findsOneWidget,
    );
    expect(find.text('20分钟'), findsOneWidget);
    expect(
      find.byKey(const Key('pf-exercise-reps-value-Rope_Jumping')),
      findsNothing,
    );
    expect(find.byTooltip('增加一组'), findsNothing);
    expect(find.text('每组次数'), findsNothing);
    // 第二个（距离型）：目标距离，不显示任何组/次数控件。
    expect(find.text('目标距离'), findsOneWidget);
    expect(
      find.byKey(const Key('pf-exercise-distance-value-outdoor_running')),
      findsOneWidget,
    );
    expect(find.text('3.0 公里'), findsOneWidget);
    expect(
      find.byKey(const Key('pf-exercise-reps-value-outdoor_running')),
      findsNothing,
    );
    // 有氧没有休息入口。
    expect(
      find.byKey(const Key('pf-exercise-rest-Rope_Jumping')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('pf-exercise-rest-outdoor_running')),
      findsNothing,
    );

    // 时长 +1 分钟。
    await tester.tap(
      find.byKey(const Key('pf-exercise-duration-increase-Rope_Jumping')),
    );
    await tester.pump();
    expect(rope.targetDurationMinutes, 21);
    expect(find.text('21分钟'), findsOneWidget);
    // 距离 +100 米。
    await tester.tap(
      find.byKey(const Key('pf-exercise-distance-increase-outdoor_running')),
    );
    await tester.pump();
    expect(run.targetDistanceMeters, 3100);
    expect(find.text('3.1 公里'), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('pf-exercise-distance-decrease-outdoor_running')),
    );
    await tester.pump();
    expect(run.targetDistanceMeters, 3000);
  });
}
