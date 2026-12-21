import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/models/weekly_plan_import.dart';
import 'package:workout_timer/services/plan_text_parser.dart';

/// AI 导入既收 JSON，也收直接输入的文字计划；有 JSON 时优先直通。
void main() {
  const sampleJson = '''
{
  "name": "JSON 计划",
  "days": [
    {"dayOfWeek": 1, "targetMuscles": ["chest"], "exercises": [
      {"exerciseName": "Barbell Bench Press", "targetSets": 4, "targetReps": 8}
    ]}
  ]
}
''';

  group('parsePlanInputToJson — JSON 优先', () {
    test('本来就是 JSON：直接返回同一份 days 结构', () {
      final result = parsePlanInputToJson(sampleJson);
      expect(result, isNotNull);
      expect(result!['name'], 'JSON 计划');
      expect((result['days'] as List).length, 1);
    });

    test('说明文字里夹 ```json 代码块：照样提取 JSON', () {
      final result = parsePlanInputToJson(
        '下面是计划：\n```json\n$sampleJson\n```\n加油！',
      );
      expect(result, isNotNull);
      expect(result!['name'], 'JSON 计划');
    });

    test('解析结果能被 WeeklyPlanImport 消费并保留 targetReps', () {
      final parsed = WeeklyPlanImport.fromJson(
        parsePlanInputToJson(sampleJson)!,
      );
      expect(parsed.days.single.exercises.single.targetReps, 8);
    });
  });

  group('文字计划 → JSON', () {
    test('老大原文：逐天拆开、组间休息/平板秒数/有氧距离/休息日均正确', () {
      const ownerText = '''周一：上肢推 + 核心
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
      final result = parsePlanTextToWeeklyJson(ownerText);
      expect(result, isNotNull);
      final days = result!['days'] as List<dynamic>;
      expect(days.map((d) => d['dayOfWeek']), [1, 3, 4, 6]);
      expect((result['name'] as String).isNotEmpty, isTrue);

      final monday = days[0] as Map<String, dynamic>;
      final monExercises = monday['exercises'] as List<dynamic>;
      expect(monExercises[0], containsPair('exerciseName', '标准俯卧撑'));
      expect(monExercises[0], containsPair('targetSets', 4));
      expect(monExercises[0], containsPair('customRestSeconds', 120));
      expect(monExercises[1], containsPair('targetSets', 3));
      expect(monExercises[1], containsPair('targetReps', 12));
      expect(monExercises[1], containsPair('customRestSeconds', 90));
      expect(monExercises[2], containsPair('targetSets', 3));
      expect(monExercises[2], containsPair('targetSecondsPerSet', 60));
      expect(monExercises[2], containsPair('customRestSeconds', 60));
      expect(monExercises[3], containsPair('targetReps', 15));
      expect(monExercises[3], containsPair('customRestSeconds', 60));

      final wednesday = days[1] as Map<String, dynamic>;
      final wedExercises = wednesday['exercises'] as List<dynamic>;
      expect(wedExercises[0], containsPair('targetSets', 5));
      expect(wedExercises[0], containsPair('customRestSeconds', 120));
      expect(wedExercises[1], containsPair('targetSets', 4));
      expect(wedExercises[1], containsPair('targetReps', 12));
      expect(wedExercises[1], containsPair('customRestSeconds', 120));
      expect(wedExercises[2], containsPair('targetReps', 4));
      expect(wedExercises[2], containsPair('customRestSeconds', 120));
      expect(wedExercises[3], containsPair('targetReps', 12));
      expect(wedExercises[3], containsPair('customRestSeconds', 60));

      final thursday = days[2] as Map<String, dynamic>;
      final thuExercises = thursday['exercises'] as List<dynamic>;
      expect(thuExercises[0], containsPair('targetReps', 20));
      expect(thuExercises[0], containsPair('customRestSeconds', 60));
      expect(thuExercises[1], containsPair('targetSets', 3));
      expect(thuExercises[1], containsPair('targetReps', 12));
      expect(thuExercises[2], containsPair('targetReps', 15));
      expect(thuExercises[3], containsPair('customRestSeconds', 90));
      expect((thuExercises[1] as Map)['targetSecondsPerSet'], isNull);

      final saturday = days[3] as Map<String, dynamic>;
      expect(saturday['targetMuscles'], contains('cardio'));
      final satExercises = saturday['exercises'] as List<dynamic>;
      expect(satExercises, hasLength(1));
      expect(satExercises[0], containsPair('exerciseName', 'Outdoor Running'));
      expect(satExercises[0], containsPair('targetDistanceMeters', 3000.0));
      expect((satExercises[0] as Map).containsKey('targetSets'), isFalse);

      final parsed = WeeklyPlanImport.fromJson(result);
      expect(parsed.days.map((d) => d.dayOfWeek), [1, 3, 4, 6]);
      expect(parsed.days[0].exercises[0].customRestSeconds, 120);
      expect(parsed.days[0].exercises[2].targetSecondsPerSet, 60);
      expect(parsed.days[3].exercises[0].targetDistanceMeters, 3000);
      // 周二、周五是休息日：没有生成训练日。
      expect(parsed.days.map((d) => d.dayOfWeek), isNot(contains(2)));
      expect(parsed.days.map((d) => d.dayOfWeek), isNot(contains(5)));
    });

    test('中文周计划：周几、动作、组数×次数、休息日、计划名都能识别', () {
      const text = '''
一周三分化训练计划

周一：胸 + 三头
- 杠铃卧推 4组×10次
- 上斜哑铃卧推 3组×12次

周二：休息

### 周三：背
1. 引体向上 4组×8次
2. 杠铃划船 4组x10次

周五：腿
- 深蹲：5组，每组8次
- 腿举 4×12
''';
      final result = parsePlanTextToWeeklyJson(text);
      expect(result, isNotNull);
      expect(result!['name'], '一周三分化训练计划');
      final days = result['days'] as List<dynamic>;
      expect(days.map((d) => d['dayOfWeek']), [1, 3, 5]);

      final monday = days[0] as Map<String, dynamic>;
      expect(monday['targetMuscles'], containsAll(['chest', 'arms']));
      final mondayExercises = monday['exercises'] as List<dynamic>;
      expect(mondayExercises, hasLength(2));
      expect(mondayExercises[0], {
        'exerciseName': '杠铃卧推',
        'targetSets': 4,
        'targetReps': 10,
      });
      expect(mondayExercises[1]['exerciseName'], '上斜哑铃卧推');
      expect(mondayExercises[1]['targetSets'], 3);
      expect(mondayExercises[1]['targetReps'], 12);

      final wednesday = days[1] as Map<String, dynamic>;
      expect(wednesday['targetMuscles'], contains('back'));
      final wednesdayExercises = wednesday['exercises'] as List<dynamic>;
      expect(wednesdayExercises[0]['exerciseName'], '引体向上');
      expect(wednesdayExercises[0]['targetReps'], 8);
      expect(wednesdayExercises[1]['exerciseName'], '杠铃划船');
      expect(wednesdayExercises[1]['targetSets'], 4);
      expect(wednesdayExercises[1]['targetReps'], 10);

      final friday = days[2] as Map<String, dynamic>;
      final fridayExercises = friday['exercises'] as List<dynamic>;
      expect(fridayExercises[0]['exerciseName'], '深蹲');
      expect(fridayExercises[0]['targetSets'], 5);
      expect(fridayExercises[0]['targetReps'], 8);
      expect(fridayExercises[1]['exerciseName'], '腿举');
      expect(fridayExercises[1]['targetSets'], 4);
      expect(fridayExercises[1]['targetReps'], 12);
    });

    test('英文/混排写法：Day N、sets x reps、NxM', () {
      const text = '''
Upper Lower Split
Day 1 - Chest
Bench Press 4 sets x 10 reps
Incline Dumbbell Press 3 sets of 12 reps
Day 4 - Back
Pull-up 4x8
''';
      final result = parsePlanTextToWeeklyJson(text);
      expect(result, isNotNull);
      expect(result!['name'], 'Upper Lower Split');
      final days = result['days'] as List<dynamic>;
      expect(days.map((d) => d['dayOfWeek']), [1, 4]);
      final first = days.first as Map<String, dynamic>;
      final exercises = first['exercises'] as List<dynamic>;
      expect(exercises[0]['exerciseName'], 'Bench Press');
      expect(exercises[0]['targetSets'], 4);
      expect(exercises[0]['targetReps'], 10);
      expect(exercises[1]['exerciseName'], 'Incline Dumbbell Press');
      expect(exercises[1]['targetReps'], 12);
      expect(
        (days[1] as Map<String, dynamic>)['exercises'][0]['targetReps'],
        8,
      );
    });

    test('识别结果可被 WeeklyPlanImport 正常解析（端到端数据结构）', () {
      final json = parsePlanInputToJson('周一：胸\n卧推 4组×10次\n周三：背\n划船 3组×12次');
      expect(json, isNotNull);
      final parsed = WeeklyPlanImport.fromJson(json!);
      expect(parsed.days, hasLength(2));
      expect(parsed.days.first.exercises.first.targetReps, 10);
      expect(parsed.days.last.dayOfWeek, 3);
      // 输出应是可 JSON 编码的纯 Map/List（“文字转 JSON”）。
      expect(() => jsonEncode(json), returnsNormally);
    });

    test('没有可识别动作的普通文字返回 null', () {
      expect(parsePlanInputToJson('今天天气不错，随便写点东西。'), isNull);
      expect(parsePlanTextToWeeklyJson('周一：休息\n周二：还是休息'), isNull);
    });
  });
}
