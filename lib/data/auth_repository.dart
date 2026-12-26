import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_exception.dart';
import '../core/password_hasher.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import 'cloud/cloud_store.dart';
import 'local/user_dao.dart';

// burtguuleh, nevtreh, garah, session sergeeh
class AuthRepository {
  AuthRepository(
    this._users,
    this._prefs,
    this._cloud, {
    this.hasher = const PasswordHasher(),
  });

  static const _sessionKey = 'user_id';

  final UserDao _users;
  final SharedPreferences _prefs;
  final CloudStore _cloud;
  final PasswordHasher hasher;

  // app-aas burtguulsen hun urgelj user role-toi
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final aldaa =
        validateName(name) ??
        validatePhone(phone) ??
        validatePassword(password);
    if (aldaa != null) throw AppException(aldaa);
    final user = await _cloud.register(
      name: name.trim(),
      phone: phone.trim(),
      password: password,
    );
    return _nevtruuleh(user, password);
  }

  Future<AppUser> login(String phone, String password) async {
    try {
      return await _nevtruuleh(
        await _cloud.login(phone.trim(), password),
        password,
      );
    } on OfflineException {
      return _offlineLogin(phone.trim(), password);
    }
  }

  // SQLite-d hash-tai n hadgalaad session neene
  Future<AppUser> _nevtruuleh(CloudUser user, String password) async {
    final id = await _users.save(user, passwordHash: hasher.hash(password));
    await _prefs.setInt(_sessionKey, id);
    return (await _users.findById(id))!;
  }

  // internetgui uyed: ene utsan deer umnu n nevtersen hun hash-aar nevterne
  Future<AppUser> _offlineLogin(String phone, String password) async {
    final oldson = await _users.findByPhone(phone);
    if (oldson == null || !hasher.verify(password, oldson.passwordHash)) {
      throw const AppException(
        'Интернэтгүй байна. Утас, нууц үг эсвэл холболтоо шалгана уу',
      );
    }
    await _prefs.setInt(_sessionKey, oldson.user.id);
    return oldson.user;
  }

  // role-iig prefs-ees bish db-ees unshina
  Future<AppUser?> restore() async {
    final id = _prefs.getInt(_sessionKey);
    return id == null ? null : _users.findById(id);
  }

  Future<void> logout() async {
    await _cloud.logout();
    await _prefs.remove(_sessionKey);
  }
}
