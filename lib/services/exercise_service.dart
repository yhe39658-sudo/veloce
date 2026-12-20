import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../models/exercise.dart';

/// 动作数据服务 - 从 free-exercise-db 加载数据
///
/// 数据来源: https://gitee.com/kaiji1126/free-exercise-db (镜像)
/// 原始仓库: https://github.com/yuhonas/free-exercise-db (Public Domain)
/// 图片URL格式: https://gitee.com/kaiji1126/free-exercise-db/raw/main/exercises/{imagePath}
class ExerciseService {
  static const String _exerciseDbAsset = 'assets/data/exercises.json';
  static const String _translationsAsset =
      'assets/data/exercise_translations.json';
  static const String _legacyExerciseDbAsset =
      'assets/data/exercises_legacy.json';
  static const String _legacyTranslationsAsset =
      'assets/data/exercise_translations_legacy.json';
  static const String _instructionTranslationsAsset =
      'assets/data/instruction_translations.json';

  static List<Exercise> _exercises = [];
  static List<Exercise> _allExercises = [];
  static Map<String, String> _translations = {}; // 英文名 -> 中文名
  static Map<String, List<String>> _instructionTranslations = {};
  static bool _isLoaded = false;
  static String? _error;

  /// 获取精选常用动作（动作选择器/AI 匹配只使用这 100 条）。
  static List<Exercise> get exercises => _exercises;

  /// 全部动作：100 条常用 + 783 条旧库备用（仅供旧计划/旧记录按 ID 解析）。
  static List<Exercise> get allExercises =>
      _allExercises.isEmpty ? _exercises : _allExercises;

  /// 是否已加载
  static bool get isLoaded => _isLoaded;

  /// 获取错误信息
  static String? get error => _error;

  /// 从 assets 加载动作数据
  static Future<void> loadExercises() async {
    if (_isLoaded && _exercises.isNotEmpty) {
      return;
    }

    try {
      // 加载中文翻译
      await _loadTranslations();
      await _loadInstructionTranslations();

      // 加载动作数据：常用 100 条 + 只用于旧计划/旧记录解析的旧库。
      _exercises = await _parseExercises(
        _exerciseDbAsset,
        includeInstructionTranslations: true,
      );
      final legacy = await _parseExercises(
        _legacyExerciseDbAsset,
        includeInstructionTranslations: false,
      );
      _allExercises = [..._exercises, ...legacy];

      _isLoaded = true;
      _error = null;

      debugPrint(
        'ExerciseService: Loaded ${_exercises.length} curated exercises (+${legacy.length} legacy for old plans/records) with ${_translations.length} translations',
      );
    } catch (e, stackTrace) {
      _isLoaded = false;
      _error = e.toString();
      debugPrint('ExerciseService: Error loading exercises: $e');
      debugPrint('StackTrace: $stackTrace');
      rethrow;
    }
  }

  static Future<List<Exercise>> _parseExercises(
    String asset, {
    required bool includeInstructionTranslations,
  }) async {
    final jsonString = await rootBundle.loadString(asset);
    final data = json.decode(jsonString) as List<dynamic>;
    return data.map((item) {
      final exerciseJson = Map<String, dynamic>.from(item as Map);
      final name = exerciseJson['name'] as String? ?? '';
      final nameZh = _translations[name];
      if (nameZh != null) {
        exerciseJson['nameZh'] = nameZh;
      }
      if (includeInstructionTranslations) {
        final stepsZh = _instructionTranslations[name];
        if (stepsZh != null) {
          exerciseJson['instructionsZh'] = stepsZh;
        }
      }
      return Exercise.fromJson(exerciseJson);
    }).toList();
  }

  /// 加载中文训练指导（按英文动作名索引，和训练动作逐一对应）。
  /// 统一术语表在 assets/data/exercise_vocabulary.txt。
  static Future<void> _loadInstructionTranslations() async {
    try {
      final String jsonString = await rootBundle.loadString(
        _instructionTranslationsAsset,
      );
      final Map<String, dynamic> data =
          json.decode(jsonString) as Map<String, dynamic>;
      _instructionTranslations = {};
      data.forEach((key, value) {
        if (value is List) {
          final steps = value.whereType<String>().toList();
          if (steps.isNotEmpty) _instructionTranslations[key] = steps;
        }
      });
      debugPrint(
        'ExerciseService: Loaded ${_instructionTranslations.length} instruction translations',
      );
    } catch (e) {
      debugPrint('ExerciseService: No instruction translations loaded: $e');
      _instructionTranslations = {};
    }
  }

  /// 加载中文翻译
  static Future<void> _loadTranslations() async {
    try {
      final String jsonString = await rootBundle.loadString(_translationsAsset);
      final Map<String, dynamic> data =
          json.decode(jsonString) as Map<String, dynamic>;
      _translations = data.map((key, value) => MapEntry(key, value as String));
      try {
        final legacyString = await rootBundle.loadString(
          _legacyTranslationsAsset,
        );
        final legacyData = json.decode(legacyString) as Map<String, dynamic>;
        legacyData.forEach((key, value) {
          // 精选库的中文名优先；旧库翻译只是兜底。
          _translations.putIfAbsent(key, () => value as String);
        });
      } catch (e) {
        debugPrint('ExerciseService: No legacy translations loaded: $e');
      }
      debugPrint(
        'ExerciseService: Loaded ${_translations.length} translations',
      );
    } catch (e) {
      debugPrint(
        'ExerciseService: No translations file found, using English names',
      );
      _translations = {};
    }
  }
}
