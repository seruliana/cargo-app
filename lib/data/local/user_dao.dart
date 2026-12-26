import 'package:sqflite/sqflite.dart';

import '../../models/app_user.dart';
import '../cloud/cloud_store.dart';

// users table-iin SQL
class UserDao {
  UserDao(this._db);

  final Database _db;

  // Firebase-ees irsen hereglegchiig hadgalna, baival shinechilne
  // hash null bol huuchin hash heveer uldene
  Future<int> save(CloudUser u, {String? passwordHash}) {
    return _db.transaction((txn) async {
      final utguud = {
        'uid': u.uid,
        'name': u.name,
        'phone': u.phone,
        'role': u.role.name,
        'password_hash': ?passwordHash,
      };
      final rows = await txn.query(
        'users',
        columns: ['id'],
        where: 'phone = ?',
        whereArgs: [u.phone],
      );
      if (rows.isEmpty) {
        return txn.insert('users', {
          // hooson hash-aar nevtrehgui, busad hunii password-iig medehgui
          'password_hash': '',
          ...utguud,
          'created_at': DateTime.now().toIso8601String(),
        });
      }
      final id = rows.first['id'] as int;
      await txn.update('users', utguud, where: 'id = ?', whereArgs: [id]);
      return id;
    });
  }

  Future<Set<String>> uids() async {
    final rows = await _db.query(
      'users',
      columns: ['uid'],
      where: 'uid IS NOT NULL',
    );
    return {for (final r in rows) r['uid'] as String};
  }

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
