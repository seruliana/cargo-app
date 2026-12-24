import 'package:cargo_app/core/router.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

const admin = AppUser(
  id: 1,
  name: 'Админ',
  phone: '99000000',
  role: UserRole.admin,
);
const bat = AppUser(id: 2, name: 'Бат', phone: '99112233', role: UserRole.user);

String? go(String path, AppUser? user, {bool shalgajBaina = false}) =>
    zamShalgah(path, shalgajBaina: shalgajBaina, user: user);

void main() {
  test('нэвтрээгүй хүн зөвхөн нэвтрэх, бүртгүүлэх дэлгэцэд орно', () {
    expect(go(Routes.login, null), isNull);
    expect(go(Routes.register, null), isNull);
    expect(go(Routes.user, null), Routes.login);
    expect(go(Routes.admin, null), Routes.login);
  });

  test('хэрэглэгч админы зам руу орохгүй', () {
    expect(go(Routes.user, bat), isNull);
    expect(go(Routes.admin, bat), Routes.user);
    expect(go('/admin/parcels/1', bat), Routes.user);
  });

  test('админ хэрэглэгчийн зам руу орохгүй', () {
    expect(go(Routes.admin, admin), isNull);
    expect(go(Routes.user, admin), Routes.admin);
  });

  test('нэвтэрсэн хүн нэвтрэх дэлгэц рүү буцахгүй', () {
    expect(go(Routes.login, bat), Routes.user);
    expect(go(Routes.splash, admin), Routes.admin);
  });

  test('session шалгаж дуустал splash дээр хүлээнэ', () {
    expect(go(Routes.admin, null, shalgajBaina: true), Routes.splash);
    expect(go(Routes.splash, null, shalgajBaina: true), isNull);
  });
}
