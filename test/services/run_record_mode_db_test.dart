import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:workout_timer/models/cardio_mode.dart';
import 'package:workout_timer/models/run_record.dart';
import 'package:workout_timer/services/database_helper.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('RunRecord mode 往返；旧记录缺 mode 默认 running', () {
    final record = RunRecord(
      id: 'swim-1',
      startedAt: DateTime(2026, 12, 20, 9),
      endedAt: DateTime(2026, 12, 20, 9, 30),
      durationSeconds: 1800,
      distanceMeters: 1200,
      mode: CardioMode.swimming,
    );
    final restored = RunRecord.fromMap(record.toMap());
    expect(restored.mode, CardioMode.swimming);
    expect(restored.distanceMeters, 1200);
    final legacyMap = record.toMap()..remove('mode');
    expect(RunRecord.fromMap(legacyMap).mode, CardioMode.running);
  });

  test('DB v9→v10：run_records 加 mode，旧记录默认 running，可写入 swimming', () async {
    final dir = await Directory.systemTemp.createTemp('wt_v10_migration');
    final path = '${dir.path}/v9_to_v10.db';
    final old = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 9,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE run_records (
              id TEXT PRIMARY KEY,
              started_at TEXT NOT NULL,
              ended_at TEXT NOT NULL,
              duration_seconds INTEGER NOT NULL,
              distance_meters REAL NOT NULL,
              route_json TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    await old.insert('run_records', {
      'id': 'legacy-run',
      'started_at': '2026-12-19T08:00:00.000',
      'ended_at': '2026-12-19T08:30:00.000',
      'duration_seconds': 1800,
      'distance_meters': 5000,
      'route_json': '[]',
    });
    await old.close();

    final db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 10,
        onCreate: (db, version) =>
            fail('onCreate must not run when upgrading existing db'),
        onUpgrade: (db, oldVersion, newVersion) =>
            DatabaseHelper.instance.debugOnUpgrade(db, oldVersion, newVersion),
      ),
    );
    final cols = (await db.rawQuery(
      'PRAGMA table_info(run_records)',
    )).map((r) => r['name']).toSet();
    expect(cols, contains('mode'));
    final legacy = (await db.query('run_records')).single;
    expect(legacy['mode'], 'running');
    expect(legacy['distance_meters'], 5000);

    await db.update(
      'run_records',
      {'mode': 'swimming', 'distance_meters': 1200},
      where: 'id = ?',
      whereArgs: ['legacy-run'],
    );
    final updated = (await db.query('run_records')).single;
    expect(updated['mode'], 'swimming');
    expect(updated['distance_meters'], 1200);
    await db.close();
    await dir.delete(recursive: true);
  });
}
