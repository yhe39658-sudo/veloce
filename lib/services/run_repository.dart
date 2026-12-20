import 'package:flutter/foundation.dart';

import '../models/run_record.dart';
import 'database_helper.dart';

/// 跑步记录 SQLite 仓库。
class RunRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<void> addRecord(RunRecord record) async {
    final db = await _db.database;
    await db.insert(DatabaseHelper.tableRunRecords, record.toMap());
  }

  Future<List<RunRecord>> getAllRecords() async {
    try {
      final db = await _db.database;
      final rows = await db.query(
        DatabaseHelper.tableRunRecords,
        orderBy: 'started_at DESC',
      );
      return rows.map(RunRecord.fromMap).toList();
    } catch (e) {
      debugPrint('Failed to load run records: $e');
      return [];
    }
  }

  Future<void> deleteRecord(String id) async {
    final db = await _db.database;
    await db.delete(
      DatabaseHelper.tableRunRecords,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
