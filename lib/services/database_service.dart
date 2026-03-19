import 'package:sqflite/sqflite.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart';
import '../models/timer_log.dart';
import '../models/user_settings.dart';
import '../models/ramen_entry.dart';

class DatabaseService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'noodle_timer.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE timer_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp TEXT NOT NULL,
            target_time INTEGER NOT NULL,
            actual_time INTEGER NOT NULL,
            diff INTEGER NOT NULL,
            noodle_name TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE user_settings (
            id INTEGER PRIMARY KEY,
            custom_timer_seconds INTEGER DEFAULT 180,
            notify_order_status INTEGER DEFAULT 1,
            notify_deals INTEGER DEFAULT 0,
            display_name TEXT DEFAULT 'Noodle Lover'
          )
        ''');
        await db.execute('''
          CREATE TABLE ramen_entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            rating INTEGER DEFAULT 3,
            comment TEXT DEFAULT '',
            image_uri TEXT DEFAULT '',
            created_at TEXT NOT NULL
          )
        ''');
        await db.insert('user_settings', UserSettings().toMap());
      },
    );
  }

  // Timer Logs
  static Future<void> saveTimerLog(TimerLog log) async {
    final db = await database;
    await db.insert('timer_logs', log.toMap()..remove('id'));
  }

  static Future<List<TimerLog>> getTimerLogs({int limit = 100}) async {
    final db = await database;
    final maps = await db.query('timer_logs',
        orderBy: 'timestamp DESC', limit: limit);
    return maps.map(TimerLog.fromMap).toList();
  }

  // Analytics
  static Future<int> getTotalLogCount() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM timer_logs');
    return result.first['count'] as int;
  }

  static Future<Map<String, dynamic>> getWeeklyStats() async {
    final db = await database;
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final lastWeekStart = weekStart.subtract(const Duration(days: 7));

    final thisWeek = await db.rawQuery(
      "SELECT COUNT(*) as count FROM timer_logs WHERE timestamp >= ?",
      [weekStart.toIso8601String().substring(0, 10)],
    );
    final lastWeek = await db.rawQuery(
      "SELECT COUNT(*) as count FROM timer_logs WHERE timestamp >= ? AND timestamp < ?",
      [
        lastWeekStart.toIso8601String().substring(0, 10),
        weekStart.toIso8601String().substring(0, 10),
      ],
    );

    final thisCount = thisWeek.first['count'] as int;
    final lastCount = lastWeek.first['count'] as int;
    final change =
        lastCount > 0 ? ((thisCount - lastCount) / lastCount * 100).round() : 0;

    return {'count': thisCount, 'change': change};
  }

  static Future<List<int>> getWeeklyChartData() async {
    final db = await database;
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final counts = <int>[];

    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final dayStr = day.toIso8601String().substring(0, 10);
      final nextDayStr =
          day.add(const Duration(days: 1)).toIso8601String().substring(0, 10);
      final result = await db.rawQuery(
        "SELECT COUNT(*) as count FROM timer_logs WHERE timestamp >= ? AND timestamp < ?",
        [dayStr, nextDayStr],
      );
      counts.add(result.first['count'] as int);
    }
    return counts;
  }

  static Future<List<int>> getHourlyDistribution() async {
    final db = await database;
    final counts = List.filled(24, 0);
    final result = await db.rawQuery(
      "SELECT timestamp FROM timer_logs",
    );
    for (final row in result) {
      final ts = DateTime.parse(row['timestamp'] as String);
      counts[ts.hour]++;
    }
    return counts;
  }

  static Future<String> getGuiltLevel() async {
    final db = await database;
    final total = await getTotalLogCount();
    if (total == 0) return 'セーフ';

    final lateNight = await db.rawQuery(
      "SELECT COUNT(*) as count FROM timer_logs WHERE "
      "CAST(strftime('%H', timestamp) AS INTEGER) >= 22 OR "
      "CAST(strftime('%H', timestamp) AS INTEGER) < 4",
    );
    final lateCount = lateNight.first['count'] as int;
    final ratio = lateCount / total;

    if (ratio > 0.4) return 'ヤバめ';
    if (ratio > 0.2) return 'そこそこ';
    return 'セーフ';
  }

  static Future<List<Map<String, dynamic>>> getNoodleRanking(
      {int limit = 5}) async {
    final db = await database;
    return db.rawQuery(
      "SELECT noodle_name, COUNT(*) as count FROM timer_logs "
      "GROUP BY noodle_name ORDER BY count DESC LIMIT ?",
      [limit],
    );
  }

  static Future<double> getAverageDiff() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT AVG(diff) as avg_diff FROM timer_logs');
    return (result.first['avg_diff'] as num?)?.toDouble() ?? 0.0;
  }

  static Future<String> getTendency() async {
    final avg = await getAverageDiff();
    if (avg > 5) return '柔らかめ傾向';
    if (avg < -5) return '硬め傾向';
    return 'ジャスト';
  }

  // Monthly stats (last 12 months)
  static Future<List<Map<String, dynamic>>> getMonthlyChartData() async {
    final db = await database;
    final now = DateTime.now();
    final result = <Map<String, dynamic>>[];

    for (int i = 11; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final nextMonth = DateTime(month.year, month.month + 1, 1);
      final count = await db.rawQuery(
        "SELECT COUNT(*) as count FROM timer_logs WHERE timestamp >= ? AND timestamp < ?",
        [month.toIso8601String().substring(0, 10), nextMonth.toIso8601String().substring(0, 10)],
      );
      result.add({
        'label': '${month.month}月',
        'count': count.first['count'] as int,
      });
    }
    return result;
  }

  // Yearly stats (last 5 years)
  static Future<List<Map<String, dynamic>>> getYearlyChartData() async {
    final db = await database;
    final now = DateTime.now();
    final result = <Map<String, dynamic>>[];

    for (int i = 4; i >= 0; i--) {
      final year = now.year - i;
      final yearStart = DateTime(year, 1, 1);
      final yearEnd = DateTime(year + 1, 1, 1);
      final count = await db.rawQuery(
        "SELECT COUNT(*) as count FROM timer_logs WHERE timestamp >= ? AND timestamp < ?",
        [yearStart.toIso8601String().substring(0, 10), yearEnd.toIso8601String().substring(0, 10)],
      );
      result.add({
        'label': '$year',
        'count': count.first['count'] as int,
      });
    }
    return result;
  }

  // User Settings
  static Future<UserSettings> getUserSettings() async {
    final db = await database;
    final maps = await db.query('user_settings', where: 'id = 1');
    if (maps.isEmpty) return UserSettings();
    return UserSettings.fromMap(maps.first);
  }

  static Future<void> updateUserSettings(UserSettings settings) async {
    final db = await database;
    await db.update('user_settings', settings.toMap(), where: 'id = 1');
  }

  // Ramen Entries
  static Future<void> saveRamenEntry(RamenEntry entry) async {
    final db = await database;
    await db.insert('ramen_entries', entry.toMap()..remove('id'));
  }

  static Future<List<RamenEntry>> getRamenEntries({String? category}) async {
    final db = await database;
    if (category != null && category != 'すべて') {
      final maps = await db.query('ramen_entries',
          where: 'category = ?',
          whereArgs: [category],
          orderBy: 'created_at DESC');
      return maps.map(RamenEntry.fromMap).toList();
    }
    final maps =
        await db.query('ramen_entries', orderBy: 'created_at DESC');
    return maps.map(RamenEntry.fromMap).toList();
  }

  static Future<void> updateRamenEntry(RamenEntry entry) async {
    final db = await database;
    await db.update('ramen_entries', entry.toMap(),
        where: 'id = ?', whereArgs: [entry.id]);
  }

  static Future<void> deleteRamenEntry(int id) async {
    final db = await database;
    await db.delete('ramen_entries', where: 'id = ?', whereArgs: [id]);
  }
}
