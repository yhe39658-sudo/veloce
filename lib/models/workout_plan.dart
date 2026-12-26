import 'dart:convert';
import 'exercise.dart';
import 'muscle_group.dart';

/// [PlanExercise.copyWith] 的「未传参」哨兵：区分「不传，保留原值」与「显式传 null，清空覆盖」。
const Object _unsetCustomRestSeconds = Object();

List<int?> _parseTransitionRestList(dynamic raw) {
  if (raw is! List) return const [];
  return raw.map((e) => e == null ? null : (e as num).toInt()).toList();
}

List<int?> _parseTransitionRestString(dynamic raw) {
  if (raw is! String || raw.isEmpty) return const [];
  try {
    return _parseTransitionRestList(jsonDecode(raw));
  } catch (_) {
    return const [];
  }
}

List<int> _parseRepeatWeekdays(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<num>()
      .map((e) => e.toInt())
      .where((d) => d >= 1 && d <= 7)
      .toSet()
      .toList()
    ..sort();
}

List<int> _parseRepeatWeekdaysString(dynamic raw) {
  if (raw is! String || raw.isEmpty) return const [];
  try {
    return _parseRepeatWeekdays(jsonDecode(raw));
  } catch (_) {
    return const [];
  }
}

/// 计划中的动作配置
class PlanExercise {
  final String exerciseId;
  final Exercise? exercise; // 加载时填充
  final int targetSets;
  final int targetReps; // 每组计划次数（训练时按计划显示并自动记下）
  final int? targetSecondsPerSet; // 等长动作每组秒数（如平板支撑 60 秒）；null=按次数
  final int? targetDurationMinutes; // 有氧按时长：目标分钟数（空则默认20分钟）
  final double? targetDistanceMeters; // 有氧按距离：目标米数（空则默认3000米）
  final int? customSets;
  final int? customRestSeconds; // 本动作单次休息秒数；null = 沿用计划默认值
  final int order;
  final String? unmatchedName; // AI导入时未匹配到的动作名称

  const PlanExercise({
    required this.exerciseId,
    this.exercise,
    required this.targetSets,
    this.targetReps = 12,
    this.targetSecondsPerSet,
    this.targetDurationMinutes,
    this.targetDistanceMeters,
    this.customSets,
    this.customRestSeconds,
    required this.order,
    this.unmatchedName,
  });

  bool get isCardio => exercise?.isCardio ?? false;
  bool get isDistanceCardio => exercise?.isDistanceCardio ?? false;

  /// 实际使用的组数（有氧动作没有组数；力量动作优先自定义值）。
  int get effectiveSets => isCardio ? 0 : (customSets ?? targetSets);

  int get effectiveTargetDurationMinutes => targetDurationMinutes ?? 20;
  double get effectiveTargetDistanceMeters => targetDistanceMeters ?? 3000;

  /// 是否单独设置过本动作的休息时长
  bool get hasCustomRest => customRestSeconds != null;

  /// 本动作实际使用的休息秒数：单独设了用自己的，否则沿用计划默认值
  int effectiveRestSeconds(int planDefaultRestSeconds) =>
      customRestSeconds ?? planDefaultRestSeconds;

  /// 获取动作名称
  String get name => exercise?.name ?? unmatchedName ?? '';

  /// 是否有详细动作信息
  bool get hasDetails => exercise != null;

  /// 获取动作英文名
  String get nameEn => exercise?.nameEn ?? '';

