import 'package:sqflite/sqflite.dart';
import '../models/assessment_result.dart';
import '../database/database_helper.dart';

class AssessmentResultDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<void> insert(AssessmentResult result) async {
    final db = await _dbHelper.database;
    await db.insert('assessment_results', result.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<AssessmentResult>> getByUser(String userId, {int limit = 10}) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'assessment_results',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'assessed_at DESC',
      limit: limit,
    );
    return results.map((e) => AssessmentResult.fromMap(e)).toList();
  }

  Future<AssessmentResult?> getLatest(String userId) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'assessment_results',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'assessed_at DESC',
      limit: 1,
    );
    if (results.isEmpty) return null;
    return AssessmentResult.fromMap(results.first);
  }
}