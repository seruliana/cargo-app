import 'parcel_status.dart';

class Parcel {
  const Parcel({
    required this.id,
    required this.trackCode,
    required this.description,
    required this.ownerId,
    required this.status,
    required this.createdAt,
    this.weightKg,
    this.price,
  });

  factory Parcel.fromMap(Map<String, Object?> map) => Parcel(
    id: map['id'] as int,
    trackCode: map['track_code'] as String,
    description: map['description'] as String,
    ownerId: map['owner_id'] as int,
    status: ParcelStatus.values.byName(map['status'] as String),
    createdAt: DateTime.parse(map['created_at'] as String),
    weightKg: (map['weight_kg'] as num?)?.toDouble(),
    price: map['price'] as int?,
  );

  final int id;
  final String trackCode;
  final String description;
  final int ownerId;
  final ParcelStatus status;
  final DateTime createdAt;

  // admin jinleh hurtel 2uulaa null
  final double? weightKg;
  final int? price;
}

// admin-d haragdah achaa: ezniih n ner, utastai
class EzentelParcel {
  const EzentelParcel({
    required this.parcel,
    required this.ezniiNer,
    required this.ezniiUtas,
  });

  factory EzentelParcel.fromMap(Map<String, Object?> map) => EzentelParcel(
    parcel: Parcel.fromMap(map),
    ezniiNer: map['owner_name'] as String,
    ezniiUtas: map['owner_phone'] as String,
  );

  final Parcel parcel;
  final String ezniiNer;
  final String ezniiUtas;
}

// tuuhiin neg mur
class StatusEntry {
  const StatusEntry({required this.status, required this.changedAt});

  factory StatusEntry.fromMap(Map<String, Object?> map) => StatusEntry(
    status: ParcelStatus.values.byName(map['status'] as String),
    changedAt: DateTime.parse(map['changed_at'] as String),
  );

  final ParcelStatus status;
  final DateTime changedAt;
}
