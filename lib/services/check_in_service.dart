import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';

/// 本地日期 key（yyyy-MM-dd），用于每日训练签到。
String checkInDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// 连续签到天数：从今天往前数；今天还没签到时从昨天往前数（当天不打断连续记录）。
int calculateCheckInStreak(Set<String> checkedInDates, DateTime today) {
  var cursor = DateTime(today.year, today.month, today.day);
  if (!checkedInDates.contains(checkInDateKey(cursor))) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  var streak = 0;
  while (checkedInDates.contains(checkInDateKey(cursor))) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}

/// 每日训练签到的 SQLite 持久化。
class CheckInService {
  final DatabaseHelper _db;

  CheckInService({DatabaseHelper? databaseHelper})
    : _db = databaseHelper ?? DatabaseHelper.instance;

  Future<Set<String>> loadCheckedInDates() async {
    final database = await _db.database;
    final rows = await database.query(
      DatabaseHelper.tableDailyCheckIns,
      columns: ['date'],
    );
    return rows.map((row) => row['date'] as String).toSet();
  }

  /// 给 [date] 所在的本地自然日签到；当天已签过返回 false。
  Future<bool> checkIn(
    DateTime date, {
    String source = 'manual',
    DateTime? now,
  }) async {
    final database = await _db.database;
    final insertedId = await database
        .insert(DatabaseHelper.tableDailyCheckIns, {
          'date': checkInDateKey(date),
          'checked_at': (now ?? DateTime.now()).toIso8601String(),
          'source': source,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
    return insertedId != 0;
  }
}
