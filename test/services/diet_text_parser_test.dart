import 'package:flutter_test/flutter_test.dart';
import 'package:workout_timer/services/diet_text_parser.dart';

void main() {
  group('parseDietInput — JSON 形态', () {
    test('meals/items JSON 直接导入并保留宏量营养', () {
      const text = '''
{
  "meals": [
    {"mealType": "breakfast", "items": [
      {"name": "燕麦粥", "calories": 300, "protein": 12, "carbs": 50, "fat": 6}
    ]},
    {"mealType": "lunch", "items": [
      {"food": "鸡胸肉", "kcal": 250, "proteinG": 40}
    ]}
  ]
}''';
      final drafts = parseDietInput(text);
      expect(drafts, hasLength(2));
      expect(drafts![0].mealType, 'breakfast');
      expect(drafts[0].name, '燕麦粥');
      expect(drafts[0].calories, 300);
      expect(drafts[0].proteinG, 12);
      expect(drafts[0].carbsG, 50);
      expect(drafts[0].fatG, 6);
      expect(drafts[1].mealType, 'lunch');
      expect(drafts[1].name, '鸡胸肉');
      expect(drafts[1].calories, 250);
      expect(drafts[1].proteinG, 40);
    });

    test('```json 代码块可从说明文字中提取；也接受扁平 entries', () {
      const text = '''
这是你的一日饮食：
```json
{"entries":[{"mealType":"早餐","name":"鸡蛋","calories":150,"protein":13}]}
```''';
      final drafts = parseDietInput(text);
      expect(drafts, hasLength(1));
      expect(drafts!.single.mealType, 'breakfast');
      expect(drafts.single.name, '鸡蛋');
      expect(drafts.single.calories, 150);
    });
  });

  group('parseDietInput — 自然语言文字', () {
    test('按餐标题 + 每行 食物/热量/蛋白质/碳水/脂肪 解析', () {
      const text = '''
一日饮食计划（约 1500 千卡）
早餐：燕麦粥 300千卡 蛋白质12g 碳水50g 脂肪6g，鸡蛋 150千卡 蛋白质13g
午餐：鸡胸肉 250千卡 蛋白质40g 脂肪5g；米饭 200千卡
晚餐：三文鱼 350千卡 蛋白质34g 脂肪20g
加餐：酸奶 120千卡 蛋白质8g
总计：1370千卡
''';
      final drafts = parseDietInput(text);
      expect(drafts, isNotNull);
      expect(drafts, hasLength(6));
      expect(drafts!.map((d) => d.mealType).toList(), [
        'breakfast',
        'breakfast',
        'lunch',
        'lunch',
        'dinner',
        'snack',
      ]);
      expect(drafts.first.name, '燕麦粥');
      expect(drafts.first.calories, 300);
      expect(drafts.first.proteinG, 12);
      expect(drafts.first.carbsG, 50);
      expect(drafts.first.fatG, 6);
      expect(drafts[1].name, '鸡蛋');
      expect(drafts[1].calories, 150);
      expect(drafts[1].proteinG, 13);
      expect(drafts[2].name, '鸡胸肉');
      expect(drafts[2].proteinG, 40);
      expect(drafts[3].calories, 200);
      expect(drafts[4].name, '三文鱼');
      expect(drafts[5].mealType, 'snack');
      expect(drafts[5].calories, 120);
    });

    test('英文写法也能识别', () {
      const text = '''
Breakfast: Oatmeal 300 kcal protein 12g carbs 50g fat 6g
Lunch: Chicken breast 250 kcal protein 40g
''';
      final drafts = parseDietInput(text);
      expect(drafts, hasLength(2));
      expect(drafts!.first.mealType, 'breakfast');
      expect(drafts.first.carbsG, 50);
      expect(drafts[1].mealType, 'lunch');
      expect(drafts[1].fatG, 0);
    });

    test('无法识别的内容返回 null', () {
      expect(parseDietInput('今天天气不错'), isNull);
      expect(parseDietInput(''), isNull);
      expect(parseDietInput('早餐：燕麦粥 蛋白质12g'), isNull, reason: '没有热量不硬编');
    });
  });
}
