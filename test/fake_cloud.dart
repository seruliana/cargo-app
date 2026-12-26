import 'dart:async';

import 'package:cargo_app/core/app_config.dart';
import 'package:cargo_app/core/app_exception.dart';
import 'package:cargo_app/data/cloud/cloud_store.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/parcel_status.dart';

// test deer Firebase-iin orond: ugugdluu sanah oid hadgalna
class FakeCloud implements CloudStore {
  final _users = <String, ({CloudUser user, String password})>{
    AppConfig.adminPhone: (
      user: (
        uid: 'admin',
        name: AppConfig.adminName,
        phone: AppConfig.adminPhone,
        role: UserRole.admin,
      ),
      password: AppConfig.adminPassword,
    ),
  };
  final achaanuud = <String, CloudParcel>{};
  // Firebase deer nevtersen hun
  String? uid;

  // true bol internet tasarsan met. achaanii bichilt Firestore shig
  // utsandaa shuud orno
  bool get offline => _offline;
  bool _offline = false;
  set offline(bool utga) {
    _offline = utga;
    _medegdeh();
  }

  final _uurchlult = StreamController<void>.broadcast();
  final _tatgalzsan = StreamController<String>.broadcast();
  void _medegdeh() => _uurchlult.add(null);

  @override
  Stream<String> get tatgalzsan => _tatgalzsan.stream;

  // daraalald baisan shine achaag server tatgalzsan met
  void tatgalzah(String trackCode) {
    achaanuud.remove(trackCode);
    _tatgalzsan.add('$trackCode: Энэ трак код бүртгэлтэй байна');
    _medegdeh();
  }

  @override
  void nevtersenShalgah() {
    if (uid == null) throw const AppException('Дахин нэвтэрнэ үү');
  }

  @override
  Stream<CloudZurag> sonsoh({String? ownerUid}) => Stream.multi((c) {
    void ilgeeh() =>
        c.add((achaanuud: _shuuh(ownerUid), internetgui: _offline));
    ilgeeh();
    final sub = _uurchlult.stream.listen((_) => ilgeeh());
    c.onCancel = sub.cancel;
  });

  List<CloudParcel> _shuuh(String? ownerUid) => [
    for (final p in achaanuud.values)
      if (ownerUid == null || p.ownerUid == ownerUid) p,
  ];

  void _holbolt() {
    if (offline) throw const OfflineException();
  }

  @override
  Future<CloudUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    _holbolt();
    if (_users.containsKey(phone)) {
      throw const AppException('Энэ утас бүртгэлтэй байна');
    }
    final user = (
      uid: 'uid$phone',
      name: name,
      phone: phone,
      role: UserRole.user,
    );
    _users[phone] = (user: user, password: password);
    uid = user.uid;
    return user;
  }

  @override
  Future<CloudUser> login(String phone, String password) async {
    _holbolt();
    final u = _users[phone];
    if (u == null || u.password != password) {
      throw const AppException('Утас эсвэл нууц үг буруу');
    }
    uid = u.user.uid;
    return u.user;
  }

  @override
  Future<void> logout() async => uid = null;

  @override
  Future<List<CloudUser>> users() async {
    _holbolt();
    return [for (final u in _users.values) u.user];
  }

  @override
  Future<List<CloudParcel>> parcels({String? ownerUid}) async =>
      _shuuh(ownerUid);

  @override
  Future<void> add({
    required String trackCode,
    required String description,
  }) async {
    if (achaanuud.containsKey(trackCode)) {
      throw const AppException('Энэ трак код бүртгэлтэй байна');
    }
    achaanuud[trackCode] = (
      trackCode: trackCode,
      ownerUid: uid!,
      description: description,
      status: ParcelStatus.registered,
      weightKg: null,
      price: null,
      tuuh: {ParcelStatus.registered: DateTime.now()},
    );
    _medegdeh();
  }

  @override
  Future<void> update(
    String trackCode, {
    required String shineTrackCode,
    required String description,
  }) async {
    if (trackCode != shineTrackCode && achaanuud.containsKey(shineTrackCode)) {
      throw const AppException('Энэ трак код бүртгэлтэй байна');
    }
    final p = achaanuud.remove(trackCode)!;
    achaanuud[shineTrackCode] = _huulah(
      p,
      trackCode: shineTrackCode,
      description: description,
    );
    _medegdeh();
  }

  @override
  Future<void> delete(String trackCode) async {
    achaanuud.remove(trackCode);
    _medegdeh();
  }

  @override
  Future<void> setWeight(
    String trackCode, {
    required double jin,
    required int une,
  }) async {
    achaanuud[trackCode] = _huulah(
      achaanuud[trackCode]!,
      weightKg: jin,
      price: une,
    );
    _medegdeh();
  }

  @override
  Future<void> changeStatus(String trackCode, ParcelStatus to) async {
    achaanuud[trackCode] = _huulah(achaanuud[trackCode]!, status: to);
    _medegdeh();
  }

  CloudParcel _huulah(
    CloudParcel p, {
    String? trackCode,
    String? description,
    ParcelStatus? status,
    double? weightKg,
    int? price,
  }) => (
    trackCode: trackCode ?? p.trackCode,
    ownerUid: p.ownerUid,
    description: description ?? p.description,
    status: status ?? p.status,
    weightKg: weightKg ?? p.weightKg,
    price: price ?? p.price,
    tuuh: {...p.tuuh, ?status: DateTime.now()},
  );
}
