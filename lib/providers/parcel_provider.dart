import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import 'achaalagch_provider.dart';

typedef AchaaDelgerengui = ({EzentelParcel achaa, List<StatusEntry> tuuh});

// delgerengui: neg achaa ba tuuh, user admin 2uulaa ashiglana
class ParcelProvider extends AchaalagchProvider<AchaaDelgerengui> {
  ParcelProvider(this.repository, this.hen, this.parcelId) {
    // neelttei baih zuur uur hun uurchilvul delgets shinechlegdene
    _sonsogch = repository.shinechlegdsen.listen((_) => achaalah());
  }

  late final StreamSubscription<void> _sonsogch;

  @protected
  final ParcelRepository repository;
  @protected
  final AppUser hen;
  final int parcelId;

  @override
  Future<AchaaDelgerengui> unshih() => repository.detail(hen, parcelId);

  @override
  void dispose() {
    _sonsogch.cancel();
    super.dispose();
  }
}
