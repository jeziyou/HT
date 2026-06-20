import 'package:sqflite/sqflite.dart';
import '../models/training_record.dart';
import '../database/database_helper.dart';

class TrainingRecordDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<void> insert(TrainingRecord record) async {
    final db = await _dbHelper.database;
    await db.insert('training_records', record.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// 获取最近 N 条记录（用于难度自适应）
  Future<List<TrainingRecord>> getRecentBySubModule({
    required String userId,
    required String module,
    required String subModule,
    int limit = 5,
  }) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'training_records',
      where: 'user_id = ? AND module = ? AND sub_module = ?',
      whereArgs: [userId, module, subModule],
      orderBy: 'completed_at DESC',
      limit: limit,
    );
    return results.map((e) => TrainingRecord.fromMap(e)).toList();
  }

  /// 获取今日训练记录
  Future<List<TrainingRecord>> getTodayRecords(String userId) async {
    final db = await _dbHelper.database;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final results = await db.query(
      'training_records',
      where: 'user_id = ? AND completed_at >= ?',
      whereArgs: [userId, '$today 00:00:00'],
      orderBy: 'completed_at DESC',
    );
    return results.map((e) => TrainingRecord.fromMap(e)).toList();
  }

  /// 获取今日总训练时长（秒）
  Future<int> getTodayTotalDuration(String userId) async {
    final db = await _dbHelper.database;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final result = await db.rawQuery(
      'SELECT SUM(duration_sec) as total FROM training_records WHERE user_id = ? AND completed_at >= ?',
      [userId, '$today 00:00:00'],
    );
    return (result.first['total'] as int?) ?? 0;
  }

  /// 获取最近 7 天正确率趋势
  Future<List<Map<String, dynamic>>> getWeeklyAccuracyTrend(String userId) async {
    final db = await _dbHelper.database;
    final sevenDaysAgo = DateTime.now()
        .subtract(const Duration(days: 7))
        .toIso8601String()
        .substring(0, 10);

    final results = await db.rawQuery('''
      SELECT 
        substr(completed_at, 1, 10) as date,
        module,
        AVG(accuracy) as avg_accuracy,
        COUNT(*) as session_count
      FROM training_records
      WHERE user_id = ? AND completed_at >= ?
      GROUP BY date, module
      ORDER BY date ASC
    ''', [userId, '$sevenDaysAgo 00:00:00']);

    return results;
  }

  /// 获取各模块统计
  Future<List<Map<String, dynamic>>> getModuleStats(
      String userId, String startDate, String endDate) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery('''
      SELECT 
        module,
        AVG(accuracy) as avg_accuracy,
        AVG(score) as avg_score,
        SUM(duration_sec) as total_duration,
        COUNT(*) as session_count
      FROM training_records
      WHERE user_id = ? AND completed_at >= ? AND completed_at <= ?
      GROUP BY module
    ''', [userId, startDate, endDate]);

    return results;
  }

  /// 清除多余记录（保留最近 1000 条）
  Future<void> pruneOldRecords(String userId) async {
    final db = await _dbHelper.database;
    await db.rawDelete('''
      DELETE FROM training_records 
      WHERE user_id = ? AND id NOT IN (
        SELECT id FROM training_records 
        WHERE user_id = ? 
        ORDER BY completed_at DESC 
        LIMIT 1000
      )
    ''', [userId, userId]);
  }
}