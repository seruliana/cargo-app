# Карго апп

Гадаадаас ирэх ачааг бүртгэж, явцыг нь хянах Flutter апп. Мобайл апп хөгжүүлэлт хичээлийн улирлын шалгалтын даалгавар.

## Ажиллуулах

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

**Хэрэгтэй зүйл:** Flutter 3.35 буюу түүнээс шинэ (3.35, 3.38, 3.47, 3.50 дээр шалгасан), JDK 17+, Android эмулятор эсвэл утас. Төсөл зөвхөн Android дээр ажиллана.

## Туршилтын админ

Утас `99000000`, нууц үг `admin123`. Өгөгдлийн сан анх үүсэхэд нэмэгдэнэ.

## Тариф

Оюутны код 23b1num1396, сүүлийн цифр 6 → 2500 + 100 × 6 = **3100₮/кг**. Хамгийн бага үнэ 3000₮.

## Хавтасны бүтэц

```
lib/
  main.dart, app.dart   эхлүүлэх, давхаргуудыг холбох
  core/                 дүрэм: үнэ, validator, эрх ба төлөв, hash; router, өнгө
  models/               AppUser, Parcel, ParcelStatus, StatusEntry
  data/
    local/              SQLite: схем ба DAO (зөвхөн SQL)
    *_repository.dart   дүрэм шалгаад DAO дуудна
  providers/            UI-ийн төлөв: нэвтрэлт, ачааны жагсаалт, дэлгэрэнгүй
  screens/              дэлгэцүүд (SQL, дүрэм байхгүй)
    widgets/            дэлгэцүүдийн нийтлэг хэсэг
test/
```

Өгөгдлийн урсгал: Screen → Provider → Repository (дүрэм) → DAO (SQL) → SQLite.

Ролийн хамгаалалт: `core/router.dart` доторх `zamShalgah` зам бүрийг шалгаж, хэрэглэгч `/admin`, админ `/user` руу орвол өөрийнх нь нүүр рүү буцаана.

## Нэмэлт сангууд

- `crypto`: нууц үгийг PBKDF2-HMAC-SHA256-аар hash хийхэд
- `shared_preferences`: нэвтэрсэн хэрэглэгчийн id хадгалахад
- `sqflite_common_ffi`: тестэд SQLite ажиллуулахад

## Ашигласан эх сурвалж, AI

- Claude: төслийн анхны бүтэц, `core/` дүрмүүд, SQLite схем, router-ийн хамгаалалт, тестүүд
- Лаб 5: `openAppDatabase` функцийн хэлбэр

## Хийж амжаагүй зүйл

- [ ] Firebase ба Security Rules
- [ ] Дэлгэцийн 4–6 зураг, release APK, видео
