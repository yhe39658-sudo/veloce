import 'package:flutter/foundation.dart';

import '../models/diet_entry.dart';
import 'database_helper.dart';

/// 饮食计划条目的 SQLite 仓库。
class DietRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<List<DietEntry>> getAllEntries() async {
    try {
      final db = await _db.database;
      final rows = await db.query(
        DatabaseHelper.tableDietEntries,
        orderBy: 'created_at ASC',
      );
      return rows.map(DietEntry.fromMap).toList();
    } catch (e) {
      debugPrint('Failed to load diet entries: $e');
      return [];
    }
  }

  Future<void> addEntry(DietEntry entry) async {
    final db = await _db.database;
    await db.insert(DatabaseHelper.tableDietEntries, entry.toMap());
  }

  Future<void> addEntries(List<DietEntry> entries) async {
    final db = await _db.database;
    await db.transaction((txn) async {
      for (final entry in entries) {
        await txn.insert(DatabaseHelper.tableDietEntries, entry.toMap());
      }
    });
  }

  Future<void> updateEntry(DietEntry entry) async {
    final db = await _db.database;
    await db.update(
      DatabaseHelper.tableDietEntries,
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<void> deleteEntry(String id) async {
    final db = await _db.database;
    await db.delete(
      DatabaseHelper.tableDietEntries,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
