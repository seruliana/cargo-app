import 'dart:math';

import 'app_config.dart';

// jin * tarif, buhel tugrug bolgoj duguilna, min 3000
int uneBodoh(double weightKg, {int? tarif}) {
  final une = (weightKg * (tarif ?? AppConfig.kgTarif)).round();
  return max(une, AppConfig.minPrice);
}
