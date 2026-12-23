import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' show DatabaseException;

import '../core/app_exception.dart';
import '../core/password_hasher.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import 'local/user_dao.dart';

// burtguuleh, nevtreh, garah, session sergeeh
class AuthRepository {
  AuthRepository(
    this._users,
    this._prefs, {
    this.hasher = const PasswordHasher(),
  });

  static const _sessionKey = 'user_id';

  final UserDao _users;
  final SharedPreferences _prefs;
  final PasswordHasher hasher;

  // app-aas burtguulsen hun urgelj user role-toi
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final error =
        validateName(name) ??
        validatePhone(phone) ??
        validatePassword(password);
    if (error != null) throw AppException(error);
    try {
      final id = await _users.insert(
        name: name.trim(),
        phone: phone.trim(),
        passwordHash: hasher.hash(password),
        role: UserRole.user,
      );
      await _prefs.setInt(_sessionKey, id);
      return (await _users.findById(id))!;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException('Энэ утас бүртгэлтэй байна');
      }
      rethrow;
    }
  }

  Future<AppUser> login(String phone, String password) async {
    final found = await _users.findByPhone(phone.trim());
    if (found == null || !hasher.verify(password, found.passwordHash)) {
      // ali n buruug helehgui, burtgeltei utas taah bolomj ugnu
      throw const AppException('Утас эсвэл нууц үг буруу');
    }
    await _prefs.setInt(_sessionKey, found.user.id);
    return found.user;
  }

  // role-iig prefs-ees bish db-ees unshina
  Future<AppUser?> restore() async {
    final id = _prefs.getInt(_sessionKey);
    return id == null ? null : _users.findById(id);
  }

  Future<void> logout() => _prefs.remove(_sessionKey);
}
