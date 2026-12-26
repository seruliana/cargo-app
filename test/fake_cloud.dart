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
  String? _uid;

  // true bol internet tasarsan met
  bool offline = false;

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
    _uid = user.uid;
    return user;
  }

  @override
  Future<CloudUser> login(String phone, String password) async {
    _holbolt();
    final u = _users[phone];
    if (u == null || u.password != password) {
      throw const AppException('Утас эсвэл нууц үг буруу');
    }
    _uid = u.user.uid;
    return u.user;
  }

  @override
  Future<void> logout() async => _uid = null;

  @override
  Future<List<CloudUser>> users() async {
    _holbolt();
    return [for (final u in _users.values) u.user];
  }

  @override
  Future<List<CloudParcel>> parcels({String? ownerUid}) async {
    _holbolt();
    return [
      for (final p in achaanuud.values)
        if (ownerUid == null || p.ownerUid == ownerUid) p,
    ];
  }

  @override
  Future<void> add({
    required String trackCode,
    required String description,
  }) async {
    _holbolt();
    if (achaanuud.containsKey(trackCode)) {
      throw const AppException('Энэ трак код бүртгэлтэй байна');
    }
    achaanuud[trackCode] = (
      trackCode: trackCode,
      ownerUid: _uid!,
      description: description,
      status: ParcelStatus.registered,
      weightKg: null,
      price: null,
      tuuh: {ParcelStatus.registered: DateTime.now()},
    );
  }

  @override
  Future<void> update(
    String trackCode, {
    required String shineTrackCode,
    required String description,
  }) async {
    _holbolt();
    if (trackCode != shineTrackCode && achaanuud.containsKey(shineTrackCode)) {
      throw const AppException('Энэ трак код бүртгэлтэй байна');
    }
    final p = achaanuud.remove(trackCode)!;
    achaanuud[shineTrackCode] = _huulah(
      p,
      trackCode: shineTrackCode,
      description: description,
    );
  }

  @override
  Future<void> delete(String trackCode) async {
    _holbolt();
    achaanuud.remove(trackCode);
  }

  @override
  Future<void> setWeight(
    String trackCode, {
    required double jin,
    required int une,
  }) async {
    _holbolt();
    achaanuud[trackCode] = _huulah(
      achaanuud[trackCode]!,
      weightKg: jin,
      price: une,
    );
  }

  @override
  Future<void> changeStatus(String trackCode, ParcelStatus to) async {
    _holbolt();
    achaanuud[trackCode] = _huulah(achaanuud[trackCode]!, status: to);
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
