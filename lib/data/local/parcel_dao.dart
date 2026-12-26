import 'package:sqflite/sqflite.dart';

import '../../models/parcel.dart';
import '../../models/parcel_status.dart';
import '../cloud/cloud_store.dart';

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

  // Firestore-iin jagsaaltaar SQLite-iin huulbariig shinechilne
  // buten n neg transaction: dundaas n taslaval huuchin n heveer uldene
  // ownerId null bol buh hunii achaa (admin)
  Future<void> replaceAll(List<CloudParcel> achaanuud, {int? ownerId}) {
    return _db.transaction((txn) async {
      final ezen = {
        for (final r in await txn.query('users', columns: ['id', 'uid']))
          r['uid']: r['id'] as int,
      };
      final baigaa = {
        for (final r in await txn.query(
          'parcels',
          columns: ['id', 'track_code'],
          where: ownerId == null ? null : 'owner_id = ?',
          whereArgs: ownerId == null ? null : [ownerId],
        ))
          r['track_code'] as String: r['id'] as int,
      };
      for (final a in achaanuud) {
        final utguud = {
          'track_code': a.trackCode,
          'description': a.description,
          'owner_id': ezen[a.ownerUid],
          'status': a.status.name,
          'weight_kg': a.weightKg,
          'price': a.price,
        };
        // baigaa achaanii id heveer uldene, neelttei delgets evdrehgui
        var id = baigaa.remove(a.trackCode);
        if (id == null) {
          id = await txn.insert('parcels', {
            ...utguud,
            'created_at': a.tuuh[ParcelStatus.registered]!.toIso8601String(),
          });
        } else {
          await txn.update('parcels', utguud, where: 'id = ?', whereArgs: [id]);
          await txn.delete(
            'status_history',
            where: 'parcel_id = ?',
            whereArgs: [id],
          );
        }
        // tuluviin daraallaar, map-iin daraalald naidahgui
        for (final s in ParcelStatus.values) {
          final at = a.tuuh[s];
          if (at != null) {
            await _addHistory(txn, id, s, at.toIso8601String());
          }
        }
      }
      // Firestore-d baihgui bolson achaanuud
      for (final id in baigaa.values) {
        await txn.delete('parcels', where: 'id = ?', whereArgs: [id]);
      }
    });
  }

  Future<Parcel?> findById(int id) async {
    final rows = await _db.query('parcels', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Parcel.fromMap(rows.first);
  }

  Future<bool> codeBaigaa(String trackCode) async {
    final rows = await _db.query(
      'parcels',
      columns: ['id'],
      where: 'track_code = ?',
      whereArgs: [trackCode],
    );
    return rows.isNotEmpty;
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

  // hailt: track code esvel ezniih n utas, shuult: tuluv
  // utguud ? -aar damjina, SQL text dotor shuud zalgahgui
  Future<List<EzentelParcel>> search({
    String hailt = '',
    ParcelStatus? tuluv,
  }) async {
    final nuhtsul = <String>[];
    final utguud = <Object>[];
    if (hailt.isNotEmpty) {
      nuhtsul.add(
        r"(p.track_code LIKE ? ESCAPE '\' OR u.phone LIKE ? ESCAPE '\')",
      );
      final zagvar = '%${_likeText(hailt)}%';
      utguud.addAll([zagvar, zagvar]);
    }
    if (tuluv != null) {
      nuhtsul.add('p.status = ?');
      utguud.add(tuluv.name);
    }
    final where = nuhtsul.isEmpty ? '' : 'WHERE ${nuhtsul.join(' AND ')}';
    final rows = await _db.rawQuery(
      '$_ezenteiSelect $where ORDER BY p.id DESC',
      utguud,
    );
    return rows.map(EzentelParcel.fromMap).toList();
  }

  Future<EzentelParcel?> findWithOwner(int id) async {
    final rows = await _db.rawQuery('$_ezenteiSelect WHERE p.id = ?', [id]);
    return rows.isEmpty ? null : EzentelParcel.fromMap(rows.first);
  }

  static const _ezenteiSelect =
      'SELECT p.*, u.name AS owner_name, u.phone AS owner_phone '
      'FROM parcels p JOIN users u ON u.id = p.owner_id';

  // LIKE deer %, _ n tusgai utgatai tul engiin temdegt bolgono
  String _likeText(String s) =>
      s.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}');

  // tuluv burt heden achaa baigaa, baihgui tuluv n 0
  Future<Map<ParcelStatus, int>> countByStatus() async {
    final rows = await _db.rawQuery(
      'SELECT status, COUNT(*) AS too FROM parcels GROUP BY status',
    );
    final too = {for (final s in ParcelStatus.values) s: 0};
    for (final row in rows) {
      too[ParcelStatus.values.byName(row['status'] as String)] =
          row['too'] as int;
    }
    return too;
  }

  // tuluv n nuhtsultei: admin huleej avsnii daraa zasagdahgui
  Future<bool> update(
    int id, {
    required String trackCode,
    required String description,
  }) async {
    final changed = await _db.update(
      'parcels',
      {'track_code': trackCode, 'description': description},
      where: 'id = ? AND status = ?',
      whereArgs: [id, ParcelStatus.registered.name],
    );
    return changed == 1;
  }

  // tuuh n ON DELETE CASCADE-aar hamt ustana
  Future<bool> delete(int id) async {
    final changed = await _db.delete(
      'parcels',
      where: 'id = ? AND status = ?',
      whereArgs: [id, ParcelStatus.registered.name],
    );
    return changed == 1;
  }

  // jin, une 2 hamt hadgalagdana
  // tuluv n nuhtsultei: ene hoorond tuluv soligdson bol yu ch uurchlugduhgui
  Future<bool> setWeight(
    int id, {
    required double jin,
    required int une,
  }) async {
    final changed = await _db.update(
      'parcels',
      {'weight_kg': jin, 'price': une},
      where: 'id = ? AND status = ?',
      whereArgs: [id, ParcelStatus.warehouse.name],
    );
    return changed == 1;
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
