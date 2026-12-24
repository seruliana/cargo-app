import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'achaalagch_provider.dart';

typedef AdminJagsaalt = ({
  List<EzentelParcel> achaanuud,
  Map<ParcelStatus, int> too,
});

// admin nuur: jagsaalt, hailt, shuult, tuluv burii too
class AdminParcelsProvider extends AchaalagchProvider<AdminJagsaalt> {
  AdminParcelsProvider(this._repository, this._hen);

  final ParcelRepository _repository;
  final AppUser _hen;

  String _hailt = '';
  ParcelStatus? _tuluv;

  // null bol buh tuluv
  ParcelStatus? get tuluv => _tuluv;
  bool get shuusen => _hailt.trim().isNotEmpty || _tuluv != null;

  @override
  Future<AdminJagsaalt> unshih() async => (
    achaanuud: await _repository.search(_hen, hailt: _hailt, tuluv: _tuluv),
    // too n hailt, shuultees hamaarahgui, niit achaanii too
    too: await _repository.countByStatus(_hen),
  );

  Future<void> haih(String text) {
    _hailt = text;
    return achaalah();
  }

  Future<void> shuuh(ParcelStatus? tuluv) {
    _tuluv = tuluv;
    notifyListeners();
    return achaalah();
  }
}
