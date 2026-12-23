import 'dart:math';

import 'app_config.dart';

// jin * tarif, buhel tugrug bolgoj duguilna, min 3000
int calculatePrice(double weightKg, {int? tariff}) {
  final price = (weightKg * (tariff ?? AppConfig.tariffPerKg)).round();
  return max(price, AppConfig.minPrice);
}
