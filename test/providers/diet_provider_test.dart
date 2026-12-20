import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/models/diet_entry.dart';
import 'package:workout_timer/providers/diet_provider.dart';
import 'package:workout_timer/services/database_helper.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.resetForTesting();
  });

  test('手动增改删 + 重新加载仍保留；计算总热量/宏量', () async {
    final provider = DietProvider();
    await provider.load();
    expect(provider.entries, isEmpty);

    await provider.addEntry(
      mealType: 'breakfast',
      name: '燕麦粥',
      calories: 300,
      proteinG: 12,
      carbsG: 50,
      fatG: 6,
    );
    await provider.addEntry(
      mealType: 'lunch',
      name: '鸡胸肉',
      calories: 250,
      proteinG: 40,
    );
    expect(provider.entries, hasLength(2));
    expect(provider.totalCalories, 550);
    expect(provider.totalProtein, 52);
    expect(provider.entriesForMeal('breakfast').single.name, '燕麦粥');

    final breakfast = provider.entriesForMeal('breakfast').single;
    await provider.updateEntry(breakfast.copyWith(calories: 320));
    expect(provider.totalCalories, 570);
    expect(provider.entriesForMeal('breakfast').single.calories, 320);

    await provider.deleteEntry(provider.entriesForMeal('lunch').single.id);
    expect(provider.entries, hasLength(1));

    // 重新建 provider 从数据库读回（不是内存假象）。
    final reloaded = DietProvider();
    await reloaded.load();
    expect(reloaded.entries.single.name, '燕麦粥');
    expect(reloaded.entries.single.calories, 320);
  });

  test('importDrafts 批量导入 AI 草稿并计入汇总', () async {
    final provider = DietProvider();
    await provider.load();
    final count = await provider.importDrafts(const [
      DietEntryDraft(
        mealType: 'breakfast',
        name: '燕麦粥',
        calories: 300,
        proteinG: 12,
        carbsG: 50,
        fatG: 6,
      ),
      DietEntryDraft(mealType: 'lunch', name: '鸡胸肉', calories: 250),
    ]);
    expect(count, 2);
    expect(provider.entries, hasLength(2));
    expect(provider.totalCalories, 550);

    final reloaded = DietProvider();
    await reloaded.load();
    expect(reloaded.entries.length, 2);
  });
}
