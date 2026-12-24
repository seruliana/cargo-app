import 'package:flutter/foundation.dart';

// user-t shuud haruulj boloh aldaa
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

// AppException bol uuriin text, busad aldaag user-t delgerenguigeer haruulahgui
String aldaaText(Object e) {
  if (e is AppException) return e.message;
  debugPrint('aldaa: $e');
  return 'Алдаа гарлаа. Дахин оролдоно уу';
}
