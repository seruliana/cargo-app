import 'package:sqflite/sqflite.dart' show DatabaseException;

import '../core/app_exception.dart';
import '../core/parcel_rules.dart';
import '../core/pricing.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'local/parcel_dao.dart';

// durem shalgaad dao duudna, hen = uildel hiij bui hun
class ParcelRepository {
  ParcelRepository(this._parcels);

  final ParcelDao _parcels;

  Future<Parcel> add(
    AppUser hen, {
    required String trackCode,
    required String description,
  }) async {
    if (hen.isAdmin) throw const AppException('Админ ачаа нэмэхгүй');
    _talbarShalgah(trackCode, description);
    final id = await _davhardalShalgah(
      () => _parcels.insert(
        trackCode: normalizeTrackCode(trackCode),
        description: description.trim(),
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
    final aldaa = zasahAldaa(hen, await _require(parcelId));
    if (aldaa != null) throw AppException(aldaa);
    _talbarShalgah(trackCode, description);
    final changed = await _davhardalShalgah(
      () => _parcels.update(
        parcelId,
        trackCode: normalizeTrackCode(trackCode),
        description: description.trim(),
      ),
    );
    if (!changed) throw const AppException('Төлөв аль хэдийн өөрчлөгдсөн');
    return _require(parcelId);
  }

  // zuvhun ezen n, registered uyed
  Future<void> delete(AppUser hen, int parcelId) async {
    final aldaa = zasahAldaa(hen, await _require(parcelId));
    if (aldaa != null) throw AppException(aldaa);
    final changed = await _parcels.delete(parcelId);
    if (!changed) throw const AppException('Төлөв аль хэдийн өөрчлөгдсөн');
  }

  Future<List<Parcel>> myParcels(AppUser hen) => _parcels.findByOwner(hen.id);

  // tuluviig neg l alham uragshluulna
  Future<Parcel> advance(AppUser hen, int parcelId) async {
    final parcel = await _require(parcelId);
    final aldaa = tuluvAldaa(hen, parcel);
    if (aldaa != null) throw AppException(aldaa);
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
    final changed = await _parcels.setWeight(
      parcelId,
      jin: jin,
      une: uneBodoh(jin),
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
