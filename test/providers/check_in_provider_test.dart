import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/providers/check_in_provider.dart';
import 'package:workout_timer/services/check_in_service.dart';
import 'package:workout_timer/services/database_helper.dart';

/// 每日训练签到：手动/自动各一次，一天只记一条；连续天数纯函数可验证。
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.resetForTesting();
  });

  group('checkInDateKey / calculateCheckInStreak', () {
    test('日期 key 按本地自然日补零', () {
      expect(checkInDateKey(DateTime(2026, 1, 2)), '2026-01-02');
      expect(checkInDateKey(DateTime(2026, 12, 19, 23, 59)), '2026-12-19');
    });

    test('连续签到跨月正确计数；今天没签不打断昨天以前的连续记录', () {
      final today = DateTime(2026, 3, 2);
      final dates = {
        '2026-03-02',
        '2026-03-01',
        '2026-02-28',
        '2026-02-27',
        '2026-02-25', // 中间 2/26 断了
      };
      expect(calculateCheckInStreak(dates, today), 4);
      // 今天尚未签到：从昨天往前数（连到 2/27）。
      expect(
        calculateCheckInStreak({
          '2026-03-01',
          '2026-02-28',
          '2026-02-27',
        }, today),
        3,
      );
      expect(calculateCheckInStreak({}, today), 0);
      expect(calculateCheckInStreak({'2026-02-25'}, today), 0);
    });
  });

  group('CheckInProvider + SQLite', () {
    test('load 初始未签到；checkInToday 手动签到后为已签到且只记一条', () async {
      final provider = CheckInProvider();
      await provider.load();
      expect(provider.isLoaded, isTrue);
      expect(provider.checkedInToday, isFalse);

      final first = await provider.checkInToday(source: 'manual');
      expect(first, isTrue);
      expect(provider.checkedInToday, isTrue);
      expect(provider.streak, 1);

      final second = await provider.checkInToday(source: 'manual');
      expect(second, isFalse);

      // 重开 provider 仍能读到签到（落库不是内存假象）。
      final reopened = CheckInProvider();
      await reopened.load();
      expect(reopened.checkedInToday, isTrue);

      final db = await DatabaseHelper.instance.database;
      final rows = await db.query(DatabaseHelper.tableDailyCheckIns);
      expect(rows, hasLength(1));
      expect(rows.single['source'], 'manual');
    });

    test('自动签到同样写入当天记录（source=auto）', () async {
      final provider = CheckInProvider();
      await provider.load();
      expect(await provider.checkInToday(source: 'auto'), isTrue);
      final db = await DatabaseHelper.instance.database;
      final rows = await db.query(
        DatabaseHelper.tableDailyCheckIns,
        where: 'date = ?',
        whereArgs: [checkInDateKey(DateTime.now())],
      );
      expect(rows, hasLength(1));
      expect(rows.single['source'], 'auto');
    });
  });
}
