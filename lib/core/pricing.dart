import 'dart:math';

import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'app_config.dart';

// jin * tarif, buhel tugrug bolgoj duguilna, min 3000
int uneBodoh(double weightKg, {int? tarif}) {
  final une = (weightKg * (tarif ?? AppConfig.kgTarif)).round();
  return max(une, AppConfig.minPrice);
}

// olgoogui achaanuudiin niit tulbur
// jinleegui achaanii une null, tiim bolohoor 0 gej toono
int niitTulbur(List<Parcel> achaanuud) => achaanuud
    .where((p) => p.status != ParcelStatus.delivered)
    .fold(0, (niilber, p) => niilber + (p.price ?? 0));
