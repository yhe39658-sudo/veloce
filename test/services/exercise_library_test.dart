import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/models/exercise.dart';
import 'package:workout_timer/models/muscle_group.dart';
import 'package:workout_timer/services/exercise_service.dart';

Map<String, dynamic> _readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

List<dynamic> _readList(String path) =>
    jsonDecode(File(path).readAsStringSync()) as List<dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('常用动作库（精选 150 条）', () {
    late List<dynamic> exercises;
    late Map<String, dynamic> namesZh;
    late Map<String, dynamic> stepsZh;

    setUpAll(() {
      exercises = _readList('assets/data/exercises.json');
      namesZh = _readJson('assets/data/exercise_translations.json');
      stepsZh = _readJson('assets/data/instruction_translations.json');
    });

    test('8 大类都有，总数与分类数量为预期的 150 条', () {
      expect(exercises, hasLength(150));
      final counts = <String, int>{};
      for (final raw in exercises) {
        final e = raw as Map<String, dynamic>;
        final category = e['primaryCategory'] as String;
        counts[category] = (counts[category] ?? 0) + 1;
      }
      expect(counts, {
        'chest': 19,
        'back': 17,
        'shoulders': 16,
        'arms': 20,
        'legs': 38,
        'core': 21,
        'cardio': 15,
        'other': 4,
      });
      expect(counts.keys.toSet(), hasLength(8));
    });

    test('中文名 100% 覆盖（包含原来缺的 Plank 等）', () {
      expect(namesZh, hasLength(150));
      for (final raw in exercises) {
        final name = (raw as Map<String, dynamic>)['name'] as String;
        expect(namesZh[name], isA<String>(), reason: '$name 缺中文名');
        expect((namesZh[name] as String).trim(), isNotEmpty, reason: name);
      }
      expect(namesZh['Plank'], '平板支撑');
    });

    test('中文训练指导 100% 覆盖，且每条与英文步骤一一对应', () {
      expect(stepsZh, hasLength(150));
      var totalSteps = 0;
      for (final raw in exercises) {
        final e = raw as Map<String, dynamic>;
        final name = e['name'] as String;
        final en = (e['instructions'] as List<dynamic>).cast<String>();
        final zh = stepsZh[name];
        expect(zh, isA<List<dynamic>>(), reason: '$name 缺中文指导');
        final zhList = (zh as List<dynamic>).cast<String>();
        expect(zhList.length, en.length, reason: '$name 中文步骤数与英文不一致');
        for (final step in zhList) {
          expect(step.trim(), isNotEmpty, reason: name);
          expect(
            RegExp(r'^[\x20-\x7E]+$').hasMatch(step),
            isFalse,
            reason: '$name 的中文步骤看起来仍是英文',
          );
        }
        totalSteps += en.length;
      }
      expect(totalSteps, greaterThan(300));
    });

    test('物种标签、五类器械、五类动作模式字段合法', () {
      const equipment = {
        'bodyweight',
        'dumbbell',
        'barbell',
        'machine',
        'cable',
      };
      const patterns = {'push', 'pull', 'squat', 'hinge', 'core'};
      const tags = {
        'strength',
        'stretch',
        'plyometrics',
        'weightlifting',
        'strongman',
        'cardio',
      };
      for (final raw in exercises) {
        final e = raw as Map<String, dynamic>;
        expect(equipment, contains(e['equipmentType']), reason: e['id']);
        final pattern = e['movementPattern'];
        if (pattern != null) {
          expect(patterns, contains(pattern), reason: e['id']);
        }
        final tagList = (e['tags'] as List<dynamic>).cast<String>();
        expect(tagList, isNotEmpty, reason: e['id']);
        expect(tags.containsAll(tagList), isTrue, reason: e['id']);
        expect(['beginner', 'intermediate', 'expert'], contains(e['level']));
        expect(e.containsKey('category'), isTrue);
      }
    });

    test('有氧补了常见项目；腿臀拉伸等标签保留', () {
      final byId = {
        for (final raw in exercises)
          (raw as Map<String, dynamic>)['id'] as String: raw,
      };
      for (final id in [
        'outdoor_running',
        'brisk_walking',
        'outdoor_cycling',
        'swimming',
        'stair_climbing',
        'aerobics',
        'jumping_jacks',
        'high_knees',
        'mountain_climbers',
        'burpees',
        'Rope_Jumping',
        'Rowing_Stationary',
      ]) {
        expect(byId[id], isNotNull, reason: '$id 缺失');
        expect(byId[id]!['primaryCategory'], 'cardio', reason: id);
      }
      expect(namesZh['Outdoor Running'], '户外跑步');
      expect(namesZh['Brisk Walking'], '快走');
      expect(namesZh['Swimming'], '游泳');
      expect(namesZh['Burpees'], '波比跳');
      expect(byId['90_90_Hamstring']!['tags'], contains('stretch'));
      expect(byId['Plyo_Push-up']!['tags'], contains('plyometrics'));
      expect(byId['Sumo_Deadlift']!['tags'], contains('weightlifting'));
      expect(byId['Farmers_Walk']!['tags'], contains('strongman'));
      expect(byId['Chin_To_Chest_Stretch']!['primaryCategory'], 'other');
      expect(byId['Side_Neck_Stretch']!['primaryCategory'], 'other');
    });

    test('Exercise.fromJson 读取新大类/模式/标签/中文指导', () {
      final raw = exercises.first as Map<String, dynamic>;
      final name = raw['name'] as String;
      final e = Exercise.fromJson({
        ...raw,
        'nameZh': namesZh[name],
        'instructionsZh': stepsZh[name],
      });
      expect(e.primaryMuscle, PrimaryMuscleGroup.chest);
      expect(e.nameZh, isNotNull);
      expect(e.instructionsZh, hasLength(e.instructions.length));
      expect(e.tags, contains('strength'));
    });

    test('ExerciseService 实际加载后：150 条、类别/指导均可用', () async {
      await ExerciseService.loadExercises();
      expect(ExerciseService.exercises, hasLength(150));
      expect(
        ExerciseService.exercises.every((e) => e.instructions.isNotEmpty),
        isTrue,
      );
      expect(
        ExerciseService.exercises.every(
          (e) =>
              e.instructionsZh.isNotEmpty &&
              e.instructionsZh.length == e.instructions.length,
        ),
        isTrue,
      );
      expect(
        ExerciseService.exercises
            .where((e) => e.primaryMuscle == PrimaryMuscleGroup.cardio)
            .length,
        15,
      );
      expect(
        ExerciseService.exercises
            .where((e) => e.primaryMuscle == PrimaryMuscleGroup.other)
            .length,
        4,
      );
      // 旧计划/旧记录引用的动作仍能解析（不在选择器展示，但保留兼容）。
      expect(ExerciseService.exercises.every((e) => e.isCurated), isTrue);
      expect(ExerciseService.allExercises, hasLength(885));
      final legacyLeg = ExerciseService.allExercises.firstWhere(
        (e) => e.id == '3_4_Sit-Up',
      );
      expect(legacyLeg.isCurated, isFalse);
      expect(legacyLeg.nameZh, isNotNull);
    });

    test('扩库后包含老大计划里搜不到的 6 个动作，图片来自 free-exercise-db', () {
      expect(exercises, hasLength(150));
      final ids = <String>[];
      final zhNames = <String>[];
      for (final raw in exercises) {
        final e = raw as Map<String, dynamic>;
        ids.add(e['id'] as String);
        zhNames.add(namesZh[e['name']] as String);
      }
      expect(ids.toSet(), hasLength(150));
      expect(
        zhNames,
        containsAll(['保加利亚分腿蹲', '仰卧划船', '窄距俯卧撑', '引体向上离心下放', '单腿臀桥', '行进弓步']),
      );
      for (final id in [
        'bulgarian_split_squat',
        'Inverted_Row',
        'Push-Ups_-_Close_Triceps_Position',
        'negative_pull_up',
        'Single_Leg_Glute_Bridge',
        'Bodyweight_Walking_Lunge',
      ]) {
        final e =
            exercises.firstWhere(
                  (raw) => (raw as Map<String, dynamic>)['id'] == id,
                )
                as Map<String, dynamic>;
        expect((e['images'] as List), isNotEmpty, reason: id);
        expect((e['images'][0] as String).endsWith('.jpg'), isTrue, reason: id);
      }
    });
  });
}
