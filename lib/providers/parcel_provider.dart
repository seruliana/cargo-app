import 'package:flutter/foundation.dart';

import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import 'achaalagch_provider.dart';

typedef AchaaDelgerengui = ({EzentelParcel achaa, List<StatusEntry> tuuh});

// delgerengui: neg achaa ba tuuh, user admin 2uulaa ashiglana
class ParcelProvider extends AchaalagchProvider<AchaaDelgerengui> {
  ParcelProvider(this.repository, this.hen, this.parcelId);

  @protected
  final ParcelRepository repository;
  @protected
  final AppUser hen;
  final int parcelId;

  @override
  Future<AchaaDelgerengui> unshih() => repository.detail(hen, parcelId);
}
