// achaanii erh, tuluviin durmuud
// bolno gevel null, ugui bol yagaad bolohguig butsaana

import '../models/app_user.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';

// zasah, ustgah: zuvhun ezen n, registered uyed
String? zasahAldaa(AppUser hen, Parcel parcel) {
  if (hen.isAdmin || parcel.ownerId != hen.id) {
    return 'Зөвхөн өөрийн ачааг засаж, устгана';
  }
  if (parcel.status != ParcelStatus.registered) {
    return 'Зөвхөн «${ParcelStatus.registered.label}» төлөвт засаж, устгана';
  }
  return null;
}

// jin: zuvhun admin, warehouse uyed
String? jinAldaa(AppUser hen, Parcel parcel) {
  if (!hen.isAdmin) return 'Зөвхөн админ жин бүртгэнэ';
  if (parcel.status != ParcelStatus.warehouse) {
    return 'Зөвхөн «${ParcelStatus.warehouse.label}» төлөвт жин бүртгэнэ';
  }
  return null;
}

// tuluv: zuvhun admin, jingui bol inTransit bolohgui
// status.next-ees l avdag bolohoor algasah, butsaah bolomjgui
String? tuluvAldaa(AppUser hen, Parcel parcel) {
  if (!hen.isAdmin) return 'Зөвхөн админ төлөв солино';
  final daraagiin = parcel.status.next;
  if (daraagiin == null) return 'Ачааг аль хэдийн олгосон';
  if (daraagiin == ParcelStatus.inTransit && parcel.weightKg == null) {
    return 'Эхлээд жинг бүртгэнэ үү';
  }
  return null;
}
