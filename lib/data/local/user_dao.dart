import 'package:sqflite/sqflite.dart';

import '../../models/app_user.dart';

// users table-iin SQL
class UserDao {
  UserDao(this._db);

  final Database _db;

  Future<int> insert({
    required String name,
    required String phone,
    required String passwordHash,
    required UserRole role,
  }) => _db.insert('users', {
    'name': name,
    'phone': phone,
    'password_hash': passwordHash,
    'role': role.name,
    'created_at': DateTime.now().toIso8601String(),
  });

  Future<AppUser?> findById(int id) async {
    final rows = await _db.query('users', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  // login shalgahad hash heregtei
  Future<({AppUser user, String passwordHash})?> findByPhone(
    String phone,
  ) async {
    final rows = await _db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone],
    );
    if (rows.isEmpty) return null;
    return (
      user: AppUser.fromMap(rows.first),
      passwordHash: rows.first['password_hash'] as String,
    );
  }
}
