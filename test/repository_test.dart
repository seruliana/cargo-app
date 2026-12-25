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

  group('засах, устгах', () {
    late AppUser bat, dorj, admin;
    late int id;

    setUp(() async {
      bat = await registerBat();
      dorj = await auth.register(
        name: 'Дорж',
        phone: '88001122',
        password: 'secret1',
      );
      admin = await loginAdmin();
      final p = await parcels.add(
        bat,
        trackCode: 'ABCD1234',
        description: 'Ном',
      );
      id = p.id;
      await parcels.add(dorj, trackCode: 'XYZ98765', description: 'Гутал');
    });

    Future<void> zasah(AppUser hen, String trackCode) =>
        parcels.update(hen, id, trackCode: trackCode, description: 'Дэвтэр');

    test('эзэн нь засна, өөрийн кодоо хэвээр үлдээж болно', () async {
      await zasah(bat, 'abcd1234');
      await zasah(bat, 'newcode99');
      final p = (await parcels.myParcels(bat)).single;
      expect(p.trackCode, 'NEWCODE99');
      expect(p.description, 'Дэвтэр');
    });

    test('бусдын ачаа, давхар код, буруу код засагдахгүй', () async {
      await expectLater(zasah(dorj, 'NEWCODE99'), throwsApp);
      await expectLater(zasah(admin, 'NEWCODE99'), throwsApp);
      await expectLater(zasah(bat, 'XYZ98765'), throwsApp);
      await expectLater(zasah(bat, 'abc'), throwsApp);
      expect((await parcels.myParcels(bat)).single.trackCode, 'ABCD1234');
    });

    test('эзэн нь устгахад түүх нь хамт устна', () async {
      await expectLater(parcels.delete(dorj, id), throwsApp);
      await expectLater(parcels.delete(admin, id), throwsApp);
      await parcels.delete(bat, id);
      expect(await parcels.myParcels(bat), isEmpty);
      expect(await dao.history(id), isEmpty);
    });

    test('агуулахад ирсний дараа засах, устгах боломжгүй', () async {
      await parcels.advance(admin, id);
      await expectLater(zasah(bat, 'NEWCODE99'), throwsApp);
      await expectLater(parcels.delete(bat, id), throwsApp);
      // durem shalgasnii daraa tuluv soligdson ch SQL uuruu hamgaalna
      expect(await dao.delete(id), isFalse);
      expect((await parcels.myParcels(bat)).length, 1);
    });
  });

  group('админы үйлдэл', () {
    late AppUser bat, admin;
    late int id;

    setUp(() async {
      bat = await registerBat();
      admin = await loginAdmin();
      final p = await parcels.add(
        bat,
        trackCode: 'ABCD1234',
        description: 'Ном',
      );
      id = p.id;
    });

    test('жин зөвхөн «Агуулахад ирсэн» төлөвт, үнэ өөрөө бодогдоно', () async {
      await expectLater(parcels.setWeight(admin, id, '2'), throwsApp);
      await parcels.advance(admin, id);
      await expectLater(parcels.setWeight(bat, id, '2'), throwsApp);
      await expectLater(parcels.setWeight(admin, id, '0'), throwsApp);
      await expectLater(parcels.setWeight(admin, id, '1001'), throwsApp);

      final p = await parcels.setWeight(admin, id, '2,5');
      expect(p.weightKg, 2.5);
      expect(p.price, 7750);

      await parcels.advance(admin, id);
      await expectLater(parcels.setWeight(admin, id, '3'), throwsApp);
    });

    test('трак код, утсаар хайж, төлвөөр шүүнэ', () async {
      final dorj = await auth.register(
        name: 'Дорж',
        phone: '88001122',
        password: 'secret1',
      );
      final p2 = await parcels.add(
        dorj,
        trackCode: 'XYZ98765',
        description: 'Гутал',
      );
      await parcels.advance(admin, p2.id);

      Future<List<String>> haih({
        String hailt = '',
        ParcelStatus? tuluv,
      }) async => (await parcels.search(
        admin,
        hailt: hailt,
        tuluv: tuluv,
      )).map((e) => e.parcel.trackCode).toList();

      expect(await haih(), ['XYZ98765', 'ABCD1234']);
      expect(await haih(hailt: ' abcd '), ['ABCD1234']);
      expect(await haih(hailt: '8800'), ['XYZ98765']);
      expect(await haih(tuluv: ParcelStatus.warehouse), ['XYZ98765']);
      expect(await haih(hailt: 'abcd', tuluv: ParcelStatus.warehouse), isEmpty);
      // % n LIKE-iin tusgai temdegt, engiin temdegt shig haina
      expect(await haih(hailt: '%'), isEmpty);
      expect(await haih(hailt: "' OR 1=1 --"), isEmpty);

      final olson = (await parcels.search(admin, hailt: '8800')).single;
      expect(olson.ezniiNer, 'Дорж');
      expect(olson.ezniiUtas, '88001122');

      final too = await parcels.countByStatus(admin);
      expect(too[ParcelStatus.registered], 1);
      expect(too[ParcelStatus.warehouse], 1);
      expect(too[ParcelStatus.delivered], 0);
    });

    test('хэрэглэгч бүх ачааг болон бусдын ачааг харахгүй', () async {
      final dorj = await auth.register(
        name: 'Дорж',
        phone: '88001122',
        password: 'secret1',
      );
      await expectLater(parcels.search(bat), throwsApp);
      await expectLater(parcels.countByStatus(bat), throwsApp);
      await expectLater(parcels.detail(dorj, id), throwsApp);
      expect((await parcels.detail(bat, id)).tuuh.length, 1);
    });
  });
}
