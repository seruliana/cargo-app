import 'package:sqflite/sqflite.dart';

import '../../models/parcel.dart';
import '../../models/parcel_status.dart';

// parcels, status_history table-iin SQL
class ParcelDao {
  ParcelDao(this._db);

  final Database _db;

  // achaa + ehnii history-g neg transaction-d bichne
  Future<int> insert({
    required String trackCode,
    required String description,
    required int ownerId,
  }) {
    final now = DateTime.now().toIso8601String();
    return _db.transaction((txn) async {
      final id = await txn.insert('parcels', {
        'track_code': trackCode,
        'description': description,
        'owner_id': ownerId,
        'status': ParcelStatus.registered.name,
        'created_at': now,
      });
      await _addHistory(txn, id, ParcelStatus.registered, now);
      return id;
    });
  }

  Future<Parcel?> findById(int id) async {
    final rows = await _db.query('parcels', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Parcel.fromMap(rows.first);
  }

  Future<List<Parcel>> findByOwner(int ownerId) async {
    final rows = await _db.query(
      'parcels',
      where: 'owner_id = ?',
      whereArgs: [ownerId],
      orderBy: 'id DESC',
    );
    return rows.map(Parcel.fromMap).toList();
  }

  Future<List<StatusEntry>> history(int parcelId) async {
    final rows = await _db.query(
      'status_history',
      where: 'parcel_id = ?',
      whereArgs: [parcelId],
      orderBy: 'id',
    );
    return rows.map(StatusEntry.fromMap).toList();
  }

  // tuluv + history hamt bichigdene, neg n aldaa ugvul 2uulaa butsna
  // status = from nuhtsultei bolohoor 2 udaa darsan ch neg l shiljine
  Future<bool> changeStatus(int id, ParcelStatus from, ParcelStatus to) {
    return _db.transaction((txn) async {
      final changed = await txn.update(
        'parcels',
        {'status': to.name},
        where: 'id = ? AND status = ?',
        whereArgs: [id, from.name],
      );
      if (changed == 0) return false;
      await _addHistory(txn, id, to, DateTime.now().toIso8601String());
      return true;
    });
  }

  Future<void> _addHistory(
    Transaction txn,
    int parcelId,
    ParcelStatus status,
    String at,
  ) => txn.insert('status_history', {
    'parcel_id': parcelId,
    'status': status.name,
    'changed_at': at,
  });
}
