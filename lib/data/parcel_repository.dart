import 'package:sqflite/sqflite.dart' show DatabaseException;

import '../core/app_exception.dart';
import '../core/parcel_rules.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import 'local/parcel_dao.dart';

// durem shalgaad dao duudna, actor = uildel hiij bui hun
class ParcelRepository {
  ParcelRepository(this._parcels);

  final ParcelDao _parcels;

  Future<Parcel> add(
    AppUser actor, {
    required String trackCode,
    required String description,
  }) async {
    if (actor.isAdmin) throw const AppException('Админ ачаа нэмэхгүй');
    final error =
        validateTrackCode(trackCode) ?? validateDescription(description);
    if (error != null) throw AppException(error);
    try {
      final id = await _parcels.insert(
        trackCode: normalizeTrackCode(trackCode),
        description: description.trim(),
        ownerId: actor.id,
      );
      return await _require(id);
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException('Энэ трак код бүртгэлтэй байна');
      }
      rethrow;
    }
  }

  Future<List<Parcel>> myParcels(AppUser actor) =>
      _parcels.findByOwner(actor.id);

  // tuluviig neg l alham uragshluulna
  Future<Parcel> advance(AppUser actor, int parcelId) async {
    final parcel = await _require(parcelId);
    final error = advanceError(actor, parcel);
    if (error != null) throw AppException(error);
    final changed = await _parcels.changeStatus(
      parcelId,
      parcel.status,
      parcel.status.next!,
    );
    if (!changed) throw const AppException('Төлөв аль хэдийн өөрчлөгдсөн');
    return _require(parcelId);
  }

  // TODO: setWeight: weighError + validateWeight -> calculatePrice -> dao
  // TODO: update, delete: editError -> dao
  // TODO: detail: achaa + tuuh, user zuvhun uuriinhuu
  // TODO: search (track code, utas, tuluv), countByStatus: zuvhun admin

  Future<Parcel> _require(int id) async {
    final parcel = await _parcels.findById(id);
    if (parcel == null) throw const AppException('Ачаа олдсонгүй');
    return parcel;
  }
}
