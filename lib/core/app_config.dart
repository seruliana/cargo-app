// buh togtmol utga end, uurchluh bol zuvhun endees zasna
class AppConfig {
  AppConfig._();

  static const studentCode = '23b1num1396';

  // 1 kg tarif = 2500 + 100 * (oyutnii codnii suuliin tsifr)
  static final int tariffPerKg =
      2500 + 100 * int.parse(studentCode[studentCode.length - 1]);

  static const minPrice = 3000;
  static const maxWeightKg = 1000;

  // db anh uusehed nemegdeh test admin
  static const adminName = 'Админ';
  static const adminPhone = '99000000';
  static const adminPassword = 'admin123';
}