  /// 从JSON解析
  factory PlanExercise.fromJson(Map<String, dynamic> json) {
    return PlanExercise(
      exerciseId:
          json['exerciseId'] as String? ?? json['exercise_id'] as String? ?? '',
      targetSets:
          json['targetSets'] as int? ?? json['target_sets'] as int? ?? 3,
      targetReps:
          json['targetReps'] as int? ??
          json['target_reps'] as int? ??
          json['reps'] as int? ??
          12,
      targetSecondsPerSet: (json['targetSecondsPerSet'] as num?)?.toInt(),
      targetDurationMinutes:
          json['targetDurationMinutes'] as int? ??
          json['target_duration_minutes'] as int?,
      targetDistanceMeters:
          (json['targetDistanceMeters'] as num?)?.toDouble() ??
          (json['target_distance_meters'] as num?)?.toDouble(),
      customSets: json['customSets'] as int? ?? json['custom_sets'] as int?,
      customRestSeconds:
          json['customRestSeconds'] as int? ??
          json['custom_rest_seconds'] as int?,
      order: json['order'] as int? ?? json['exercise_order'] as int? ?? 0,
      unmatchedName: json['unmatchedName'] as String?,
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'targetSets': targetSets,
      'targetReps': targetReps,
      'targetSecondsPerSet': targetSecondsPerSet,
      'targetDurationMinutes': targetDurationMinutes,
      'targetDistanceMeters': targetDistanceMeters,
      'customSets': customSets,
      'customRestSeconds': customRestSeconds,
      'order': order,
      'unmatchedName': unmatchedName,
    };
  }

  /// 从数据库Map解析
  factory PlanExercise.fromMap(Map<String, dynamic> map, {Exercise? exercise}) {
    return PlanExercise(
      exerciseId: map['exercise_id'] as String,
      exercise: exercise,
      targetSets: map['target_sets'] as int? ?? 3,
      targetReps: map['target_reps'] as int? ?? 12,
      targetSecondsPerSet: map['target_seconds_per_set'] as int?,
      targetDurationMinutes: map['target_duration_minutes'] as int?,
      targetDistanceMeters: (map['target_distance_meters'] as num?)?.toDouble(),
      customSets: map['custom_sets'] as int?,
      customRestSeconds: map['custom_rest_seconds'] as int?,
      order: map['exercise_order'] as int? ?? 0,
      unmatchedName: map['unmatched_name'] as String?,
    );
  }

  /// 转换为数据库Map（用于plan_exercises表）
  Map<String, dynamic> toMap(String planId) {
    return {
      'plan_id': planId,
      'exercise_id': exerciseId,
      'target_sets': targetSets,
      'target_reps': targetReps,
      'target_seconds_per_set': targetSecondsPerSet,
      'target_duration_minutes': targetDurationMinutes,
      'target_distance_meters': targetDistanceMeters,
      'custom_sets': customSets,
      'custom_rest_seconds': customRestSeconds,
      'exercise_order': order,
      'unmatched_name': unmatchedName,
    };
  }

  /// 复制并修改
  PlanExercise copyWith({
    String? exerciseId,
    Exercise? exercise,
    int? targetSets,
    int? targetReps,
    int? targetSecondsPerSet,
    int? targetDurationMinutes,
    double? targetDistanceMeters,
    int? customSets,
    Object? customRestSeconds = _unsetCustomRestSeconds,
    int? order,
    String? unmatchedName,
  }) {
    return PlanExercise(
      exerciseId: exerciseId ?? this.exerciseId,
      exercise: exercise ?? this.exercise,
      targetSets: targetSets ?? this.targetSets,
      targetReps: targetReps ?? this.targetReps,
      targetSecondsPerSet: targetSecondsPerSet ?? this.targetSecondsPerSet,
      targetDurationMinutes:
          targetDurationMinutes ?? this.targetDurationMinutes,
      targetDistanceMeters: targetDistanceMeters ?? this.targetDistanceMeters,
      customSets: customSets ?? this.customSets,
      customRestSeconds: identical(customRestSeconds, _unsetCustomRestSeconds)
          ? this.customRestSeconds
          : customRestSeconds as int?,
      order: order ?? this.order,
      unmatchedName: unmatchedName ?? this.unmatchedName,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlanExercise &&
        other.exerciseId == exerciseId &&
        other.targetSets == targetSets &&
        other.targetReps == targetReps &&
        other.targetSecondsPerSet == targetSecondsPerSet &&
        other.targetDurationMinutes == targetDurationMinutes &&
        other.targetDistanceMeters == targetDistanceMeters &&
        other.customSets == customSets &&
        other.customRestSeconds == customRestSeconds &&
        other.unmatchedName == unmatchedName &&
        other.order == order;
  }

  @override
  int get hashCode => Object.hash(
    exerciseId,
    targetSets,
    targetReps,
    targetSecondsPerSet,
    targetDurationMinutes,
    targetDistanceMeters,
    customSets,
    customRestSeconds,
    order,
    unmatchedName,
  );

  @override
  String toString() =>
      'PlanExercise(exerciseId: $exerciseId, sets: $effectiveSets, order: $order)';
}

/// 训练计划
class WorkoutPlan {
  final String id;
  final String name;
  final List<PrimaryMuscleGroup> targetMuscles;
  final List<PlanExercise> exercises;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int estimatedDuration; // 分钟
  final int defaultRestSeconds; // 计划默认休息秒数（动作未单独设置时沿用）
  final int? repeatWeekday; // 每周循环的星期几（1=周一..7=周日）；null=只按排期日期
  /// 多选星期同步（如周一、周四都练）；为空时回退到 [repeatWeekday]。
  final List<int> repeatWeekdays;

