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

Утас `99000000`, нууц үг `admin123`. SQLite анх үүсэхэд болон Firebase дээр бэлэн байна.

## Тариф

Оюутны код 23b1num1396, сүүлийн цифр 6 → 2500 + 100 × 6 = **3100₮/кг**. Хамгийн бага үнэ 3000₮.

## Дэлгэцийн зураг

| Миний ачаа, нийт төлбөр | Ачаа нэмэх | Дэлгэрэнгүй: засах, устгах |
|---|---|---|
| <img src="screenshots/user%20home.png" width="220"> | <img src="screenshots/user%20nemeh.png" width="220"> | <img src="screenshots/user%20achaa%20zasah.png" width="220"> |

| Админ: хайлт, шүүлт, тоо | Админ: төлөвийн түүх |
|---|---|
| <img src="screenshots/admin%20home.png" width="220"> | <img src="screenshots/admin%20track.png" width="220"> |

## Хавтасны бүтэц

```
lib/
  main.dart, app.dart   эхлүүлэх, давхаргуудыг холбох
  core/                 дүрэм: үнэ, validator, эрх ба төлөв, hash; router, өнгө
  models/               AppUser, Parcel, ParcelStatus, StatusEntry
  data/
    local/              SQLite: схем ба DAO (зөвхөн SQL)
    cloud/              Firebase Auth, Firestore
    *_repository.dart   дүрэм шалгаад DAO дуудна
  providers/            UI-ийн төлөв: нэвтрэлт, ачааны жагсаалт, дэлгэрэнгүй
  screens/              дэлгэцүүд (SQL, дүрэм байхгүй)
    widgets/            дэлгэцүүдийн нийтлэг хэсэг
test/
```

Өгөгдлийн урсгал: Screen → Provider → Repository (дүрэм) → Firestore, дараа нь DAO (SQL) → SQLite.

## Firebase ба SQLite

- Бичих үед эхлээд Firestore, дараа нь SQLite-д бичнэ. Сервер татгалзвал SQLite өөрчлөгдөхгүй.
- Firestore-ийг `snapshots()`-оор сонсож, өөрчлөгдөх бүрт SQLite руу хуулна. Дэлгэцүүд үргэлж SQLite-аас уншина.
- Интернэтгүй үед Firestore бичилтийг утсанд хадгалаад, холбогдмогц илгээнэ. Сервер сүүлд нь татгалзвал (жишээ нь трак код давхардсан) нүүр дэлгэцэд мэдэгдэж, өөрчлөлт буцна.
- Бүртгүүлэхэд интернэт хэрэгтэй. Интернэтгүй үед тухайн утсанд өмнө нэвтэрсэн хүн хадгалсан hash-аар нэвтэрч, зөвхөн харна.
- Firebase Auth утас, нууц үгээр нэвтрүүлдэггүй тул утсыг `99112233@cargo.example.com` хэлбэрт оруулдаг.
- `firestore.rules`: хэрэглэгч зөвхөн өөрийн ачааг харж, «Бүртгүүлсэн» төлөвт засаж, устгана. Жин, үнэ, төлөвийг зөвхөн админ, зөвхөн нэг алхмаар өөрчилнө. Ролио өөрөө сольж чадахгүй.

Ролийн хамгаалалт: `core/router.dart` доторх `zamShalgah` зам бүрийг шалгаж, хэрэглэгч `/admin`, админ `/user` руу орвол өөрийнх нь нүүр рүү буцаана.

## Нэмэлт сангууд

- `firebase_core`, `firebase_auth`, `cloud_firestore`: даалгаварт шаардсан Firebase
- `crypto`: нууц үгийг PBKDF2-HMAC-SHA256-аар hash хийхэд
- `shared_preferences`: нэвтэрсэн хэрэглэгчийн id хадгалахад
- `sqflite_common_ffi`: тестэд SQLite ажиллуулахад

## Ашигласан эх сурвалж, AI

- Claude: төслийн анхны бүтэц, `core/` дүрмүүд, SQLite схем, router-ийн хамгаалалт, Security Rules, тестүүд

## Хийж амжаагүй зүйл

- [ ] Release APK, видео
