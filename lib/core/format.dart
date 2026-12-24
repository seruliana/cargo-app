// delgets deer haruulah text

// 1234567 -> 1,234,567₮
String tugrug(int une) {
  final too = une.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  return '$too₮';
}

// 2.0 -> 2 кг, 2.5 -> 2.5 кг
String jinText(double jin) =>
    '${jin == jin.roundToDouble() ? jin.toInt() : jin} кг';

// 2026.12.25 09:05
String ognooText(DateTime d) {
  String hoyor(int n) => n.toString().padLeft(2, '0');
  return '${d.year}.${hoyor(d.month)}.${hoyor(d.day)} '
      '${hoyor(d.hour)}:${hoyor(d.minute)}';
}
