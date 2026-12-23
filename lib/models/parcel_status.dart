// daraalal n chuhal, bairiig n solij bolohgui
// db-d name-eer n hadgalna
enum ParcelStatus {
  registered('Бүртгүүлсэн'),
  warehouse('Агуулахад ирсэн'),
  inTransit('Тээвэрлэж байна'),
  arrived('УБ-д ирсэн'),
  delivered('Олгосон');

  const ParcelStatus(this.label);

  final String label;

  // daraagiin tuluv, suuliinh bol null
  ParcelStatus? get next =>
      index + 1 < values.length ? values[index + 1] : null;
}
