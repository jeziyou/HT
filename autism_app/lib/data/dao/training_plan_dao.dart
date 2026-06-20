import 'package:sqflite/sqflite.dart';
import '../models/training_plan.dart';
import '../database/database_helper.dart';

class TrainingPlanDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<TrainingPlan>> getByUser(String userId) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'training_plans',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'day_of_week, module',
    );
    return results.map((e) => TrainingPlan.fromMap(e)).toList();
  }

  Future<List<TrainingPlan>> getByDay(String userId, int dayOfWeek) async {
    final db = await _dbHelper.database;
    final results = await db.query(
      'training_plans',
      where: 'user_id = ? AND day_of_week = ? AND is_active = 1',
      whereArgs: [userId, dayOfWeek],
    );
    return results.map((e) => TrainingPlan.fromMap(e)).toList();
  }

  Future<void> insert(TrainingPlan plan) async {
    final db = await _dbHelper.database;
    await db.insert('training_plans', plan.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> update(TrainingPlan plan) async {
    final db = await _dbHelper.database;
    await db.update('training_plans', plan.toMap(),
        where: 'id = ?', whereArgs: [plan.id]);
  }

  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.delete('training_plans', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleActive(String id, bool isActive) async {
    final db = await _dbHelper.database;
    await db.update(
      'training_plans',
      {'is_active': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}