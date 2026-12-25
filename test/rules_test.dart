import 'package:cargo_app/core/app_config.dart';
import 'package:cargo_app/core/format.dart';
import 'package:cargo_app/core/parcel_rules.dart';
import 'package:cargo_app/core/password_hasher.dart';
import 'package:cargo_app/core/pricing.dart';
import 'package:cargo_app/core/validators.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/parcel.dart';
import 'package:cargo_app/models/parcel_status.dart';
import 'package:flutter_test/flutter_test.dart';

const admin = AppUser(
  id: 1,
  name: 'А',
  phone: '99000000',
  role: UserRole.admin,
);
const bat = AppUser(id: 2, name: 'Бат', phone: '99112233', role: UserRole.user);
const dorj = AppUser(
  id: 3,
  name: 'Дорж',
  phone: '88112233',
  role: UserRole.user,
);

Parcel parcel(ParcelStatus status, {double? weightKg}) => Parcel(
  id: 1,
  trackCode: 'ABCD1234',
  description: 'Гутал',
  ownerId: bat.id,
  status: status,
  weightKg: weightKg,
  createdAt: DateTime(2026),
);

void main() {
  group('үнэ', () {
    test('даалгаврын жишээнүүд (тариф 2500)', () {
      expect(uneBodoh(2.5, tarif: 2500), 6250);
      expect(uneBodoh(1.234, tarif: 2500), 3085);
      expect(uneBodoh(0.5, tarif: 2500), 3000);
    });

    test('өөрийн тариф: код 6-гаар төгссөн → 3100', () {
      expect(AppConfig.kgTarif, 3100);
      expect(uneBodoh(2), 6200);
    });
  });

  test('нийт төлбөрт олгосон, жинлээгүй ачаа орохгүй', () {
    Parcel p(ParcelStatus status, int? une) => Parcel(
      id: 1,
      trackCode: 'ABCD1234',
      description: 'Гутал',
      ownerId: bat.id,
      status: status,
      price: une,
      createdAt: DateTime(2026),
    );
    expect(niitTulbur([]), 0);
    expect(
      niitTulbur([
        p(ParcelStatus.registered, null),
        p(ParcelStatus.warehouse, 3000),
        p(ParcelStatus.arrived, 6200),
        p(ParcelStatus.delivered, 9000),
      ]),
      9200,
    );
  });

  group('validator', () {
    test('утас', () {
      expect(validatePhone('99112233'), isNull);
      expect(validatePhone('59112233'), isNotNull);
      expect(validatePhone('9911223'), isNotNull);
    });

    test('трак код', () {
      expect(validateTrackCode('abcd1234'), isNull);
      expect(validateTrackCode('ABC1234'), isNotNull);
      expect(validateTrackCode('A' * 21), isNotNull);
      expect(validateTrackCode('АБВГ1234'), isNotNull, reason: 'кирилл');
      expect(normalizeTrackCode(' abcd1234 '), 'ABCD1234');
    });

    test('жин', () {
      expect(validateWeight('1000'), isNull);
      expect(validateWeight('2,5'), isNull);
      expect(validateWeight('0'), isNotNull);
      expect(validateWeight('1000.1'), isNotNull);
      expect(validateWeight('NaN'), isNotNull);
      expect(validateWeight('abc'), isNotNull);
    });
  });

  group('төлөв ба эрх', () {
    test('дараалал', () {
      expect(ParcelStatus.registered.next, ParcelStatus.warehouse);
      expect(ParcelStatus.arrived.next, ParcelStatus.delivered);
      expect(ParcelStatus.delivered.next, isNull);
    });

    test('жингүй ачаа тээвэрт гарахгүй', () {
      expect(tuluvAldaa(admin, parcel(ParcelStatus.warehouse)), isNotNull);
      expect(
        tuluvAldaa(admin, parcel(ParcelStatus.warehouse, weightKg: 1)),
        isNull,
      );
    });

    test('хэрэглэгч жин, төлөв өөрчлөхгүй', () {
      expect(tuluvAldaa(bat, parcel(ParcelStatus.registered)), isNotNull);
      expect(jinAldaa(bat, parcel(ParcelStatus.warehouse)), isNotNull);
      expect(jinAldaa(admin, parcel(ParcelStatus.warehouse)), isNull);
      expect(jinAldaa(admin, parcel(ParcelStatus.registered)), isNotNull);
    });

    test('засах, устгах: зөвхөн эзэн, зөвхөн «Бүртгүүлсэн»', () {
      expect(zasahAldaa(bat, parcel(ParcelStatus.registered)), isNull);
      expect(zasahAldaa(dorj, parcel(ParcelStatus.registered)), isNotNull);
      expect(zasahAldaa(admin, parcel(ParcelStatus.registered)), isNotNull);
      expect(zasahAldaa(bat, parcel(ParcelStatus.warehouse)), isNotNull);
    });
  });

  test('нууц үг hash: ил харагдахгүй, salt бүр өөр', () {
    const hasher = PasswordHasher(iterations: 10);
    final hash = hasher.hash('secret1');
    expect(hash.contains('secret1'), isFalse);
    expect(hash == hasher.hash('secret1'), isFalse);
    expect(hasher.verify('secret1', hash), isTrue);
    expect(hasher.verify('secret2', hash), isFalse);
  });

  test('үнэ, жин, огноо харуулах хэлбэр', () {
    expect(tugrug(900), '900₮');
    expect(tugrug(3100000), '3,100,000₮');
    expect(jinText(2), '2 кг');
    expect(jinText(2.5), '2.5 кг');
    expect(ognooText(DateTime(2026, 1, 5, 9, 7)), '2026.01.05 09:07');
  });
}
