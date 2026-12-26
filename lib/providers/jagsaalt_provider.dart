import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import 'achaalagch_provider.dart';

// nuur delgetsiin jagsaalt: Firestore-iin uurchlultiig sonsoj,
// uurchlugduh burt SQLite-aas dahin unshina
abstract class JagsaaltProvider<T> extends AchaalagchProvider<T> {
  JagsaaltProvider(this.repository, this.hen);

  @protected
  final ParcelRepository repository;
  @protected
  final AppUser hen;

  StreamSubscription<bool>? _sonsogch;
  StreamSubscription<String>? _tatgalzsanSonsogch;
  Timer? _internetguiTimer;

  bool _internetgui = false;
  String? _syncAldaa;
  String? _tatgalzsan;

  bool get internetgui => _internetgui;

  // Firestore-iig sonsoj chadahgui baigaa shaltgaan
  String? get syncAldaa => _syncAldaa;

  // internetgui uyed hiisen bichiltiig server suuld n tatgalzsan
  String? get tatgalzsan => _tatgalzsan;

  // delgets neegdehed neg udaa: SQLite-iig shuud haruulaad sonsoj ehelne
  void holboh() {
    achaalah();
    _tatgalzsanSonsogch = repository.tatgalzsan.listen((text) {
      _tatgalzsan = text;
      medegdeh();
    });
    _sonsogch = repository
        .sonsoh(hen)
        .listen(
          (internetgui) {
            _syncAldaa = null;
            _internetguiBolgoh(internetgui);
            achaalah();
          },
          onError: (Object e) {
            _syncAldaa = aldaaText(e);
            medegdeh();
          },
        );
  }

  // app neegdehed ehnii zurag cache-ees irdeg tul 2 sekund huleej baij helne
  void _internetguiBolgoh(bool internetgui) {
    if (internetgui) {
      _internetguiTimer ??= Timer(const Duration(seconds: 2), () {
        _internetgui = true;
        medegdeh();
      });
    } else {
      _internetguiTimer?.cancel();
      _internetguiTimer = null;
      _internetgui = false;
    }
  }

  void tatgalzsaniigHaah() {
    _tatgalzsan = null;
    medegdeh();
  }

  @override
  void dispose() {
    _sonsogch?.cancel();
    _tatgalzsanSonsogch?.cancel();
    _internetguiTimer?.cancel();
    super.dispose();
  }
}
