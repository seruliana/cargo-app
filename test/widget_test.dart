import 'package:cargo_app/app.dart';
import 'package:cargo_app/core/app_config.dart';
import 'package:cargo_app/data/local/app_database.dart';
import 'package:cargo_app/screens/admin_home_screen.dart';
import 'package:cargo_app/screens/login_screen.dart';
import 'package:cargo_app/screens/user_home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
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
      CargoApp(key: UniqueKey(), database: db, prefs: prefs),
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
}