  /// 动作衔接休息：索引 i 表示动作 i → i+1 的休息秒数；null 用计划默认休息。
  final List<int?> transitionRestSeconds;

  const WorkoutPlan({
    required this.id,
    required this.name,
    required this.targetMuscles,
    required this.exercises,
    required this.createdAt,
    this.updatedAt,
    this.estimatedDuration = 30,
    this.defaultRestSeconds = 60,
    this.repeatWeekday,
    this.repeatWeekdays = const [],
    this.transitionRestSeconds = const [],
  });

  /// 获取总组数
  int get totalSets {
    return exercises.fold(0, (sum, e) => sum + e.effectiveSets);
  }

  /// 获取动作数量
  int get exerciseCount => exercises.length;

  /// 按计划里实际动作的主部位汇总（忽略用户旧的选择记录）。
  ///
  /// 多级兜底：动作主部位 → 动作名/已保存的部位推断 → 计划名推断。
  List<PrimaryMuscleGroup> get effectiveTargetMuscles {
    final muscles = <PrimaryMuscleGroup>{};
    for (final exercise in exercises) {
      final muscle = exercise.exercise?.primaryMuscle;
      if (muscle != null) {
        muscles.add(muscle);
      } else {
        muscles.addAll(inferPrimaryMusclesFromText(exercise.name));
      }
    }
    if (muscles.isEmpty) muscles.addAll(targetMuscles);
    if (muscles.isEmpty) muscles.addAll(inferPrimaryMusclesFromText(name));
    return muscles.toList();
  }

  List<int> get effectiveRepeatWeekdays {
    final single = repeatWeekday;
    final source = repeatWeekdays.isNotEmpty
        ? repeatWeekdays
        : (single == null ? const <int>[] : [single]);
    final valid = source.where((d) => d >= 1 && d <= 7).toSet().toList()
      ..sort();
    return valid;
  }

  /// 某个动作实际使用的休息秒数（动作覆盖优先，否则用计划默认值）
  int restSecondsFor(PlanExercise exercise) =>
      exercise.effectiveRestSeconds(defaultRestSeconds);

  /// 从动作 [fromIndex] 做完切到下一个动作前的休息秒数。
  int transitionRestSecondsFor(int fromIndex) {
    if (fromIndex >= 0 && fromIndex < transitionRestSeconds.length) {
      return transitionRestSeconds[fromIndex] ?? defaultRestSeconds;
    }
    return defaultRestSeconds;
  }

