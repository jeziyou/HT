import 'package:sqflite/sqflite.dart';
import '../models/training_content.dart';
import '../database/database_helper.dart';

class TrainingContentDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// 获取指定模块、子模块、难度的训练内容
  Future<List<TrainingContent>> getByFilters({
    required String module,
    required String subModule,
    required int difficulty,
  }) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'training_contents',
      where: 'module = ? AND sub_module = ? AND difficulty = ?',
      whereArgs: [module, subModule, difficulty],
    );
    return results.map((e) => TrainingContent.fromMap(e)).toList();
  }

  /// 随机获取 N 条内容
  Future<List<TrainingContent>> getRandomByFilters({
    required String module,
    required String subModule,
    required int difficulty,
    int limit = 5,
  }) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery(
      'SELECT * FROM training_contents WHERE module = ? AND sub_module = ? AND difficulty = ? ORDER BY RANDOM() LIMIT ?',
      [module, subModule, difficulty, limit],
    );
    return results.map((e) => TrainingContent.fromMap(e)).toList();
  }

  /// 获取某难度下内容总数
  Future<int> getCount({
    required String module,
    required String subModule,
    required int difficulty,
  }) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM training_contents WHERE module = ? AND sub_module = ? AND difficulty = ?',
      [module, subModule, difficulty],
    );
    return result.first['cnt'] as int;
  }

  Future<void> insert(TrainingContent content) async {
    final db = await _dbHelper.database;
    await db.insert('training_contents', content.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }
}