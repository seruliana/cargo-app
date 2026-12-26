import '../../models/app_user.dart';
import '../../models/parcel_status.dart';

// Firestore dahi hereglegch, id n Firebase Auth-iin uid
typedef CloudUser = ({String uid, String name, String phone, UserRole role});

// Firestore dahi achaa, id n track code
typedef CloudParcel = ({
  String trackCode,
  String ownerUid,
  String description,
  ParcelStatus status,
  double? weightKg,
  int? price,
  Map<ParcelStatus, DateTime> tuuh,
});

// uulen talin uildluud. app deer FirebaseCloud, test deer FakeCloud
// internetgui bol OfflineException shidne
abstract class CloudStore {
  Future<CloudUser> register({
    required String name,
    required String phone,
    required String password,
  });
  Future<CloudUser> login(String phone, String password);
  Future<void> logout();

  // zuvhun admin
  Future<List<CloudUser>> users();

  // ownerUid null bol buh achaa, zuvhun admin
  Future<List<CloudParcel>> parcels({String? ownerUid});

  Future<void> add({required String trackCode, required String description});
  Future<void> update(
    String trackCode, {
    required String shineTrackCode,
    required String description,
  });
  Future<void> delete(String trackCode);
  Future<void> setWeight(
    String trackCode, {
    required double jin,
    required int une,
  });
  Future<void> changeStatus(String trackCode, ParcelStatus to);
}
