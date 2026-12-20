import 'dart:convert';

import '../models/diet_entry.dart';

/// 饮食 AI 导入：优先按 JSON（约定 meals/entries 结构）解析；不是 JSON 时
/// 把「早餐：燕麦粥 300千卡 蛋白质10g …」这类文字转成 DietEntryDraft 列表。
List<DietEntryDraft>? parseDietInput(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  final fromJson = _tryParseJson(trimmed);
  if (fromJson != null) return fromJson;
  return _parseDietText(trimmed);
}

/// 生成给 AI 的饮食计划提示词（要求返回可直接导入的 JSON）。
String buildDietAiPrompt({required bool zh}) {
  if (zh) {
    return '''你是一名营养师。请为我制定一份一日饮食计划，并严格只输出 JSON（可以放在 ```json 代码块中）：
{
  "meals": [
    {
      "mealType": "breakfast",
      "items": [
        {"name": "燕麦粥", "calories": 300, "protein": 12, "carbs": 50, "fat": 6}
      ]
    }
  ]
}
要求：
1. mealType 只能是 breakfast（早餐）/ lunch（午餐）/ dinner（晚餐）/ snack（加餐）。
2. 每条食物写清 name、calories（千卡，整数）、protein/carbs/fat（克，可省略）。
3. 也可以不用 JSON，直接按「早餐：食物名 热量千卡 蛋白质Xg 碳水Xg 脂肪Xg」逐行写。
4. 不要省略热量，不要写与计划无关的内容。''';
  }
  return '''You are a nutritionist. Create a one-day meal plan and reply with JSON only (a fenced json block is fine):
{
  "meals": [
    {
      "mealType": "breakfast",
      "items": [
        {"name": "Oatmeal", "calories": 300, "protein": 12, "carbs": 50, "fat": 6}
      ]
    }
  ]
}
Rules:
1. mealType must be breakfast / lunch / dinner / snack.
2. Each item has name and calories (kcal, integer); protein/carbs/fat in grams are optional.
3. Plain text lines like "Breakfast: Oatmeal 300 kcal protein 12g carbs 50g fat 6g" are also accepted.
4. Never omit calories.''';
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) {
    final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(value);
    if (match != null) return double.tryParse(match.group(0)!) ?? 0;
  }
  return 0;
}

String normalizeMealType(dynamic raw) {
  final s = '${raw ?? ''}'.toLowerCase();
  if (s.contains('早') || s.contains('breakfast')) return 'breakfast';
  if (s.contains('午') || s.contains('lunch')) return 'lunch';
  if (s.contains('晚') || s.contains('dinner')) return 'dinner';
  if (s.contains('加餐') ||
      s.contains('夜宵') ||
      s.contains('零食') ||
      s.contains('snack')) {
    return 'snack';
  }
  return 'snack';
}

DietEntryDraft? _draftFromFlat(
  Map<dynamic, dynamic> json,
  String fallbackMeal,
) {
  dynamic pick(List<String> keys) {
    for (final key in keys) {
      if (json[key] != null) return json[key];
    }
    return null;
  }

  final rawName = pick([
    'name',
    'food',
    'foodName',
    'food_name',
    'item',
    'title',
    '食物',
    '名称',
  ]);
  if (rawName == null) return null;
  final name = rawName.toString().trim();
  if (name.isEmpty) return null;
  final mealRaw = pick(['mealType', 'meal_type', 'meal', 'type', '餐次']);
  final calories = _toDouble(
    pick(['calories', 'kcal', 'energy', 'calorie', '热量', '能量']),
  ).round();
  return DietEntryDraft(
    mealType: normalizeMealType(mealRaw ?? fallbackMeal),
    name: name,
    calories: calories < 0 ? 0 : calories,
    proteinG: _toDouble(pick(['protein', 'proteinG', 'protein_g', '蛋白质'])),
    carbsG: _toDouble(
      pick(['carbs', 'carbsG', 'carbs_g', 'carbohydrate', '碳水', '碳水化合物']),
    ),
    fatG: _toDouble(pick(['fat', 'fatG', 'fat_g', '脂肪'])),
  );
}

List<DietEntryDraft>? _draftsFromJson(dynamic root) {
  final drafts = <DietEntryDraft>[];

  void addFlatList(List<dynamic> list, String fallbackMeal) {
    for (final item in list) {
      if (item is Map) {
        final draft = _draftFromFlat(item, fallbackMeal);
        if (draft != null) drafts.add(draft);
      }
    }
  }

  void handleMealGroup(Map<dynamic, dynamic> group) {
    final mealRaw =
        group['mealType'] ??
        group['meal_type'] ??
        group['meal'] ??
        group['type'] ??
        group['title'];
    final meal = normalizeMealType(mealRaw);
    final items = group['items'] ?? group['foods'] ?? group['entries'];
    if (items is List) {
      addFlatList(items, meal);
    } else {
      final draft = _draftFromFlat(group, meal);
      if (draft != null) drafts.add(draft);
    }
  }

  void walk(dynamic node) {
    if (node is List) {
      for (final item in node) {
        if (item is Map &&
            (item.containsKey('items') ||
                item.containsKey('foods') ||
                item.containsKey('entries'))) {
          handleMealGroup(item);
        } else if (item is Map) {
          final draft = _draftFromFlat(item, 'snack');
          if (draft != null) drafts.add(draft);
        }
      }
      return;
    }
    if (node is! Map) return;
    final map = node;
    if (map.containsKey('meals') && map['meals'] is List) {
      walk(map['meals']);
      return;
    }
    if (map.containsKey('entries') && map['entries'] is List) {
      walk(map['entries']);
      return;
    }
    if (map.containsKey('items') && map['items'] is List) {
      handleMealGroup(map);
      return;
    }
    // 也接受 {"breakfast": [...], "lunch": [...]} 的写法。
    var foundMealKey = false;
    for (final key in ['breakfast', 'lunch', 'dinner', 'snack']) {
      final value = map[key];
      if (value is List) {
        foundMealKey = true;
        addFlatList(value, key);
      }
    }
    if (foundMealKey) return;
    final single = _draftFromFlat(map, 'snack');
    if (single != null) drafts.add(single);
  }

  walk(root);
  return drafts.isEmpty ? null : drafts;
}

