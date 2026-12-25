import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import 'achaalagch_provider.dart';

// user nuur: zuvhun uuriin achaa
class UserParcelsProvider extends AchaalagchProvider<List<Parcel>> {
  UserParcelsProvider(this._repository, this._hen);

  final ParcelRepository _repository;
  final AppUser _hen;

  @override
  Future<List<Parcel>> unshih() => _repository.myParcels(_hen);

  Future<void> nemeh({
    required String trackCode,
    required String tailbar,
  }) async {
    await _repository.add(_hen, trackCode: trackCode, description: tailbar);
    await achaalah();
  }

  Future<void> zasah(
    int id, {
    required String trackCode,
    required String tailbar,
  }) async {
    await _repository.update(
      _hen,
      id,
      trackCode: trackCode,
      description: tailbar,
    );
    await achaalah();
  }

  Future<void> ustgah(int id) async {
    await _repository.delete(_hen, id);
    await achaalah();
  }
}
