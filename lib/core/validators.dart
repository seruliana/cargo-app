// zuv bol null, buruu bol aldaanii text butsaana
// repository bas eniig ashiglana

import 'app_config.dart';

String? validateName(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Нэрээ оруулна уу';
  if (v.length < 2) return 'Нэр хамгийн багадаа 2 тэмдэгт';
  return null;
}

String? validatePhone(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Утасны дугаараа оруулна уу';
  if (!RegExp(r'^[6-9][0-9]{7}$').hasMatch(v)) {
    return 'Утас 8 оронтой, 6–9-өөр эхэлнэ';
  }
  return null;
}

String? validatePassword(String? value) {
  final v = value ?? '';
  if (v.isEmpty) return 'Нууц үгээ оруулна уу';
  if (v.length < 6) return 'Нууц үг хамгийн багадаа 6 тэмдэгт';
  return null;
}

String? validateTrackCode(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Трак кодоо оруулна уу';
  if (!RegExp(r'^[A-Za-z0-9]{8,20}$').hasMatch(v)) {
    return 'Трак код 8–20 латин үсэг, тоо байна';
  }
  return null;
}

String? validateDescription(String? value) {
  if ((value?.trim() ?? '').isEmpty) return 'Барааны тайлбар оруулна уу';
  return null;
}

String? validateWeight(String? value) {
  final kg = parseWeight(value);
  if (kg == null) return 'Жинг тоогоор оруулна уу';
  // NaN orj irvel bas end barigdana
  if (!(kg > 0) || kg > AppConfig.maxWeightKg) {
    return 'Жин 0-ээс их, ${AppConfig.maxWeightKg} кг хүртэл байна';
  }
  return null;
}

// 2,5 bolon 2.5 hoyulaa bolno
double? parseWeight(String? value) =>
    double.tryParse((value ?? '').trim().replaceAll(',', '.'));

// track code-iig tom usgeer hadgalna
String normalizeTrackCode(String value) => value.trim().toUpperCase();
