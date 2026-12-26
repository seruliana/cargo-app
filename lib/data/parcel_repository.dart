import 'package:sqflite/sqflite.dart' show DatabaseException;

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

// durem shalgaad ehleed Firestore, daraa n SQLite-d bichne
// Firestore tatgalzval SQLite uurchlugduhgui, 2 tal zurchihgui
// hen = uildel hiij bui hun
class ParcelRepository {
  ParcelRepository(this._parcels, this._users, this._cloud);

  final ParcelDao _parcels;
  final UserDao _users;
  final CloudStore _cloud;

  // Firestore -> SQLite. delgetsuud urgelj SQLite-aas unshina
  Future<void> sync(AppUser hen) async {
    if (hen.isAdmin) {
      for (final u in await _cloud.users()) {
        await _users.save(u);
      }
      await _parcels.replaceAll(await _cloud.parcels());
    } else {
      final uid = hen.uid;
      if (uid == null) return;
      final achaanuud = await _cloud.parcels(ownerUid: uid);
      await _parcels.replaceAll(achaanuud, ownerId: hen.id);
    }
  }

  Future<Parcel> add(
    AppUser hen, {
    required String trackCode,
    required String description,
  }) async {
    if (hen.isAdmin) throw const AppException('Админ ачаа нэмэхгүй');
    _talbarShalgah(trackCode, description);
    final code = normalizeTrackCode(trackCode);
    final tailbar = description.trim();
    await _cloud.add(trackCode: code, description: tailbar);
    final id = await _davhardalShalgah(
      () => _parcels.insert(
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
    await _cloud.update(
      parcel.trackCode,
      shineTrackCode: code,
      description: tailbar,
    );
    final changed = await _davhardalShalgah(
      () => _parcels.update(parcelId, trackCode: code, description: tailbar),
    );
    if (!changed) throw const AppException('Төлөв аль хэдийн өөрчлөгдсөн');
    return _require(parcelId);
  }

  // zuvhun ezen n, registered uyed
  Future<void> delete(AppUser hen, int parcelId) async {
    final parcel = await _require(parcelId);
    final aldaa = zasahAldaa(hen, parcel);
    if (aldaa != null) throw AppException(aldaa);
    await _cloud.delete(parcel.trackCode);
    final changed = await _parcels.delete(parcelId);
    if (!changed) throw const AppException('Төлөв аль хэдийн өөрчлөгдсөн');
  }

  Future<List<Parcel>> myParcels(AppUser hen) => _parcels.findByOwner(hen.id);

  // tuluviig neg l alham uragshluulna
  Future<Parcel> advance(AppUser hen, int parcelId) async {
    final parcel = await _require(parcelId);
    final aldaa = tuluvAldaa(hen, parcel);
    if (aldaa != null) throw AppException(aldaa);
    await _cloud.changeStatus(parcel.trackCode, parcel.status.next!);
    final changed = await _parcels.changeStatus(
      parcelId,
      parcel.status,
      parcel.status.next!,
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
    await _cloud.setWeight(parcel.trackCode, jin: jin, une: une);
    final changed = await _parcels.setWeight(parcelId, jin: jin, une: une);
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

  // track code davhardval db-iin UNIQUE aldaag oilgomjtoi text bolgono
  Future<T> _davhardalShalgah<T>(Future<T> Function() bichih) async {
    try {
      return await bichih();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException('Энэ трак код бүртгэлтэй байна');
      }
      rethrow;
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
