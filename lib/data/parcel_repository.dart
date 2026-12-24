import 'package:sqflite/sqflite.dart' show DatabaseException;

import '../core/app_exception.dart';
import '../core/parcel_rules.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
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
    final aldaa =
        validateTrackCode(trackCode) ?? validateDescription(description);
    if (aldaa != null) throw AppException(aldaa);
    try {
      final id = await _parcels.insert(
        trackCode: normalizeTrackCode(trackCode),
        description: description.trim(),
        ownerId: hen.id,
      );
      return await _require(id);
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException('Энэ трак код бүртгэлтэй байна');
      }
      rethrow;
    }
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

  // TODO: setWeight: jinAldaa + validateWeight -> uneBodoh -> dao
  // TODO: update, delete: zasahAldaa -> dao
  // TODO: detail: achaa + tuuh, user zuvhun uuriinhuu
  // TODO: search (track code, utas, tuluv), countByStatus: zuvhun admin

  Future<Parcel> _require(int id) async {
    final parcel = await _parcels.findById(id);
    if (parcel == null) throw const AppException('Ачаа олдсонгүй');
    return parcel;
  }
}
