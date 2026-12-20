import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/diet_entry.dart';
import '../services/diet_repository.dart';

/// 饮食计划状态：手动录入 + AI 导入。
class DietProvider extends ChangeNotifier {
  final DietRepository _repository;
  final Uuid _uuid = const Uuid();
  List<DietEntry> _entries = [];
  bool _isLoading = false;

  DietProvider({DietRepository? repository})
    : _repository = repository ?? DietRepository();

  List<DietEntry> get entries => List.unmodifiable(_entries);
  bool get isLoading => _isLoading;
  int get totalCalories =>
      _entries.fold(0, (sum, entry) => sum + entry.calories);
  double get totalProtein =>
      _entries.fold(0.0, (sum, entry) => sum + entry.proteinG);
  double get totalCarbs =>
      _entries.fold(0.0, (sum, entry) => sum + entry.carbsG);
  double get totalFat => _entries.fold(0.0, (sum, entry) => sum + entry.fatG);

  List<DietEntry> entriesForMeal(String mealType) =>
      _entries.where((entry) => entry.mealType == mealType).toList();

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _entries = await _repository.getAllEntries();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addEntry({
    required String mealType,
    required String name,
    required int calories,
    double proteinG = 0,
    double carbsG = 0,
    double fatG = 0,
  }) async {
    final entry = DietEntry(
      id: _uuid.v4(),
      mealType: mealType,
      name: name,
      calories: calories,
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
      createdAt: DateTime.now(),
    );
    await _repository.addEntry(entry);
    _entries.add(entry);
    notifyListeners();
  }

  Future<void> updateEntry(DietEntry entry) async {
    await _repository.updateEntry(entry);
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      _entries[index] = entry;
      notifyListeners();
    }
  }

  Future<void> deleteEntry(String id) async {
    await _repository.deleteEntry(id);
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  Future<int> importDrafts(List<DietEntryDraft> drafts) async {
    final now = DateTime.now();
    final added = <DietEntry>[];
    for (var i = 0; i < drafts.length; i++) {
      final draft = drafts[i];
      added.add(
        DietEntry(
          id: _uuid.v4(),
          mealType: draft.mealType,
          name: draft.name,
          calories: draft.calories,
          proteinG: draft.proteinG,
          carbsG: draft.carbsG,
          fatG: draft.fatG,
          createdAt: now.add(Duration(microseconds: i)),
        ),
      );
    }
    await _repository.addEntries(added);
    _entries.addAll(added);
    notifyListeners();
    return added.length;
  }
}
