import '../models/parcel.dart';
import '../models/parcel_status.dart';
import 'jagsaalt_provider.dart';

typedef AdminJagsaalt = ({
  List<EzentelParcel> achaanuud,
  Map<ParcelStatus, int> too,
});

// admin nuur: jagsaalt, hailt, shuult, tuluv burii too
class AdminParcelsProvider extends JagsaaltProvider<AdminJagsaalt> {
  AdminParcelsProvider(super.repository, super.hen);

  String _hailt = '';
  ParcelStatus? _tuluv;

  // null bol buh tuluv
  ParcelStatus? get tuluv => _tuluv;
  bool get shuusen => _hailt.trim().isNotEmpty || _tuluv != null;

  @override
  Future<AdminJagsaalt> unshih() async => (
    achaanuud: await repository.search(hen, hailt: _hailt, tuluv: _tuluv),
    // too n hailt, shuultees hamaarahgui, niit achaanii too
    too: await repository.countByStatus(hen),
  );

  Future<void> haih(String text) {
    _hailt = text;
    return achaalah();
  }

  Future<void> shuuh(ParcelStatus? tuluv) {
    _tuluv = tuluv;
    medegdeh();
    return achaalah();
  }
}
