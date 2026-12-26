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
    _uid;
    final snap = await _users.get(_serverees);
    return [for (final d in snap.docs) _userFrom(d.id, d.data())];
  });

  @override
  Future<List<CloudParcel>> parcels({String? ownerUid}) => _barih(() async {
    _uid;
    final query = ownerUid == null
        ? _parcels
        : _parcels.where('ownerUid', isEqualTo: ownerUid);
    final snap = await query.get(_serverees);
    return [for (final d in snap.docs) _parcelFrom(d.id, d.data())];
  });

  @override
  Future<void> add({required String trackCode, required String description}) =>
      _bichih(
        (tx) async => tx.set(_parcels.doc(trackCode), {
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
        horiglovol: 'Энэ трак код бүртгэлтэй байна',
      );

  @override
  Future<void> update(
    String trackCode, {
    required String shineTrackCode,
    required String description,
  }) {
    if (trackCode == shineTrackCode) {
      return _bichih(
        (tx) async =>
            tx.update(_parcels.doc(trackCode), {'description': description}),
      );
    }
    // document-iin id solih bolomjgui tul huuchniig ustgaad shineer uusgene
    return _bichih((tx) async {
      final huuchin = await tx.get(_parcels.doc(trackCode));
      if (!huuchin.exists) throw const AppException('Ачаа олдсонгүй');
      tx.delete(huuchin.reference);
      tx.set(_parcels.doc(shineTrackCode), {
        ...huuchin.data()!,
        'description': description,
      });
    }, horiglovol: 'Энэ трак код бүртгэлтэй эсвэл ачааны төлөв өөрчлөгдсөн');
  }

  @override
  Future<void> delete(String trackCode) =>
      _bichih((tx) async => tx.delete(_parcels.doc(trackCode)));

  @override
  Future<void> setWeight(
    String trackCode, {
    required double jin,
    required int une,
  }) => _bichih(
    (tx) async =>
        tx.update(_parcels.doc(trackCode), {'weightKg': jin, 'price': une}),
  );

  // tuluv ba tuuh neg document-d tul hamtdaa bichigdene
  @override
  Future<void> changeStatus(String trackCode, ParcelStatus to) => _bichih(
    (tx) async => tx.update(_parcels.doc(trackCode), {
      'status': to.name,
      'history.${to.name}': FieldValue.serverTimestamp(),
    }),
  );

  static const _serverees = GetOptions(source: Source.server);

  // nevtreegui bol aldaa shidne
  String get _uid {
    final user = _auth.currentUser;
    // internetgui uyed SQLite-aar nevtersen bol Firebase session baihgui
    if (user == null) {
      throw const AppException('Интернэттэй үедээ гараад дахин нэвтэрнэ үү');
    }
    return user.uid;
  }

  // transaction n internetgui uyed daraalald orohgui, shuud aldaa ugnu
  Future<void> _bichih(
    Future<void> Function(Transaction tx) uildel, {
    String? horiglovol,
  }) => _barih(() {
    _uid;
    return _db.runTransaction(uildel, timeout: _hugatsaa);
  }, horiglovol: horiglovol);

  // Firebase-iin aldaag user-t oilgomjtoi AppException bolgono
  Future<T> _barih<T>(Future<T> Function() uildel, {String? horiglovol}) async {
    try {
      return await uildel().timeout(_hugatsaa * 2);
    } on TimeoutException {
      throw const OfflineException();
    } on FirebaseException catch (e) {
      debugPrint('firebase: ${e.code} ${e.message}');
      throw switch (e.code) {
        'network-request-failed' ||
        'unavailable' ||
        'deadline-exceeded' => const OfflineException(),
        'email-already-in-use' => const AppException(
          'Энэ утас бүртгэлтэй байна',
        ),
        // ali n buruug helehgui
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => const AppException('Утас эсвэл нууц үг буруу'),
        'too-many-requests' => const AppException(
          'Олон удаа оролдлоо. Түр хүлээгээд дахин оролдоно уу',
        ),
        'permission-denied' || 'not-found' => AppException(
          horiglovol ?? 'Сервер зөвшөөрсөнгүй. Жагсаалтаа шинэчилнэ үү',
        ),
        _ => const AppException('Серверийн алдаа гарлаа. Дахин оролдоно уу'),
      };
    }
  }

  static CloudUser _userFrom(String uid, Map<String, dynamic> d) => (
    uid: uid,
    name: d['name'] as String,
    phone: d['phone'] as String,
    role: UserRole.values.byName(d['role'] as String),
  );

  static CloudParcel _parcelFrom(String id, Map<String, dynamic> d) => (
    trackCode: id,
    ownerUid: d['ownerUid'] as String,
    description: d['description'] as String,
    status: ParcelStatus.values.byName(d['status'] as String),
    weightKg: (d['weightKg'] as num?)?.toDouble(),
    price: (d['price'] as num?)?.toInt(),
    tuuh: {
      for (final MapEntry(:key, :value) in (d['history'] as Map).entries)
        ParcelStatus.values.byName(key as String): (value as Timestamp)
            .toDate(),
    },
  );
}
