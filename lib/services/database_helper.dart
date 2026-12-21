import 'package:flutter/foundation.dart';

import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/workout_session.dart';

class DatabaseHelper {
  static const _databaseName = 'workout_timer.db';
  static const _databaseVersion = 12; // v12：计划动作支持每组秒数（平板支撑等）

  // 表名常量
  static const tableWorkoutSessions = 'workout_sessions';
  static const tableExercises = 'exercises';
  static const tableWorkoutPlans = 'workout_plans';
  static const tablePlanExercises = 'plan_exercises';
  static const tableCalendarPlans = 'calendar_plans';
  static const tableWorkoutRecords = 'workout_records';
  static const tableRecordExercises = 'record_exercises';
  static const tableFavoriteExercises = 'favorite_exercises';
  static const tableDailyCheckIns = 'daily_check_ins';
  static const tableDietEntries = 'diet_entries';
  static const tableRunRecords = 'run_records';

  // workout_sessions 表列名（保持兼容）
  static const columnId = 'id';
  static const columnSets = 'sets';
  static const columnRestTimeMs = 'rest_time_ms';
  static const columnCreatedAt = 'created_at';

  // Singleton
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  /// When true, [_initDatabase] uses an in-memory database (ffi). Set by
  /// [resetForTesting] for unit/widget tests on desktop test runners where
  /// `getDatabasesPath()` is unavailable. Has no effect in production.
  static bool _useInMemoryForTesting = false;

