import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workout_timer/core/service_locator.dart';
import 'package:workout_timer/models/weekly_plan_import.dart';
import 'package:workout_timer/models/exercise.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/models/workout_plan.dart';
import 'package:workout_timer/providers/plan_provider.dart';
import 'package:workout_timer/services/exercise_matcher_service.dart';
import 'package:workout_timer/services/exercise_service.dart';
import 'package:workout_timer/services/plan_repository.dart';
import 'package:workout_timer/services/plan_text_parser.dart';

/// 老大原文的端到端回归：文字 → 动作匹配 → 每周计划，排期必须落在各自的星期。
const String _ownerText = '''周一：上肢推 + 核心
标准俯卧撑： 4 组｜组间休 2分钟
窄距俯卧撑： 3 组 × 12 次｜组间休 1.5分钟
平板支撑：3 组 × 60 秒｜组间休 60 秒
死虫式：3 组 × 15 次/侧｜组间休 60 秒
周二：休息日
周三：背部 + 二头 + 核心
引体向上： 5 组｜组间休 2分钟
仰卧划船 ： 4 组 × 12 次｜组间休 2 分钟
引体向上离心下放： 3 组 × 4 次｜组间休 2分钟
死虫式： 3 组 × 每侧 12 次｜组间休 60 秒
周四：下肢训练日
标准深蹲： 4 组 × 20 次｜组间休 60秒
保加利亚分腿蹲： 3 组 × 12 次/侧｜组间休 60 秒
单腿臀桥： 3 组 × 15 次/侧｜组间休 60 秒
行进弓步： 3 组 × 12 次/侧｜组间休 90 秒
周五：完全休息日
周六：跑步与心肺耐力日
3 公里稳跑''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    ServiceLocator.setup();
    await ExerciseService.loadExercises();
  });

  test('原文全链路：周一/三/四/六各自排期，动作、秒数、休息、有氧目标都对', () async {
    final json = parsePlanInputToJson(_ownerText);
    expect(json, isNotNull);
    final parsed = WeeklyPlanImport.fromJson(json!);
    expect(parsed.days.map((d) => d.dayOfWeek), [1, 3, 4, 6]);
    expect(parsed.days.map((d) => d.exercises.length), [4, 4, 4, 1]);

    final matcher = ExerciseMatcherService(
      exercises: ExerciseService.exercises,
    );
    // 真机保存流程里自动匹配的 _matchResults 不会进 _manualSelections；
    // 这里必须传空手动选择，才能覆盖「保存时用当前库重新匹配」的真实路径。
    final manual = <String, Exercise>{};
    final matchedIds = <String, List<String>>{};
    for (final day in parsed.days) {
      final ids = <String>[];
      for (final entry in day.exercises) {
        final result = await matcher.matchExercise(entry.exerciseName);
        expect(result.isSuccess, isTrue, reason: '没匹配到 ${entry.exerciseName}');
        final exercise = result.exercise;
        if (exercise == null) {
          fail('没匹配到 ${entry.exerciseName}');
        }
        ids.add(exercise.id);
      }
      matchedIds['${day.dayOfWeek}'] = ids;
    }

    expect(matchedIds['1'], [
      'Pushups',
      'Push-Ups_-_Close_Triceps_Position',
      'Plank',
      'Dead_Bug',
    ]);
    expect(matchedIds['3'], [
      'Pullups',
      'Inverted_Row',
      'negative_pull_up',
      'Dead_Bug',
    ]);
    expect(matchedIds['4'], [
      'Bodyweight_Squat',
      'bulgarian_split_squat',
      'Single_Leg_Glute_Bridge',
      'Bodyweight_Walking_Lunge',
    ]);
    expect(matchedIds['6'], ['outdoor_running']);

    final repo = _CapturingRepository();
    final provider = PlanProvider(repository: repo);
    await provider.importWeeklyPlanWithMatches(
      parsed,
      DateTime(2026, 12, 21),
      manual,
      repeatWeekly: true,
    );

    expect(repo.dates, [
      DateTime(2026, 12, 21),
      DateTime(2026, 12, 23),
      DateTime(2026, 12, 24),
      DateTime(2026, 12, 26),
    ]);
    expect(repo.plans.map((p) => p.repeatWeekday), [1, 3, 4, 6]);
    expect(repo.plans.map((p) => p.exercises.length), [4, 4, 4, 1]);

    final mon = repo.plans[0].exercises;
    expect(mon[0].customRestSeconds, 120);
    expect(mon[0].targetSets, 4);
    expect(mon[1].customRestSeconds, 90);
    expect(mon[1].targetReps, 12);
    expect(mon[2].targetSecondsPerSet, 60);
    expect(mon[2].targetReps, 1);
    expect(mon[2].customRestSeconds, 60);
    expect(mon[3].targetReps, 15);
    expect(mon[3].customRestSeconds, 60);

    final wed = repo.plans[1].exercises;
    expect(wed[0].customRestSeconds, 120);
    expect(wed[1].targetSets, 4);
    expect(wed[2].targetReps, 4);
    expect(wed[3].targetReps, 12);
    expect(wed[3].customRestSeconds, 60);

    final thu = repo.plans[2].exercises;
    expect(thu.every((e) => e.exercise != null), isTrue);
    expect(thu[0].targetReps, 20);
    expect(thu[0].customRestSeconds, 60);
    expect(thu[1].targetReps, 12);
    expect(thu[2].targetReps, 15);
    expect(thu[3].customRestSeconds, 90);

    final sat = repo.plans[3].exercises.single;
    expect(sat.exercise?.isCardio, isTrue);
    expect(sat.targetDistanceMeters, 3000);
    expect(sat.isDistanceCardio, isTrue);
    expect(
      repo.plans[0].targetMuscles,
      containsAll([PrimaryMuscleGroup.chest, PrimaryMuscleGroup.core]),
    );
    expect(repo.plans[2].targetMuscles, [PrimaryMuscleGroup.legs]);

    // 日历排期：周一、周三、周四、周六各一份，不是全压在周一。
    expect(provider.getPlansForDate(DateTime(2026, 12, 21)), hasLength(1));
    expect(provider.getPlansForDate(DateTime(2026, 12, 22)), isEmpty);
    expect(provider.getPlansForDate(DateTime(2026, 12, 23)), hasLength(1));
    expect(provider.getPlansForDate(DateTime(2026, 12, 24)), hasLength(1));
    expect(provider.getPlansForDate(DateTime(2026, 12, 25)), isEmpty);
    expect(provider.getPlansForDate(DateTime(2026, 12, 26)), hasLength(1));
    // 周四 20 次深蹲在周四那份计划里。
    expect(
      provider
          .getPlansForDate(DateTime(2026, 12, 24))
          .single
          .exercises
          .first
          .targetReps,
      20,
    );
    // 下一周也按各自星期重复。
    expect(provider.getPlansForDate(DateTime(2026, 12, 30)), hasLength(1));
  });

  test('AI 常见写法：全角符号/空白/括注仍能匹配，部位推断补下肢和臀腿', () async {
    final matcher = ExerciseMatcherService(
      exercises: ExerciseService.exercises,
    );
    const cases = {
      '标准俯卧撑（自重）': 'Pushups',
      '　标准深蹲　': 'Bodyweight_Squat',
      '保加利亚分腿蹲(自重)': 'bulgarian_split_squat',
      '单腿臀桥（徒手）': 'Single_Leg_Glute_Bridge',
      '行进弓步［自重］': 'Bodyweight_Walking_Lunge',
      '标准深蹲（自重深蹲）': 'Bodyweight_Squat',
      '标准深蹲 - 自重': 'Bodyweight_Squat',
      '标准深蹲—自重深蹲': 'Bodyweight_Squat',
      '标准深蹲 / 自重深蹲': 'Bodyweight_Squat',
      '徒手标准深蹲': 'Bodyweight_Squat',
      '标准自重深蹲': 'Bodyweight_Squat',
      '**标准深蹲**': 'Bodyweight_Squat',
      '深蹲（标准）': 'Bodyweight_Squat',
      '标准\u200B深蹲': 'Bodyweight_Squat',
      '标准俯卧撑（普通）': 'Pushups',
      '普通俯卧撑': 'Pushups',
      '基础俯卧撑': 'Pushups',
      '标准俯卧撑/俯卧撑': 'Pushups',
      '标准俯卧撑 - 自重': 'Pushups',
      '**标准俯卧撑**': 'Pushups',
    };
    for (final entry in cases.entries) {
      final result = await matcher.matchExercise(entry.key);
      expect(result.isSuccess, isTrue, reason: entry.key);
      expect(result.exercise!.id, entry.value, reason: entry.key);
    }
    expect(inferPrimaryMusclesFromText('周四：下肢训练日'), [PrimaryMuscleGroup.legs]);
    expect(inferPrimaryMusclesFromText('臀腿日'), [PrimaryMuscleGroup.legs]);
    final parsed = WeeklyPlanImport.fromJson(parsePlanInputToJson(_ownerText)!);
    final thu = parsed.days.firstWhere((d) => d.dayOfWeek == 4);
    expect(thu.targetMuscles, contains('legs'));
  });

  test('已导入老计划重新匹配无详情动作：补详情/主部位并持久化，原组次数不变', () async {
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
    // 修复前老数据：部位和动作详情都空，但动作名本身仍可推断出下肢。
    expect(broken.effectiveTargetMuscles, [PrimaryMuscleGroup.legs]);
    final repo = _CapturingRepository()..existing = [broken];
    final provider = PlanProvider(repository: repo);
    await provider.loadPlans();
    final outcome = await provider.rematchUnmatchedExercises('broken-plan');
    expect(outcome, isNotNull);
    expect(outcome!.matchedCount, 4);
    expect(outcome.remainingUnmatched, 0);
    final updated = outcome.plan;
    expect(updated.targetMuscles, [PrimaryMuscleGroup.legs]);
    expect(updated.exercises.map((e) => e.exerciseId), [
      'Bodyweight_Squat',
      'bulgarian_split_squat',
      'Single_Leg_Glute_Bridge',
      'Bodyweight_Walking_Lunge',
    ]);
    expect(
      updated.exercises.every(
        (e) => e.exercise?.primaryMuscle == PrimaryMuscleGroup.legs,
      ),
      isTrue,
    );
    expect(updated.exercises.map((e) => e.targetReps), [20, 24, 30, 24]);
    expect(
      updated.exercises.map((e) => e.exercise?.imageUrl),
      everyElement(isNotEmpty),
    );
    expect(repo.updated.single.exercises.first.exercise, isNotNull);
  });

  test('弹层持有的计划不在 provider 列表时，fallbackPlan 仍能重新匹配并同步列表', () async {
    final stale = WorkoutPlan(
      id: 'stale-plan',
      name: '上肢计划',
      targetMuscles: const [],
      createdAt: DateTime(2026, 12, 21),
      exercises: const [
        PlanExercise(
          exerciseId: 'unmatched_push',
          unmatchedName: '标准俯卧撑',
          targetSets: 4,
          targetReps: 20,
          order: 0,
        ),
      ],
    );
    final repo = _CapturingRepository();
    final provider = PlanProvider(repository: repo);
    final outcome = await provider.rematchUnmatchedExercises(
      'stale-plan',
      fallbackPlan: stale,
    );
    expect(outcome, isNotNull);
    expect(outcome!.matchedCount, 1);
    expect(outcome.plan.exercises.single.exerciseId, 'Pushups');
    expect(outcome.plan.targetMuscles, [PrimaryMuscleGroup.chest]);
    expect(provider.plans.single.exercises.single.exercise, isNotNull);
    expect(repo.updated.single.targetMuscles, [PrimaryMuscleGroup.chest]);
  });
}

class _CapturingRepository extends PlanRepository {
  List<WorkoutPlan> plans = [];
  List<DateTime> dates = [];
  List<WorkoutPlan> existing = [];
  List<WorkoutPlan> updated = [];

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
    updated.add(plan);
  }

  @override
  Future<List<String>> batchCreatePlansWithCalendar(
    List<WorkoutPlan> plans,
    List<DateTime> dates, {
    int repeatWeeks = 1,
  }) async {
    this.plans = plans;
    this.dates = dates;
    return plans.map((p) => p.id).toList();
  }
}
