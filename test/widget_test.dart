import 'package:cargo_app/app.dart';
import 'package:cargo_app/core/app_config.dart';
import 'package:cargo_app/data/local/app_database.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:cargo_app/screens/admin_home_screen.dart';
import 'package:cargo_app/screens/login_screen.dart';
import 'package:cargo_app/screens/user_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'fake_cloud.dart';

void main() {
  late Database db;
  late SharedPreferences prefs;
  late FakeCloud cloud;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cloud = FakeCloud();
    prefs = await SharedPreferences.getInstance();
    // NoIsolate: testWidgets-iin huurmag tsag dotor db hariu ugnu
    db = await openAppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  Future<void> openApp(WidgetTester tester) async {
    // key uur bolohoor app shineer neegdsentei adil
    await tester.pumpWidget(
      CargoApp(key: UniqueKey(), database: db, prefs: prefs, cloud: cloud),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String label, String value) =>
      tester.enterText(find.widgetWithText(TextFormField, label), value);

  Future<void> submit(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(FilledButton, label));
    await tester.pumpAndSettle();
  }

  Future<void> register(WidgetTester tester) async {
    await tester.tap(find.text('Бүртгэлгүй юу? Бүртгүүлэх'));
    await tester.pumpAndSettle();
    await fill(tester, 'Нэр', 'Бат');
    await fill(tester, 'Утас', '99112233');
    await fill(tester, 'Нууц үг', 'secret1');
    await submit(tester, 'Бүртгүүлэх');
  }

  testWidgets('буруу нууц үгэнд мессеж, зөв бол админы нүүр', (tester) async {
    await openApp(tester);
    await fill(tester, 'Утас', AppConfig.adminPhone);
    await fill(tester, 'Нууц үг', 'buruu1');
    await submit(tester, 'Нэвтрэх');
    expect(find.text('Утас эсвэл нууц үг буруу'), findsOneWidget);

    await fill(tester, 'Нууц үг', AppConfig.adminPassword);
    await submit(tester, 'Нэвтрэх');
    expect(find.byType(AdminHomeScreen), findsOneWidget);
  });

  testWidgets('бүртгүүлээд админы зам руу орж чадахгүй', (tester) async {
    await openApp(tester);
    await register(tester);
    expect(find.byType(UserHomeScreen), findsOneWidget);

    tester.element(find.byType(UserHomeScreen)).go('/admin');
    await tester.pumpAndSettle();
    expect(find.byType(AdminHomeScreen), findsNothing);
    expect(find.byType(UserHomeScreen), findsOneWidget);
  });

  testWidgets('дахин нээхэд нэвтэрсэн хэвээр, гарвал нэвтрэх дэлгэц', (
    tester,
  ) async {
    await openApp(tester);
    await register(tester);

    await openApp(tester);
    expect(find.byType(UserHomeScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Гарах'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await openApp(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('давхар утас, буруу талбарын алдаа харагдана', (tester) async {
    await openApp(tester);
    await register(tester);
    await tester.tap(find.byTooltip('Гарах'));
    await tester.pumpAndSettle();
    await register(tester);
    expect(find.text('Энэ утас бүртгэлтэй байна'), findsOneWidget);

    await fill(tester, 'Утас', '123');
    await submit(tester, 'Бүртгүүлэх');
    expect(find.text('Утас 8 оронтой, 6–9-өөр эхэлнэ'), findsOneWidget);
  });

  testWidgets('бүтэн урсгал: ачаа нэмэхээс олгох хүртэл', (tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await openApp(tester);
    await register(tester);
    expect(find.text('Ачаа алга'), findsOneWidget);
    await tester.tap(find.byTooltip('Ачаа нэмэх'));
    await tester.pumpAndSettle();
    await fill(tester, 'Трак код', 'abcd1234');
    await fill(tester, 'Барааны тайлбар', 'Ном');
    await submit(tester, 'Нэмэх');
    expect(find.text('ABCD1234'), findsOneWidget);
    await tester.tap(find.byTooltip('Гарах'));
    await tester.pumpAndSettle();

    await fill(tester, 'Утас', AppConfig.adminPhone);
    await fill(tester, 'Нууц үг', AppConfig.adminPassword);
    await submit(tester, 'Нэвтрэх');
    expect(find.text('Бат · 99112233'), findsOneWidget);
    expect(find.text('Бүртгүүлсэн: 1'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'baihgui');
    await tester.pumpAndSettle();
    expect(find.text('Илэрц олдсонгүй'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '9911');
    await tester.pumpAndSettle();
    await tester.tap(find.text('ABCD1234'));
    await tester.pumpAndSettle();

    Future<void> uragshluulah(String tuluv) async {
      await submit(tester, '«$tuluv» болгох');
      await tester.tap(find.text('Тийм'));
      await tester.pumpAndSettle();
    }

    await uragshluulah('Агуулахад ирсэн');
    // jingui bol teevert garahgui, aldaa haragdana
    await uragshluulah('Тээвэрлэж байна');
    expect(find.text('Эхлээд жинг бүртгэнэ үү'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await fill(tester, 'Жин (кг)', '2');
    await submit(tester, 'Жин бүртгэх');
    expect(find.text('Үнэ: 6,200₮'), findsOneWidget);

    await uragshluulah('Тээвэрлэж байна');
    await uragshluulah('УБ-д ирсэн');
    await uragshluulah('Олгосон');
    expect(find.text('Ачааг олгосон'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Олгосон: 1'), findsOneWidget);
    expect(find.text('6,200₮'), findsOneWidget);
  });

  testWidgets('хэрэглэгч ачаагаа засаад устгана', (tester) async {
    await openApp(tester);
    await register(tester);
    await tester.tap(find.byTooltip('Ачаа нэмэх'));
    await tester.pumpAndSettle();
    await fill(tester, 'Трак код', 'abcd1234');
    await fill(tester, 'Барааны тайлбар', 'Ном');
    await submit(tester, 'Нэмэх');
    expect(find.text('0₮'), findsOneWidget);

    await tester.tap(find.text('ABCD1234'));
    await tester.pumpAndSettle();
    expect(find.text('Төлөвийн түүх'), findsOneWidget);
    await submit(tester, 'Засах');
    await fill(tester, 'Барааны тайлбар', 'Дэвтэр');
    await submit(tester, 'Хадгалах');
    expect(find.text('Төлөвийн түүх'), findsOneWidget);
    expect(find.text('Дэвтэр'), findsOneWidget);

    Future<void> ustgah(String hariu) async {
      await tester.tap(find.text('Устгах'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(hariu));
      await tester.pumpAndSettle();
    }

    await ustgah('Үгүй');
    expect(find.text('Дэвтэр'), findsOneWidget);
    await ustgah('Тийм');
    expect(find.text('Ачаа алга'), findsOneWidget);
  });

  testWidgets('өөр утасны өөрчлөлт товч даралгүй харагдана', (tester) async {
    await openApp(tester);
    await register(tester);
    await cloud.add(trackCode: 'ABCD1234', description: 'Ном');
    await tester.pumpAndSettle();
    await tester.tap(find.text('ABCD1234'));
    await tester.pumpAndSettle();
    expect(find.text('Засах'), findsOneWidget);

    // delgerengui neelttei baihad admin huleej avsan
    await cloud.changeStatus('ABCD1234', ParcelStatus.warehouse);
    await tester.pumpAndSettle();
    expect(find.text('Засах'), findsNothing);
  });

  testWidgets('интернэтгүй үед нэмж болно, татгалзвал мэдэгдэнэ', (
    tester,
  ) async {
    await openApp(tester);
    await register(tester);
    cloud.offline = true;
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.textContaining('Интернэтгүй байна'), findsOneWidget);

    await tester.tap(find.byTooltip('Ачаа нэмэх'));
    await tester.pumpAndSettle();
    await fill(tester, 'Трак код', 'abcd1234');
    await fill(tester, 'Барааны тайлбар', 'Ном');
    await submit(tester, 'Нэмэх');
    expect(find.text('ABCD1234'), findsOneWidget);

    cloud.offline = false;
    cloud.tatgalzah('ABCD1234');
    await tester.pumpAndSettle();
    expect(find.textContaining('Интернэтгүй байна'), findsNothing);
    expect(find.text('ABCD1234'), findsNothing);
    expect(find.textContaining('Хадгалагдсангүй'), findsOneWidget);
    await tester.tap(find.byTooltip('Хаах'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Хадгалагдсангүй'), findsNothing);
  });
}
