import 'package:sqflite/sqflite.dart';
import '../models/user.dart';
import '../database/database_helper.dart';

class UserDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<User?> getById(String id) async {
    final db = await _dbHelper.database;
    final results = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return User.fromMap(results.first);
  }

  Future<User?> getFirst() async {
    final db = await _dbHelper.database;
    final results = await db.query('users', limit: 1);
    if (results.isEmpty) return null;
    return User.fromMap(results.first);
  }

  Future<void> insert(User user) async {
    final db = await _dbHelper.database;
    await db.insert('users', user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> update(User user) async {
    final db = await _dbHelper.database;
    await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<void> updateLevels({
    required String userId,
    int? languageLevel,
    int? socialLevel,
    int? cognitiveLevel,
  }) async {
    final db = await _dbHelper.database;
    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (languageLevel != null) updates['language_level'] = languageLevel;
    if (socialLevel != null) updates['social_level'] = socialLevel;
    if (cognitiveLevel != null) updates['cognitive_level'] = cognitiveLevel;

    await db.update('users', updates, where: 'id = ?', whereArgs: [userId]);
  }

  Future<bool> verifyPin(String userId, String pinHash) async {
    final user = await getById(userId);
    if (user == null) return false;
    return user.pinHash == pinHash;
  }
}