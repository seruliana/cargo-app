import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import 'achaalagch_provider.dart';

typedef AchaaDelgerengui = ({EzentelParcel achaa, List<StatusEntry> tuuh});

// admin delgerengui: neg achaanii jin, tuluv, tuuh
class AdminParcelProvider extends AchaalagchProvider<AchaaDelgerengui> {
  AdminParcelProvider(this._repository, this._hen, this._parcelId);

  final ParcelRepository _repository;
  final AppUser _hen;
  final int _parcelId;

  @override
  Future<AchaaDelgerengui> unshih() => _repository.detail(_hen, _parcelId);

  // durem zurchvul AppException shidne, delgets n barij haruulna
  Future<void> jinBurtgeh(String jinText) async {
    await _repository.setWeight(_hen, _parcelId, jinText);
    await achaalah();
  }

  Future<void> uragshluulah() async {
    await _repository.advance(_hen, _parcelId);
    await achaalah();
  }
}
