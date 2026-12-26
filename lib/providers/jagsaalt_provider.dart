import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import 'achaalagch_provider.dart';

// nuur delgetsiin jagsaalt: ehleed Firestore-oos SQLite ruu tataad,
// daraa n SQLite-aas unshina. internetgui bol SQLite-iin huulbar haragdana
abstract class JagsaaltProvider<T> extends AchaalagchProvider<T> {
  JagsaaltProvider(this.repository, this.hen);

  @protected
  final ParcelRepository repository;
  @protected
  final AppUser hen;

  bool _tatajBaina = false;
  String? _syncAldaa;

  bool get tatajBaina => _tatajBaina;

  // null bol jagsaalt server-tei ijil
  String? get syncAldaa => _syncAldaa;

  Future<void> shinechleh() async {
    if (_tatajBaina) return;
    _tatajBaina = true;
    medegdeh();
    try {
      await repository.sync(hen);
      _syncAldaa = null;
    } catch (e) {
      _syncAldaa = aldaaText(e);
    }
    _tatajBaina = false;
    await achaalah();
  }
}
