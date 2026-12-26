import 'dart:async';

import '../core/app_exception.dart';
import '../core/parcel_rules.dart';
import '../core/pricing.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'cloud/cloud_store.dart';
import 'local/parcel_dao.dart';
import 'local/user_dao.dart';

// durem shalgaad Firestore ba SQLite-d bichne
// Firestore-iin uurchlultiig sonsoj SQLite-d huulna
// hen = uildel hiij bui hun
class ParcelRepository {
  ParcelRepository(this._parcels, this._users, this._cloud);

  final ParcelDao _parcels;
  final UserDao _users;
  final CloudStore _cloud;

  // SQLite shinechlegdeh burt, delgetsuud eniig sonsood dahin unshina
  final _shinechlegdsen = StreamController<void>.broadcast();
  Stream<void> get shinechlegdsen => _shinechlegdsen.stream;

  Stream<String> get tatgalzsan => _cloud.tatgalzsan;

  // yag odoo hiigdej bui bichiltiin too
  int _bichijBaina = 0;

  // Firestore-iin snapshots() -> SQLite. utga n internetgui eseh
  // delgetsuud urgelj SQLite-aas unshina
  Stream<bool> sonsoh(AppUser hen) =>
      _cloud.sonsoh(ownerUid: _hyazgaar(hen)).asyncMap((zurag) async {
        // bichij duusaad _bichih uuruu huulna
        if (_bichijBaina == 0) await _huulah(hen, zurag.achaanuud);
        return zurag.internetgui;
      });

  // admin buh achaa, user zuvhun uuriinhuu
  String? _hyazgaar(AppUser hen) => hen.isAdmin ? null : hen.uid ?? '';

  Future<void> _huulah(AppUser hen, List<CloudParcel> achaanuud) async {
    if (hen.isAdmin) {
      // shine ezen garval hereglegchdiig tatna
      final medeh = await _users.uids();
      if (achaanuud.any((a) => !medeh.contains(a.ownerUid))) {
        for (final u in await _cloud.users()) {
          await _users.save(u);
        }
      }
    }
    await _parcels.replaceAll(achaanuud, ownerId: hen.isAdmin ? null : hen.id);
    if (!_shinechlegdsen.isClosed) _shinechlegdsen.add(null);
  }

  // ehleed Firestore, daraa n SQLite. server tatgalzval SQLite uurchlugduhgui
  // internetgui bol Firestore daraalald avaad daraa n ilgeene
  Future<T> _bichih<T>(
    AppUser hen, {
    required Future<void> Function() firestore,
    required Future<T> Function() sqlite,
  }) async {
    _cloud.nevtersenShalgah();
    _bichijBaina++;
    try {
      await firestore();
      return await sqlite();
    } finally {
      _bichijBaina--;
      // ene hoorond alghassan uurchlultiig nuhuj huulna
      await _huulah(hen, await _cloud.parcels(ownerUid: _hyazgaar(hen)));
    }
  }

  void haah() => _shinechlegdsen.close();

  Future<Parcel> add(
    AppUser hen, {
    required String trackCode,
    required String description,
  }) async {
    if (hen.isAdmin) throw const AppException('Админ ачаа нэмэхгүй');
    _talbarShalgah(trackCode, description);
    final code = normalizeTrackCode(trackCode);
    final tailbar = description.trim();
    await _codeSulEseh(code);
    final id = await _bichih(
      hen,
      firestore: () => _cloud.add(trackCode: code, description: tailbar),
      sqlite: () => _parcels.insert(
        trackCode: code,
        description: tailbar,
        ownerId: hen.id,
      ),
    );
    return _require(id);
  }

  // zuvhun ezen n, registered uyed
  Future<Parcel> update(
    AppUser hen,
    int parcelId, {
    required String trackCode,
    required String description,
  }) async {
    final parcel = await _require(parcelId);
    final aldaa = zasahAldaa(hen, parcel);
    if (aldaa != null) throw AppException(aldaa);
    _talbarShalgah(trackCode, description);
    final code = normalizeTrackCode(trackCode);
    final tailbar = description.trim();
    if (code != parcel.trackCode) await _codeSulEseh(code);
    final changed = await _bichih(
      hen,
      firestore: () => _cloud.update(
        parcel.trackCode,
        shineTrackCode: code,
        description: tailbar,
      ),
      sqlite: () =>
          _parcels.update(parcelId, trackCode: code, description: tailbar),
    );
    if (!changed) throw const AppException('Төлөв аль хэдийн өөрчлөгдсөн');
    return _require(parcelId);
  }

