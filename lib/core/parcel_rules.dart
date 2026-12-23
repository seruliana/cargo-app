// achaanii erh, tuluviin durmuud
// bolno gevel null, ugui bol yagaad bolohguig butsaana

import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';

// zasah, ustgah: zuvhun ezen n, registered uyed
String? editError(AppUser actor, Parcel parcel) {
  if (actor.isAdmin || parcel.ownerId != actor.id) {
    return 'Зөвхөн өөрийн ачааг засаж, устгана';
  }
  if (parcel.status != ParcelStatus.registered) {
    return 'Зөвхөн «${ParcelStatus.registered.label}» төлөвт засаж, устгана';
  }
  return null;
}

// jin: zuvhun admin, warehouse uyed
String? weighError(AppUser actor, Parcel parcel) {
  if (!actor.isAdmin) return 'Зөвхөн админ жин бүртгэнэ';
  if (parcel.status != ParcelStatus.warehouse) {
    return 'Зөвхөн «${ParcelStatus.warehouse.label}» төлөвт жин бүртгэнэ';
  }
  return null;
}

// tuluv: zuvhun admin, jingui bol inTransit bolohgui
// next-ees l avdag bolohoor algasah, butsaah bolomjgui
String? advanceError(AppUser actor, Parcel parcel) {
  if (!actor.isAdmin) return 'Зөвхөн админ төлөв солино';
  final next = parcel.status.next;
  if (next == null) return 'Ачааг аль хэдийн олгосон';
  if (next == ParcelStatus.inTransit && parcel.weightKg == null) {
    return 'Эхлээд жинг бүртгэнэ үү';
  }
  return null;
}
