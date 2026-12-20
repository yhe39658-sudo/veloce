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