  // zuvhun ezen n, registered uyed
  Future<void> delete(AppUser hen, int parcelId) async {
    final parcel = await _require(parcelId);
    final aldaa = zasahAldaa(hen, parcel);
    if (aldaa != null) throw AppException(aldaa);
    final changed = await _bichih(
      hen,
      firestore: () => _cloud.delete(parcel.trackCode),
      sqlite: () => _parcels.delete(parcelId),
    );
    if (!changed) throw const AppException('Төлөв аль хэдийн өөрчлөгдсөн');
  }

  Future<List<Parcel>> myParcels(AppUser hen) => _parcels.findByOwner(hen.id);

  // tuluviig neg l alham uragshluulna
  Future<Parcel> advance(AppUser hen, int parcelId) async {
    final parcel = await _require(parcelId);
    final aldaa = tuluvAldaa(hen, parcel);
    if (aldaa != null) throw AppException(aldaa);
    final daraagiin = parcel.status.next!;
    final changed = await _bichih(
      hen,
      firestore: () => _cloud.changeStatus(parcel.trackCode, daraagiin),
      sqlite: () => _parcels.changeStatus(parcelId, parcel.status, daraagiin),
    );
    if (!changed) throw const AppException('Төлөв аль хэдийн өөрчлөгдсөн');
    return _require(parcelId);
  }

  // jin oruulahad une avtomataar bodogdono
  Future<Parcel> setWeight(AppUser hen, int parcelId, String jinText) async {
    final parcel = await _require(parcelId);
    final aldaa = jinAldaa(hen, parcel) ?? validateWeight(jinText);
    if (aldaa != null) throw AppException(aldaa);
    final jin = parseWeight(jinText)!;
    final une = uneBodoh(jin);
    final changed = await _bichih(
      hen,
      firestore: () => _cloud.setWeight(parcel.trackCode, jin: jin, une: une),
      sqlite: () => _parcels.setWeight(parcelId, jin: jin, une: une),
    );
    if (!changed) throw const AppException('Төлөв аль хэдийн өөрчлөгдсөн');
    return _require(parcelId);
  }

  // buh hunii achaa, zuvhun admin
  Future<List<EzentelParcel>> search(
    AppUser hen, {
    String hailt = '',
    ParcelStatus? tuluv,
  }) async {
    _zuvhunAdmin(hen);
    return _parcels.search(hailt: hailt.trim(), tuluv: tuluv);
  }

  Future<Map<ParcelStatus, int>> countByStatus(AppUser hen) async {
    _zuvhunAdmin(hen);
    return _parcels.countByStatus();
  }

  // achaa + ezen + tuuh, user zuvhun uuriinhuu
  Future<({EzentelParcel achaa, List<StatusEntry> tuuh})> detail(
    AppUser hen,
    int parcelId,
  ) async {
    final achaa = await _parcels.findWithOwner(parcelId);
    // busdiin achaa baigaag ch medegdehgui
    if (achaa == null || (!hen.isAdmin && achaa.parcel.ownerId != hen.id)) {
      throw const AppException('Ачаа олдсонгүй');
    }
    return (achaa: achaa, tuuh: await _parcels.history(parcelId));
  }

  void _talbarShalgah(String trackCode, String description) {
    final aldaa =
        validateTrackCode(trackCode) ?? validateDescription(description);
    if (aldaa != null) throw AppException(aldaa);
  }

  // internetgui uyed ch uuriin davhar code-iig shuud barina
  // busad hunii code-toi davhardval server tatgalzana
  Future<void> _codeSulEseh(String code) async {
    if (await _parcels.codeBaigaa(code)) {
      throw const AppException('Энэ трак код бүртгэлтэй байна');
    }
  }

  void _zuvhunAdmin(AppUser hen) {
    if (!hen.isAdmin) throw const AppException('Зөвхөн админ үзнэ');
  }

  Future<Parcel> _require(int id) async {
    final parcel = await _parcels.findById(id);
    if (parcel == null) throw const AppException('Ачаа олдсонгүй');
    return parcel;
  }
}
