import 'package:material_ui/material_ui.dart';

// app-iin 4 undsen ungu, uurchluh bol zuvhun endees zasna
class Ungu {
  Ungu._();

  static const yagaan = Color(0xFFD946A5);
  static const todYagaan = Color(0xFFFF3B8D);
  static const ulaanYagaan = Color(0xFFFF4A78);
  static const ulbarShar = Color(0xFFE04E26);

  // jijig text-d zoriulsan baraan yagaan, tsagaan deer todorhoi unshigdana
  static const baraanYagaan = Color(0xFFA32576);

  // AppBar-iin deveesger, 4 ungu daraallaaraa
  static const shiljilt = LinearGradient(
    colors: [yagaan, todYagaan, ulaanYagaan, ulbarShar],
  );
}

ThemeData appTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Ungu.yagaan).copyWith(
    primary: Ungu.yagaan,
    secondary: Ungu.todYagaan,
    tertiary: Ungu.ulbarShar,
    surface: Colors.white,
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
    floatingLabelStyle: TextStyle(color: Ungu.baraanYagaan),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: Ungu.ulbarShar,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(52),
      // tsagaan useg ulbar shar deer unshigdahuits tom, bold
      textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: Ungu.baraanYagaan),
  ),
);