List<DietEntryDraft>? _tryParseJson(String text) {
  dynamic decode(String candidate) {
    try {
      return jsonDecode(candidate);
    } catch (_) {
      return null;
    }
  }

  var decoded = decode(text);
  if (decoded == null) {
    for (final match in RegExp(
      r'```(?:json)?\s*\n?([\s\S]*?)\n?\s*```',
    ).allMatches(text)) {
      decoded = decode(match.group(1)!.trim());
      if (decoded != null) break;
    }
  }
  if (decoded == null) {
    for (final pair in [
      ['{', '}'],
      ['[', ']'],
    ]) {
      final start = text.indexOf(pair[0]);
      final end = text.lastIndexOf(pair[1]);
      if (start >= 0 && end > start) {
        decoded = decode(text.substring(start, end + 1));
        if (decoded != null) break;
      }
    }
  }
  if (decoded == null) return null;
  // 只有看起来像饮食 JSON 的对象才接管；普通说明文字继续走文字解析。
  if (decoded is Map &&
      !decoded.containsKey('meals') &&
      !decoded.containsKey('entries') &&
      !decoded.containsKey('items') &&
      !decoded.containsKey('name') &&
      !decoded.containsKey('food') &&
      !decoded.containsKey('breakfast') &&
      !decoded.containsKey('lunch') &&
      !decoded.containsKey('dinner')) {
    return null;
  }
  return _draftsFromJson(decoded);
}

final RegExp _mealHeader = RegExp(
  r'^(早餐|早饭|午餐|午饭|晚餐|晚饭|加餐|夜宵|零食|早餐前|breakfast|lunch|dinner|snack)\s*(?:[:：\-—–]|\s)\s*',
  caseSensitive: false,
);

final RegExp _calorieUnit = RegExp(
  r'(\d+(?:\.\d+)?)\s*(?:kcal|千卡|大卡|卡路里|cal)',
  caseSensitive: false,
);
final RegExp _calorieKey = RegExp(
  r'(?:热量|能量|calories?)\s*[:：]?\s*(\d+(?:\.\d+)?)',
  caseSensitive: false,
);

double? _macro(String text, String pattern) {
  final match = RegExp(
    '$pattern\\s*[:：]?\\s*(\\d+(?:\\.\\d+)?)\\s*(?:g|克)?',
    caseSensitive: false,
  ).firstMatch(text);
  return match == null ? null : double.tryParse(match.group(1)!);
}

DietEntryDraft? _parseTextItem(String raw, String mealType) {
  final segment = raw.trim();
  if (segment.isEmpty) return null;
  final match =
      _calorieUnit.firstMatch(segment) ?? _calorieKey.firstMatch(segment);
  if (match == null) return null;
  final calories = double.tryParse(match.group(1)!)?.round() ?? 0;
  if (calories <= 0) return null;
  var name = segment.substring(0, match.start).trim();
  name = name.replaceFirst(RegExp(r'[:：\-—–,，、\s]+$'), '');
  name = name.replaceFirst(RegExp(r'^[\-—–•·*\s]+'), '');
  if (name.isEmpty) return null;
  return DietEntryDraft(
    mealType: mealType,
    name: name,
    calories: calories,
    proteinG: _macro(segment, r'(?:蛋白质|蛋白|protein)') ?? 0,
    carbsG: _macro(segment, r'(?:碳水化合物|碳水|carbs?|carbohydrate)') ?? 0,
    fatG: _macro(segment, r'(?:脂肪|fat)') ?? 0,
  );
}

List<DietEntryDraft>? _parseDietText(String text) {
  final drafts = <DietEntryDraft>[];
  var currentMeal = 'snack';
  var sawHeader = false;

  void parseSegments(String raw) {
    final calorieMatches =
        _calorieUnit.allMatches(raw).length +
        _calorieKey.allMatches(raw).length;
    final separator = calorieMatches > 1 ? RegExp(r'[;；,，]') : RegExp(r'[;；]');
    for (final part in raw.split(separator)) {
      final draft = _parseTextItem(part, currentMeal);
      if (draft != null) drafts.add(draft);
    }
  }

  for (final rawLine in text.split(RegExp(r'\r?\n'))) {
    var line = rawLine.replaceAll('**', '').replaceAll('`', '').trim();
    line = line.replaceFirst(
      RegExp(r'^#{1,6}\s*|^[-*•·]\s+|^\d{1,2}[.、)）]\s*'),
      '',
    );
    if (line.isEmpty || line.startsWith('```')) continue;
    // 汇总行/说明行不当成食物。
    if (RegExp(
      r'总热量|合计|总计|全天|sum|total',
      caseSensitive: false,
    ).hasMatch(line)) {
      continue;
    }
    final header = _mealHeader.firstMatch(line);
    if (header != null) {
      sawHeader = true;
      currentMeal = normalizeMealType(header.group(1));
      line = line.substring(header.end).trim();
      if (line.isEmpty) continue;
    } else if (!sawHeader) {
      // 第一个餐次标题之前都是计划名/说明/总量，不当作食物。
      continue;
    }
    parseSegments(line);
  }
  return drafts.isEmpty ? null : drafts;
}
