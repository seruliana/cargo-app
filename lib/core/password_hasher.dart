import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

// password-iig PBKDF2-HMAC-SHA256-aar hash hiine
// salt: ijil password-toi 2 hunii hash uur garna
// iterations: password taahiig udaashruulna
// hadgalah helber: iterations:salt:hash (base64)
class PasswordHasher {
  const PasswordHasher({this.iterations = 10000});

  final int iterations;

  String hash(String password) {
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final key = _derive(password, salt, iterations);
    return '$iterations:${base64Encode(salt)}:${base64Encode(key)}';
  }

  // hadgalsan salt-aar dahin hash hiigeed haritsuulna
  bool verify(String password, String stored) {
    final parts = stored.split(':');
    if (parts.length != 3) return false;
    final key = _derive(password, base64Decode(parts[1]), int.parse(parts[0]));
    return base64Encode(key) == parts[2];
  }

  // PBKDF2-iin ehnii block, 32 byte hangalttai
  List<int> _derive(String password, List<int> salt, int rounds) {
    final hmac = Hmac(sha256, utf8.encode(password));
    var u = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final result = Uint8List.fromList(u);
    for (var i = 1; i < rounds; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return result;
  }
}
