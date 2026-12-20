/// 饮食计划里的一条食物（属于某餐）。
class DietEntry {
  final String id;
  final String mealType; // breakfast / lunch / dinner / snack
  final String name;
  final int calories; // kcal
  final double proteinG;
  final double carbsG;
  final double fatG;
  final DateTime createdAt;

  const DietEntry({
    required this.id,
    required this.mealType,
    required this.name,
    required this.calories,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    required this.createdAt,
  });

  factory DietEntry.fromMap(Map<String, dynamic> map) => DietEntry(
    id: map['id'] as String,
    mealType: map['meal_type'] as String? ?? 'snack',
    name: map['name'] as String? ?? '',
    calories: (map['calories'] as num?)?.round() ?? 0,
    proteinG: (map['protein_g'] as num?)?.toDouble() ?? 0,
    carbsG: (map['carbs_g'] as num?)?.toDouble() ?? 0,
    fatG: (map['fat_g'] as num?)?.toDouble() ?? 0,
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'meal_type': mealType,
    'name': name,
    'calories': calories,
    'protein_g': proteinG,
    'carbs_g': carbsG,
    'fat_g': fatG,
    'created_at': createdAt.toIso8601String(),
  };

  DietEntry copyWith({
    String? id,
    String? mealType,
    String? name,
    int? calories,
    double? proteinG,
    double? carbsG,
    double? fatG,
    DateTime? createdAt,
  }) => DietEntry(
    id: id ?? this.id,
    mealType: mealType ?? this.mealType,
    name: name ?? this.name,
    calories: calories ?? this.calories,
    proteinG: proteinG ?? this.proteinG,
    carbsG: carbsG ?? this.carbsG,
    fatG: fatG ?? this.fatG,
    createdAt: createdAt ?? this.createdAt,
  );
}

/// AI 导入解析后、尚未落库的食物草稿。
class DietEntryDraft {
  final String mealType;
  final String name;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;

  const DietEntryDraft({
    required this.mealType,
    required this.name,
    required this.calories,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
  });
}
