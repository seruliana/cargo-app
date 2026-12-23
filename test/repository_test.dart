import 'package:cargo_app/core/app_config.dart';
import 'package:cargo_app/core/app_exception.dart';
import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/data/local/app_database.dart';
import 'package:cargo_app/data/local/parcel_dao.dart';
import 'package:cargo_app/data/local/user_dao.dart';
import 'package:cargo_app/data/parcel_repository.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late AuthRepository auth;
  late ParcelDao dao;
  late ParcelRepository parcels;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = await openAppDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    auth = AuthRepository(UserDao(db), await SharedPreferences.getInstance());
    dao = ParcelDao(db);
    parcels = ParcelRepository(dao);
  });

  tearDown(() => db.close());

  Future<AppUser> loginAdmin() =>
      auth.login(AppConfig.adminPhone, AppConfig.adminPassword);
  Future<AppUser> registerBat() =>
      auth.register(name: 'Бат', phone: '99112233', password: 'secret1');

  final throwsApp = throwsA(isA<AppException>());

  test('бэлэн админ нэвтэрнэ, буруу нууц үгээр нэвтрэхгүй', () async {
    expect((await loginAdmin()).isAdmin, isTrue);
    await expectLater(auth.login(AppConfig.adminPhone, 'buruu1'), throwsApp);
  });

  test('бүртгүүлсэн хүн «Хэрэглэгч» ролетой, утас давхардахгүй', () async {
    expect((await registerBat()).role, UserRole.user);
    await expectLater(registerBat(), throwsApp);
  });

  test('нэвтрэлт сэргэнэ, гарсны дараа сэргэхгүй', () async {
    final bat = await registerBat();
    expect((await auth.restore())?.id, bat.id);
    await auth.logout();
    expect(await auth.restore(), isNull);
  });

  test('трак код том үсгээр хадгалагдана, давхардахгүй', () async {
    final bat = await registerBat();
    final p = await parcels.add(bat, trackCode: 'abcd1234', description: 'Ном');
    expect(p.trackCode, 'ABCD1234');
    await expectLater(
      parcels.add(bat, trackCode: 'ABCD1234', description: 'Ном'),
      throwsApp,
    );
    expect((await parcels.myParcels(bat)).length, 1);
  });

  test('төлөв нэг алхам урагшилж түүхэнд бичигдэнэ', () async {
    final bat = await registerBat();
    final admin = await loginAdmin();
    final p = await parcels.add(bat, trackCode: 'ABCD1234', description: 'Ном');

    await expectLater(parcels.advance(bat, p.id), throwsApp);
    final moved = await parcels.advance(admin, p.id);
    expect(moved.status, ParcelStatus.warehouse);
    // jingui bolohoor daraagiin alham bolohgui, history ch nemegdehgui
    await expectLater(parcels.advance(admin, p.id), throwsApp);
    expect((await dao.history(p.id)).map((e) => e.status).toList(), [
      ParcelStatus.registered,
      ParcelStatus.warehouse,
    ]);
  });
}
