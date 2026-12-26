import '../models/parcel.dart';
import 'jagsaalt_provider.dart';

// user nuur: zuvhun uuriin achaa
class UserParcelsProvider extends JagsaaltProvider<List<Parcel>> {
  UserParcelsProvider(super.repository, super.hen);

  @override
  Future<List<Parcel>> unshih() => repository.myParcels(hen);

  Future<void> nemeh({
    required String trackCode,
    required String tailbar,
  }) async {
    await repository.add(hen, trackCode: trackCode, description: tailbar);
    await achaalah();
  }

  Future<void> zasah(
    int id, {
    required String trackCode,
    required String tailbar,
  }) async {
    await repository.update(
      hen,
      id,
      trackCode: trackCode,
      description: tailbar,
    );
    await achaalah();
  }

  Future<void> ustgah(int id) async {
    await repository.delete(hen, id);
    await achaalah();
  }
}
