import 'parcel_provider.dart';

// admin delgerengui: unshihaas gadna jin burtgej, tuluv uragshluulna
class AdminParcelProvider extends ParcelProvider {
  AdminParcelProvider(super.repository, super.hen, super.parcelId);

  // durem zurchvul AppException shidne, delgets n barij haruulna
  Future<void> jinBurtgeh(String jinText) async {
    await repository.setWeight(hen, parcelId, jinText);
    await achaalah();
  }

  Future<void> uragshluulah() async {
    await repository.advance(hen, parcelId);
    await achaalah();
  }
}
