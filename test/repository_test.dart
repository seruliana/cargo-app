import 'package:cargo_app/core/app_config.dart';
import 'package:cargo_app/core/app_exception.dart';
import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/data/local/app_database.dart';
import 'package:cargo_app/data/local/parcel_dao.dart';
import 'package:cargo_app/data/local/user_dao.dart';
import 'package:cargo_app/data/parcel_repository.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/parcel.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'fake_cloud.dart';

void main() {
  late Database db;
  late AuthRepository auth;
  late ParcelDao dao;
  late ParcelRepository parcels;
  late FakeCloud cloud;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = await openAppDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    cloud = FakeCloud();
    auth = AuthRepository(
      UserDao(db),
      await SharedPreferences.getInstance(),
      cloud,
    );
    dao = ParcelDao(db);
    parcels = ParcelRepository(dao, UserDao(db), cloud);
  });

  tearDown(() => db.close());

  Future<AppUser> loginAdmin() =>
      auth.login(AppConfig.adminPhone, AppConfig.adminPassword);
  Future<AppUser> registerBat() =>
      auth.register(name: 'Бат', phone: '99112233', password: 'secret1');

  // Firebase deer hen nevtersen n hen-tei ijil baih yostoi
  Future<Parcel> nemeh(
    AppUser hen, {
    required String trackCode,
    required String description,
  }) {
    cloud.uid = hen.uid;
    return parcels.add(hen, trackCode: trackCode, description: description);
  }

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
    final p = await nemeh(bat, trackCode: 'abcd1234', description: 'Ном');
    expect(p.trackCode, 'ABCD1234');
    await expectLater(
      nemeh(bat, trackCode: 'ABCD1234', description: 'Ном'),
      throwsApp,
    );
    expect((await parcels.myParcels(bat)).length, 1);
  });

  test('төлөв нэг алхам урагшилж түүхэнд бичигдэнэ', () async {
    final bat = await registerBat();
    final admin = await loginAdmin();
    final p = await nemeh(bat, trackCode: 'ABCD1234', description: 'Ном');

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
      final p = await nemeh(bat, trackCode: 'ABCD1234', description: 'Ном');
      id = p.id;
      await nemeh(dorj, trackCode: 'XYZ98765', description: 'Гутал');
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
      final p = await nemeh(bat, trackCode: 'ABCD1234', description: 'Ном');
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
      final p2 = await nemeh(dorj, trackCode: 'XYZ98765', description: 'Гутал');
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

  group('Firestore ба SQLite', () {
    late AppUser bat;

    setUp(() async {
      bat = await registerBat();
      await nemeh(bat, trackCode: 'ABCD1234', description: 'Ном');
    });

    test('интернэтгүй үед бичсэн нь хоёр талд орно', () async {
      cloud.offline = true;
      final id = (await parcels.myParcels(bat)).single.id;
      await nemeh(bat, trackCode: 'NEWCODE99', description: 'Гутал');
      await parcels.delete(bat, id);
      expect((await parcels.myParcels(bat)).single.trackCode, 'NEWCODE99');
      expect(cloud.achaanuud.keys, ['NEWCODE99']);
    });

    test('Firebase session байхгүй бол хаана ч бичихгүй', () async {
      await cloud.logout();
      await expectLater(
        parcels.add(bat, trackCode: 'NEWCODE99', description: 'Гутал'),
        throwsApp,
      );
      expect((await parcels.myParcels(bat)).single.trackCode, 'ABCD1234');
    });

    test('серверт байгаа бусдын код бол SQLite өөрчлөгдөхгүй', () async {
      await cloud.add(trackCode: 'NEWCODE99', description: 'Гутал');
      final id = (await parcels.myParcels(bat)).single.id;
      cloud.achaanuud['XYZ98765'] = (
        trackCode: 'XYZ98765',
        ownerUid: 'busad',
        description: 'Гутал',
        status: ParcelStatus.registered,
        weightKg: null,
        price: null,
        tuuh: {ParcelStatus.registered: DateTime.now()},
      );
      await expectLater(
        parcels.update(bat, id, trackCode: 'XYZ98765', description: 'Ном'),
        throwsApp,
      );
      expect(
        (await parcels.detail(bat, id)).achaa.parcel.trackCode,
        'ABCD1234',
      );
    });

    test('өөр утсанд хийсэн өөрчлөлт өөрөө ирнэ', () async {
      final sub = parcels.sonsoh(bat).listen((_) {});
      addTearDown(sub.cancel);
      await parcels.shinechlegdsen.first;
      final id = (await parcels.myParcels(bat)).single.id;
      // ene utsiig toirch, uur utasnaas uurchilsun met
      await cloud.changeStatus('ABCD1234', ParcelStatus.warehouse);
      await cloud.setWeight('ABCD1234', jin: 2, une: 6200);
      await cloud.add(trackCode: 'NEWCODE99', description: 'Гутал');
      await parcels.shinechlegdsen
          .asyncMap((_) => parcels.myParcels(bat))
          .firstWhere((l) => l.length == 2);

      final p = (await parcels.myParcels(bat)).last;
      expect(p.id, id, reason: 'id хэвээр');
      expect(p.status, ParcelStatus.warehouse);
      expect(p.price, 6200);
      expect((await dao.history(id)).map((e) => e.status).toList(), [
        ParcelStatus.registered,
        ParcelStatus.warehouse,
      ]);

      await cloud.delete('NEWCODE99');
      await parcels.shinechlegdsen.first;
      expect((await parcels.myParcels(bat)).single.id, id);
    });

    test('шинэ утсанд админ бүх ачаа, эзнийг нь татна', () async {
      // SQLite-iig hooson bolgovol shine utastai adil
      await db.delete('parcels');
      await db.delete('users', where: "role = 'user'");
      final admin = await loginAdmin();
      expect(await parcels.search(admin), isEmpty);
      await parcels.sonsoh(admin).first;
      final e = (await parcels.search(admin)).single;
      expect(e.ezniiNer, 'Бат');
      expect(e.ezniiUtas, '99112233');
    });

    test('интернэтгүй үед өмнө нэвтэрсэн хүн hash-аар нэвтэрнэ', () async {
      await auth.logout();
      cloud.offline = true;
      await expectLater(auth.login('99112233', 'buruu12'), throwsApp);
      await expectLater(auth.login('88001122', 'secret1'), throwsApp);
      expect((await auth.login('99112233', 'secret1')).id, bat.id);
    });
  });
}
