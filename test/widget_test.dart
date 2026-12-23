import 'package:cargo_app/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ачаагүй үед хоосон төлөв харагдана', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    expect(find.text('Ачаа алга'), findsOneWidget);
  });
}
