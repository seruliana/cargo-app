import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../core/app_exception.dart';
import '../../models/app_user.dart';
import '../../models/parcel_status.dart';
import 'cloud_store.dart';

// Firebase Auth + Firestore. erhiig firestore.rules server deer shalgana
class FirebaseCloud implements CloudStore {
  FirebaseCloud(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  static const _hugatsaa = Duration(seconds: 10);
  static const _hariuHuleeh = Duration(seconds: 3);

  // Firebase Auth utas + nuuts ugeer nevtruuldeggui
  // tul utsiig email helbert oruulna. firestore.rules-tei ijil baih yostoi
  static String email(String phone) => '$phone@cargo.example.com';

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _parcels =>
      _db.collection('parcels');

  @override
  Future<CloudUser> register({
    required String name,
    required String phone,
    required String password,
  }) => _barih(() async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email(phone),
      password: password,
    );
    final user = cred.user!;
    try {
      await _db.runTransaction((tx) async {
        tx.set(_users.doc(user.uid), {
          'name': name,
          'phone': phone,
          'role': UserRole.user.name,
        });
      }, timeout: _hugatsaa);
    } catch (_) {
      // hagas burtgel uldeehgui, daraa n dahin burtguulj bolno
      await user.delete();
      rethrow;
    }
    return (uid: user.uid, name: name, phone: phone, role: UserRole.user);
  });

  @override
  Future<CloudUser> login(String phone, String password) => _barih(() async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email(phone),
      password: password,
    );
    final doc = await _users.doc(cred.user!.uid).get(_serverees);
    if (!doc.exists) {
      await _auth.signOut();
      throw const AppException('Хэрэглэгчийн бүртгэл дутуу байна');
    }
    return _userFrom(doc.id, doc.data()!);
  });

  @override
  Future<void> logout() => _auth.signOut();

  @override
  Future<List<CloudUser>> users() => _barih(() async {
    final snap = await _users.get();
    return [for (final d in snap.docs) _userFrom(d.id, d.data())];
  });

  // includeMetadataChanges: internet tasrah, holbogdohod ch zurag irne
  @override
  Stream<CloudZurag> sonsoh({String? ownerUid}) {
    if (_auth.currentUser == null) return Stream.error(_sessionAldaa);
    return _achaanuud(ownerUid)
        .snapshots(includeMetadataChanges: true)
        .map(
          (snap) => (
            achaanuud: _parcelsFrom(snap),
            internetgui: snap.metadata.isFromCache,
          ),
        )
        .handleError(
          (Object e) => throw _oilgomjtoi(e as FirebaseException),
          test: (e) => e is FirebaseException,
        );
  }

  @override
  Future<List<CloudParcel>> parcels({String? ownerUid}) => _barih(
    () async => _parcelsFrom(await _achaanuud(ownerUid).get(_cachees)),
  );

  Query<Map<String, dynamic>> _achaanuud(String? ownerUid) => ownerUid == null
      ? _parcels
      : _parcels.where('ownerUid', isEqualTo: ownerUid);

  @override
  Future<void> add({required String trackCode, required String description}) =>
      _bichih(
        trackCode,
        () => _parcels.doc(trackCode).set({
          'ownerUid': _uid,
          'description': description,
          'status': ParcelStatus.registered.name,
          'weightKg': null,
          'price': null,
          'history': {
            ParcelStatus.registered.name: FieldValue.serverTimestamp(),
          },
        }),
        // id n track code: baigaa code deer dahin uusgehiig rules horiglono
        horiglovol: _davhardsan,
      );

  @override
  Future<void> update(
    String trackCode, {
    required String shineTrackCode,
    required String description,
  }) {
    if (trackCode == shineTrackCode) {
      return _bichih(
        trackCode,
        () => _parcels.doc(trackCode).update({'description': description}),
      );
    }
    // document-iin id solih bolomjgui tul huuchniig ustgaad shineer uusgene
    // batch: 2uulaa hamt bichigdene, esvel yu ch bichigdehgui
    return _bichih(shineTrackCode, () async {
      final huuchin = await _parcels.doc(trackCode).get(_cachees);
      final d = huuchin.data();
      if (d == null) throw const AppException('Ачаа олдсонгүй');
      final burtgesen = (d['history'] as Map)[ParcelStatus.registered.name];
      final batch = _db.batch()
        ..delete(huuchin.reference)
        ..set(_parcels.doc(shineTrackCode), {
          ...d,
          'description': description,
          // null bol ene achaa uuruu ilgeegdeegui baina
          'history': {
            ParcelStatus.registered.name:
                burtgesen ?? FieldValue.serverTimestamp(),
          },
        });
      await batch.commit();
    }, horiglovol: _davhardsan);
  }

  @override
  Future<void> delete(String trackCode) =>
      _bichih(trackCode, () => _parcels.doc(trackCode).delete());

  @override
  Future<void> setWeight(
    String trackCode, {
    required double jin,
    required int une,
  }) => _bichih(
    trackCode,
    () => _parcels.doc(trackCode).update({'weightKg': jin, 'price': une}),
  );

  // tuluv ba tuuh neg document-d tul hamtdaa bichigdene
  @override
  Future<void> changeStatus(String trackCode, ParcelStatus to) => _bichih(
    trackCode,
    () => _parcels.doc(trackCode).update({
      'status': to.name,
      'history.${to.name}': FieldValue.serverTimestamp(),
    }),
  );

  static const _davhardsan = 'Энэ трак код бүртгэлтэй байна';
  static const _serverees = GetOptions(source: Source.server);
  static const _cachees = GetOptions(source: Source.cache);

  // internetgui uyed SQLite-aar nevtersen bol Firebase session baihgui
  static const _sessionAldaa = AppException(
    'Интернэттэй үедээ гараад дахин нэвтэрнэ үү',
  );

  String get _uid => (_auth.currentUser ?? (throw _sessionAldaa)).uid;

  @override
  void nevtersenShalgah() => _uid;

  final _tatgalzsan = StreamController<String>.broadcast();

  @override
  Stream<String> get tatgalzsan => _tatgalzsan.stream;

  // Firestore bichiltiig shuud utsandaa hadgalaad server ruu ilgeene
  // internettei bol server-iin hariug huleene, ingesneer aldaa shuud haragdana
  // hugatsaandaa hariu irehgui bol daraalald uldeegeed tsaash yavna
  Future<void> _bichih(
    String trackCode,
    Future<void> Function() uildel, {
    String? horiglovol,
  }) => _barih(() async {
    final ilgeelt = uildel();
    try {
      await ilgeelt.timeout(_hariuHuleeh);
    } on TimeoutException {
      unawaited(
        ilgeelt.catchError((Object e) {
          final aldaa = e is FirebaseException
              ? _oilgomjtoi(e, horiglovol: horiglovol)
              : e;
          _tatgalzsan.add('$trackCode: ${aldaaText(aldaa)}');
        }),
      );
    }
  }, horiglovol: horiglovol);

  Future<T> _barih<T>(Future<T> Function() uildel, {String? horiglovol}) async {
    try {
      return await uildel().timeout(_hugatsaa * 2);
    } on TimeoutException {
      throw const OfflineException();
    } on FirebaseException catch (e) {
      throw _oilgomjtoi(e, horiglovol: horiglovol);
    }
  }

  // Firebase-iin aldaag user-t oilgomjtoi AppException bolgono
  static AppException _oilgomjtoi(FirebaseException e, {String? horiglovol}) {
    debugPrint('firebase: ${e.code} ${e.message}');
    return switch (e.code) {
      'network-request-failed' ||
      'unavailable' ||
      'deadline-exceeded' => const OfflineException(),
      'email-already-in-use' => const AppException('Энэ утас бүртгэлтэй байна'),
      // ali n buruug helehgui
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => const AppException('Утас эсвэл нууц үг буруу'),
      'too-many-requests' => const AppException(
        'Олон удаа оролдлоо. Түр хүлээгээд дахин оролдоно уу',
      ),
      'permission-denied' ||
      'not-found' => AppException(horiglovol ?? 'Сервер зөвшөөрсөнгүй'),
      _ => const AppException('Серверийн алдаа гарлаа. Дахин оролдоно уу'),
    };
  }

  static CloudUser _userFrom(String uid, Map<String, dynamic> d) => (
    uid: uid,
    name: d['name'] as String,
    phone: d['phone'] as String,
    role: UserRole.values.byName(d['role'] as String),
  );

  static List<CloudParcel> _parcelsFrom(
    QuerySnapshot<Map<String, dynamic>> snap,
  ) => [for (final d in snap.docs) _parcelFrom(d.id, d.data())];

  static CloudParcel _parcelFrom(String id, Map<String, dynamic> d) => (
    trackCode: id,
    ownerUid: d['ownerUid'] as String,
    description: d['description'] as String,
    status: ParcelStatus.values.byName(d['status'] as String),
    weightKg: (d['weightKg'] as num?)?.toDouble(),
    price: (d['price'] as num?)?.toInt(),
    tuuh: {
      for (final MapEntry(:key, :value) in (d['history'] as Map).entries)
        ParcelStatus.values.byName(key as String): _ognoo(value),
    },
  );

  // serverTimestamp ilgeegdeh hurtel null baidag
  static DateTime _ognoo(Object? t) =>
      t is Timestamp ? t.toDate() : DateTime.now();
}