  static Database? _database;
  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;
    final database = await _initDatabase();
    _database = database;
    return database;
  }

  /// Clears the cached [Database] handle so the next [database] access opens a
  /// fresh in-memory database. Intended for tests that need a clean schema
  /// between runs. No-op safety: this method only mutates static test state;
  /// calling it from production code does nothing harmful (the next access
  /// simply re-opens the real file).
  ///
  /// Must be paired with `sqfliteFfiInit()` + `databaseFactory = databaseFactoryFfi`
  /// in the test's `setUpAll`.
  @visibleForTesting
  static Future<void> resetForTesting() async {
    // Best-effort close: ignore errors if the handle is already closed.
    try {
      await _database?.close();
    } catch (_) {}
    _database = null;
    _useInMemoryForTesting = true;
  }

  /// Test-only: exposes the real sequential migration ([_onUpgrade]) so
  /// regression tests can drive an old-version file database up to the
  /// current schema. The singleton's own open path cannot re-open an
  /// existing file at a higher version, which is exactly the upgrade
  /// scenario production users hit.
  @visibleForTesting
  Future<void> debugOnUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    await _onUpgrade(db, oldVersion, newVersion);
  }

  Future<Database> _initDatabase() async {
    if (kIsWeb || _useInMemoryForTesting) {
      // For web (or desktop unit/widget tests), initialize sqflite ffi and
      // use an in-memory database so the singleton works without a real
      // file system.
      sqfliteFfiInit();
      // The no-isolate factory keeps futures on the current event loop, which
      // lets widget tests driven by a fake-async zone see them complete.
      databaseFactory = _useInMemoryForTesting
          ? databaseFactoryFfiNoIsolate
          : databaseFactoryFfi;
      return await databaseFactory.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: _databaseVersion,
          onCreate: _onCreate,
          onUpgrade: _onUpgrade,
        ),
      );
    } else {
      String path = join(await getDatabasesPath(), _databaseName);
      return await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    }
  }

  /// 创建所有表（新安装时调用）
  Future _onCreate(Database db, int version) async {
    await db.transaction((txn) async {
      // 创建原有的 workout_sessions 表
      await txn.execute('''
        CREATE TABLE $tableWorkoutSessions (
          $columnId TEXT PRIMARY KEY,
          $columnSets INTEGER NOT NULL,
          $columnRestTimeMs INTEGER NOT NULL,
          $columnCreatedAt TEXT NOT NULL
        )
      ''');

      // 创建新的 exercises 表
      await txn.execute('''
        CREATE TABLE $tableExercises (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          name_en TEXT,
          primary_muscle TEXT NOT NULL,
          secondary_muscles TEXT,
          equipment TEXT,
          level TEXT,
          image_url TEXT,
          muscle_image_url TEXT,
          recommended_sets INTEGER DEFAULT 3,
          recommended_min_reps INTEGER DEFAULT 8,
          recommended_max_reps INTEGER DEFAULT 12,
          rest_seconds INTEGER DEFAULT 60
        )
      ''');

      // 创建 workout_plans 表
      await txn.execute('''
        CREATE TABLE $tableWorkoutPlans (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          target_muscles TEXT NOT NULL,
          estimated_duration INTEGER DEFAULT 30,
      default_rest_seconds INTEGER NOT NULL DEFAULT 60,
      repeat_weekday INTEGER,
      repeat_weekdays TEXT,
      transition_rest_seconds TEXT,
      created_at TEXT NOT NULL,
          updated_at TEXT
        )
      ''');

      // 创建 plan_exercises 表
      await txn.execute('''
        CREATE TABLE $tablePlanExercises (
          id TEXT PRIMARY KEY,
          plan_id TEXT NOT NULL,
          exercise_id TEXT NOT NULL,
          target_sets INTEGER NOT NULL DEFAULT 3,
      target_reps INTEGER NOT NULL DEFAULT 12,
      target_seconds_per_set INTEGER,
      target_duration_minutes INTEGER,
          target_distance_meters REAL,
          custom_sets INTEGER,
          custom_rest_seconds INTEGER,
          exercise_order INTEGER NOT NULL,
          unmatched_name TEXT,
          FOREIGN KEY (plan_id) REFERENCES $tableWorkoutPlans(id) ON DELETE CASCADE
        )
      ''');

      // 创建 calendar_plans 表
      await txn.execute('''
        CREATE TABLE $tableCalendarPlans (
          id TEXT PRIMARY KEY,
          date TEXT NOT NULL,
          plan_id TEXT NOT NULL,
          created_at TEXT NOT NULL,
          FOREIGN KEY (plan_id) REFERENCES $tableWorkoutPlans(id) ON DELETE CASCADE,
          UNIQUE(date, plan_id)
        )
      ''');

      // 创建 workout_records 表
      await txn.execute('''
CREATE TABLE $tableWorkoutRecords (
          id TEXT PRIMARY KEY,
          date TEXT NOT NULL,
          duration_seconds INTEGER NOT NULL,
          trained_muscles TEXT,
          plan_id TEXT,
          plan_name TEXT,
          total_sets INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  rpe INTEGER,
  note TEXT,
  FOREIGN KEY (plan_id) REFERENCES $tableWorkoutPlans(id) ON DELETE SET NULL
        )
      ''');

      // 创建 record_exercises 表
      await txn.execute('''
        CREATE TABLE $tableRecordExercises (
          id TEXT PRIMARY KEY,
          record_id TEXT NOT NULL,
          exercise_id TEXT NOT NULL,
          completed_sets INTEGER NOT NULL,
          max_weight REAL,
          per_set_data TEXT,
          duration_seconds INTEGER,
          distance_meters REAL,
          FOREIGN KEY (record_id) REFERENCES $tableWorkoutRecords(id) ON DELETE CASCADE
        )
      ''');

      // 创建索引以提高查询性能
      await txn.execute(
        'CREATE INDEX idx_exercises_primary_muscle ON $tableExercises(primary_muscle)',
      );
      await txn.execute(
        'CREATE INDEX idx_plan_exercises_plan_id ON $tablePlanExercises(plan_id)',
      );
      await txn.execute(
        'CREATE INDEX idx_calendar_plans_date ON $tableCalendarPlans(date)',
      );
      await txn.execute(
        'CREATE INDEX idx_workout_records_date ON $tableWorkoutRecords(date)',
      );
      await txn.execute(
        'CREATE INDEX idx_record_exercises_record_id ON $tableRecordExercises(record_id)',
      );

      // 创建 favorite_exercises 表
      await txn.execute('''
        CREATE TABLE IF NOT EXISTS $tableFavoriteExercises (
          exercise_id TEXT PRIMARY KEY,
          created_at TEXT NOT NULL
        )
      ''');

      // 每日训练签到（date = 本地日期 yyyy-MM-dd；每天最多一条）
      await txn.execute('''
        CREATE TABLE IF NOT EXISTS $tableDailyCheckIns (
          date TEXT PRIMARY KEY,
          checked_at TEXT NOT NULL,
          source TEXT NOT NULL DEFAULT 'manual'
        )
      ''');

      // 饮食计划条目（一餐一条；无日期 = 每日通用计划）
      await txn.execute('''
        CREATE TABLE IF NOT EXISTS $tableDietEntries (
          id TEXT PRIMARY KEY,
          meal_type TEXT NOT NULL,
          name TEXT NOT NULL,
          calories INTEGER NOT NULL DEFAULT 0,
          protein_g REAL NOT NULL DEFAULT 0,
          carbs_g REAL NOT NULL DEFAULT 0,
          fat_g REAL NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL
        )
      ''');

      // 跑步 GPS 记录（路线用 JSON 数组存 lat/lng/t 点）
      await txn.execute('''
        CREATE TABLE IF NOT EXISTS $tableRunRecords (
          id TEXT PRIMARY KEY,
          started_at TEXT NOT NULL,
          ended_at TEXT NOT NULL,
          duration_seconds INTEGER NOT NULL,
          distance_meters REAL NOT NULL,
          route_json TEXT NOT NULL,
          mode TEXT NOT NULL DEFAULT 'running'
        )
      ''');
    });
  }

  /// 数据库升级（从旧版本迁移时调用）
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // 从v1升级到v2：添加新表
      await db.transaction((txn) async {
        // 创建新的 exercises 表
        await txn.execute('''
          CREATE TABLE $tableExercises (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            name_en TEXT,
            primary_muscle TEXT NOT NULL,
            secondary_muscles TEXT,
            equipment TEXT,
            level TEXT,
            image_url TEXT,
            muscle_image_url TEXT,
            recommended_sets INTEGER DEFAULT 3,
            recommended_min_reps INTEGER DEFAULT 8,
            recommended_max_reps INTEGER DEFAULT 12,
            rest_seconds INTEGER DEFAULT 60
          )
        ''');

        // 创建 workout_plans 表
        await txn.execute('''
          CREATE TABLE $tableWorkoutPlans (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            target_muscles TEXT NOT NULL,
            estimated_duration INTEGER DEFAULT 30,
            created_at TEXT NOT NULL,
            updated_at TEXT
          )
        ''');

        // 创建 plan_exercises 表
        await txn.execute('''
          CREATE TABLE $tablePlanExercises (
            id TEXT PRIMARY KEY,
            plan_id TEXT NOT NULL,
            exercise_id TEXT NOT NULL,
            target_sets INTEGER NOT NULL DEFAULT 3,
            custom_sets INTEGER,
            exercise_order INTEGER NOT NULL,
            FOREIGN KEY (plan_id) REFERENCES $tableWorkoutPlans(id) ON DELETE CASCADE
          )
        ''');

        // 创建 calendar_plans 表
        await txn.execute('''
          CREATE TABLE $tableCalendarPlans (
            id TEXT PRIMARY KEY,
            date TEXT NOT NULL,
            plan_id TEXT NOT NULL,
            created_at TEXT NOT NULL,
            FOREIGN KEY (plan_id) REFERENCES $tableWorkoutPlans(id) ON DELETE CASCADE,
            UNIQUE(date, plan_id)
          )
        ''');

        // 创建 workout_records 表
        await txn.execute('''
          CREATE TABLE $tableWorkoutRecords (
            id TEXT PRIMARY KEY,
            date TEXT NOT NULL,
            duration_seconds INTEGER NOT NULL,
            trained_muscles TEXT,
            plan_id TEXT,
            plan_name TEXT,
            total_sets INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            FOREIGN KEY (plan_id) REFERENCES $tableWorkoutPlans(id) ON DELETE SET NULL
          )
        ''');

        // 创建 record_exercises 表
        // 注意：此处必须复刻历史 v2 真实形态（无 per_set_data）——
        // 该列由下方 oldVersion < 3 的 ALTER 统一补加。若在此预置，
        // v1 直升最新版时 <2 与 <3 顺序执行会抛 duplicate column。
        await txn.execute('''
          CREATE TABLE $tableRecordExercises (
            id TEXT PRIMARY KEY,
            record_id TEXT NOT NULL,
            exercise_id TEXT NOT NULL,
            completed_sets INTEGER NOT NULL,
            max_weight REAL,
            FOREIGN KEY (record_id) REFERENCES $tableWorkoutRecords(id) ON DELETE CASCADE
          )
        ''');

        // 创建索引
        await txn.execute(
          'CREATE INDEX idx_exercises_primary_muscle ON $tableExercises(primary_muscle)',
        );
        await txn.execute(
          'CREATE INDEX idx_plan_exercises_plan_id ON $tablePlanExercises(plan_id)',
        );
        await txn.execute(
          'CREATE INDEX idx_calendar_plans_date ON $tableCalendarPlans(date)',
        );
        await txn.execute(
          'CREATE INDEX idx_workout_records_date ON $tableWorkoutRecords(date)',
        );
        await txn.execute(
          'CREATE INDEX idx_record_exercises_record_id ON $tableRecordExercises(record_id)',
        );

        // 注意：原有的 workout_sessions 表保持不变，用户数据不会丢失
      });
    }

    if (oldVersion < 3) {
      // 从v2升级到v3：添加per_set_data列用于详细记录
      await db.execute(
        'ALTER TABLE $tableRecordExercises ADD COLUMN per_set_data TEXT',
      );
    }

    if (oldVersion < 4) {
      // 从v3升级到v4：添加unmatched_name列用于未匹配的自定义动作
      await db.execute(
        'ALTER TABLE $tablePlanExercises ADD COLUMN unmatched_name TEXT',
      );
    }

    if (oldVersion < 5) {
      // 从v4升级到v5：添加favorite_exercises表用于收藏动作
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableFavoriteExercises (
          exercise_id TEXT PRIMARY KEY,
          created_at TEXT NOT NULL
        )
      ''');
    }

    if (oldVersion < 6) {
      // 从v5升级到v6：计划默认休息时长 + 每个动作可单独覆盖的休息秒数
      // （NULL = 沿用计划默认值）。老计划默认 60 秒，与旧版全局默认一致。
      await db.execute(
        'ALTER TABLE $tableWorkoutPlans ADD COLUMN default_rest_seconds INTEGER NOT NULL DEFAULT 60',
      );
      await db.execute(
        'ALTER TABLE $tablePlanExercises ADD COLUMN custom_rest_seconds INTEGER',
      );
    }

    if (oldVersion < 7) {
      // 从v6升级到v7：计划动作的目标次数 + 每周循环星期 + 每日训练签到表。
      await db.execute(
        'ALTER TABLE $tablePlanExercises ADD COLUMN target_reps INTEGER NOT NULL DEFAULT 12',
      );
      await db.execute(
        'ALTER TABLE $tableWorkoutPlans ADD COLUMN repeat_weekday INTEGER',
      );
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableDailyCheckIns (
          date TEXT PRIMARY KEY,
          checked_at TEXT NOT NULL,
          source TEXT NOT NULL DEFAULT 'manual'
        )
      ''');
    }

    if (oldVersion < 8) {
      // 从v7升级到v8：饮食计划表（手动录入 / AI 导入共用）。
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableDietEntries (
          id TEXT PRIMARY KEY,
          meal_type TEXT NOT NULL,
          name TEXT NOT NULL,
          calories INTEGER NOT NULL DEFAULT 0,
          protein_g REAL NOT NULL DEFAULT 0,
          carbs_g REAL NOT NULL DEFAULT 0,
          fat_g REAL NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableRunRecords (
          id TEXT PRIMARY KEY,
          started_at TEXT NOT NULL,
          ended_at TEXT NOT NULL,
          duration_seconds INTEGER NOT NULL,
          distance_meters REAL NOT NULL,
          route_json TEXT NOT NULL,
          mode TEXT NOT NULL DEFAULT 'running'
        )
      ''');
    }

    if (oldVersion < 9 && newVersion >= 9) {
      // v9：有氧不再用组×次数 —— 计划目标时长/距离 + 实际训练时长/距离。
      await db.execute(
        'ALTER TABLE $tablePlanExercises ADD COLUMN target_duration_minutes INTEGER',
      );
      await db.execute(
        'ALTER TABLE $tablePlanExercises ADD COLUMN target_distance_meters REAL',
      );
      await db.execute(
        'ALTER TABLE $tableRecordExercises ADD COLUMN duration_seconds INTEGER',
      );
      await db.execute(
        'ALTER TABLE $tableRecordExercises ADD COLUMN distance_meters REAL',
      );
    }

    if (oldVersion < 10 && newVersion >= 10) {
      // v10：RunRecord 增加 mode（running/walking/swimming），旧记录默认 running。
      await db.execute(
        "ALTER TABLE $tableRunRecords ADD COLUMN mode TEXT NOT NULL DEFAULT 'running'",
      );
    }

    if (oldVersion < 11 && newVersion >= 11) {
      // v11：每个动作衔接的过渡休息（JSON int? 数组），空表示沿用计划默认休息。
      await db.execute(
        'ALTER TABLE $tableWorkoutPlans ADD COLUMN transition_rest_seconds TEXT',
      );
    }

    if (oldVersion < 12 && newVersion >= 12) {
      await db.execute(
        'ALTER TABLE $tablePlanExercises ADD COLUMN target_seconds_per_set INTEGER',
      );
      await db.execute(
        'ALTER TABLE $tableWorkoutPlans ADD COLUMN repeat_weekdays TEXT',
      );
      await db.execute(
        'ALTER TABLE $tableWorkoutRecords ADD COLUMN rpe INTEGER',
      );
      await db.execute('ALTER TABLE $tableWorkoutRecords ADD COLUMN note TEXT');
    }
  }

  // ========== 保留原有的 workout_sessions 操作方法 ==========

  Future<int> insert(WorkoutSession session) async {
    Database db = await instance.database;
    return await db.insert(tableWorkoutSessions, session.toMap());
  }

  Future<List<WorkoutSession>> queryAllRows() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableWorkoutSessions,
      orderBy: '$columnCreatedAt DESC',
    );
    return List.generate(maps.length, (i) {
      return WorkoutSession.fromMap(maps[i]);
    });
  }

  Future<int> delete(String id) async {
    Database db = await instance.database;
    return await db.delete(
      tableWorkoutSessions,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAll() async {
    Database db = await instance.database;
    await db.delete(tableWorkoutSessions);
  }
}
