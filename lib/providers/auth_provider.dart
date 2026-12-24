import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../models/app_user.dart';

// nevtersen hereglegchiin tuluv, router bas delgetsuud eniig sonsono
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  AppUser? _hereglegch;
  bool _shalgajBaina = true;

  // null bol nevtreegui
  AppUser? get hereglegch => _hereglegch;

  // app neegdeed hadgalsan session-iig shalgaj duusaagui uye
  bool get shalgajBaina => _shalgajBaina;

  // app neegdehed neg udaa duudna
  Future<void> restore() async {
    try {
      _hereglegch = await _repository.restore();
    } catch (e) {
      // session unshij chadahgui bol login ruu yavuulna
      debugPrint('session restore: $e');
    }
    _shalgajBaina = false;
    notifyListeners();
  }

  // buruu bol AppException shidne, delgets n barij haruulna
  Future<void> login(String phone, String password) async {
    _hereglegch = await _repository.login(phone, password);
    notifyListeners();
  }

  // burtguulsnii daraa shuud nevtersen bolno
  Future<void> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    _hereglegch = await _repository.register(
      name: name,
      phone: phone,
      password: password,
    );
    notifyListeners();
  }

  Future<void> logout() async {
    await _repository.logout();
    _hereglegch = null;
    notifyListeners();
  }
}