  /// 从JSON解析
  factory WorkoutPlan.fromJson(Map<String, dynamic> json) {
    // 解析目标肌肉部位
    List<PrimaryMuscleGroup> targetMuscles = [];
    if (json['targetMuscles'] != null) {
      final musclesList = json['targetMuscles'] as List<dynamic>;
      targetMuscles = musclesList
          .map((m) => PrimaryMuscleGroupExtension.fromString(m as String))
          .whereType<PrimaryMuscleGroup>()
          .toList();
    }

    // 解析动作列表
    List<PlanExercise> exercises = [];
    if (json['exercises'] != null) {
      final exercisesList = json['exercises'] as List<dynamic>;
      exercises = exercisesList
          .map((e) => PlanExercise.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return WorkoutPlan(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      targetMuscles: targetMuscles,
      exercises: exercises,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      estimatedDuration: json['estimatedDuration'] as int? ?? 30,
      defaultRestSeconds:
          json['defaultRestSeconds'] as int? ??
          json['default_rest_seconds'] as int? ??
          60,
      repeatWeekday:
          json['repeatWeekday'] as int? ?? json['repeat_weekday'] as int?,
      repeatWeekdays: _parseRepeatWeekdays(json['repeatWeekdays']),
      transitionRestSeconds: _parseTransitionRestList(
        json['transitionRestSeconds'],
      ),
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'targetMuscles': targetMuscles.map((m) => m.name).toList(),
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'estimatedDuration': estimatedDuration,
      'defaultRestSeconds': defaultRestSeconds,
      'repeatWeekday': repeatWeekday,
      'repeatWeekdays': repeatWeekdays,
      'transitionRestSeconds': transitionRestSeconds,
    };
  }

  /// 从数据库Map解析
  factory WorkoutPlan.fromMap(
    Map<String, dynamic> map, {
    List<PlanExercise>? exercises,
  }) {
    // 解析目标肌肉部位
    List<PrimaryMuscleGroup> targetMuscles = [];
    if (map['target_muscles'] != null) {
      final decoded = jsonDecode(map['target_muscles'] as String);
      if (decoded is List) {
        targetMuscles = decoded
            .map((m) => PrimaryMuscleGroupExtension.fromString(m as String))
            .whereType<PrimaryMuscleGroup>()
            .toList();
      }
    }

    return WorkoutPlan(
      id: map['id'] as String,
      name: map['name'] as String,
      targetMuscles: targetMuscles,
      exercises: exercises ?? [],
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      estimatedDuration: map['estimated_duration'] as int? ?? 30,
      defaultRestSeconds: map['default_rest_seconds'] as int? ?? 60,
      repeatWeekday: map['repeat_weekday'] as int?,
      repeatWeekdays: _parseRepeatWeekdaysString(map['repeat_weekdays']),
      transitionRestSeconds: _parseTransitionRestString(
        map['transition_rest_seconds'],
      ),
    );
  }

  /// 转换为数据库Map（用于workout_plans表）
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'target_muscles': jsonEncode(targetMuscles.map((m) => m.name).toList()),
      'estimated_duration': estimatedDuration,
      'default_rest_seconds': defaultRestSeconds,
      'repeat_weekday': repeatWeekday,
      'repeat_weekdays': repeatWeekdays.isEmpty
          ? null
          : jsonEncode(repeatWeekdays),
      'transition_rest_seconds': jsonEncode(transitionRestSeconds),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// 复制并修改
  WorkoutPlan copyWith({
    String? id,
    String? name,
    List<PrimaryMuscleGroup>? targetMuscles,
    List<PlanExercise>? exercises,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? estimatedDuration,
    int? defaultRestSeconds,
    int? repeatWeekday,
    List<int>? repeatWeekdays,
    List<int?>? transitionRestSeconds,
  }) {
    return WorkoutPlan(
      id: id ?? this.id,
      name: name ?? this.name,
      targetMuscles: targetMuscles ?? this.targetMuscles,
      exercises: exercises ?? this.exercises,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      defaultRestSeconds: defaultRestSeconds ?? this.defaultRestSeconds,
      repeatWeekday: repeatWeekday ?? this.repeatWeekday,
      repeatWeekdays: repeatWeekdays ?? this.repeatWeekdays,
      transitionRestSeconds:
          transitionRestSeconds ?? this.transitionRestSeconds,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorkoutPlan && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'WorkoutPlan(id: $id, name: $name, exercises: ${exercises.length}, totalSets: $totalSets)';
}
