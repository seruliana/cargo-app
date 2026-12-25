import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../models/parcel.dart';

// delgerengui delgetsiin deed heseg, user admin 2uulaa ashiglana
class ParcelMedeelel extends StatelessWidget {
  const ParcelMedeelel({super.key, required this.parcel, this.ezen});

  final Parcel parcel;

  // zuvhun admin-d: ezniih n ner, utas
  final String? ezen;

  @override
  Widget build(BuildContext context) {
    final ezen = this.ezen;
    final jin = parcel.weightKg;
    final une = parcel.price;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(
              parcel.trackCode,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(parcel.description),
            if (ezen != null) Text('Эзэн: $ezen'),
            Text('Төлөв: ${parcel.status.label}'),
            Text('Жин: ${jin == null ? 'бүртгээгүй' : jinText(jin)}'),
            Text('Үнэ: ${une == null ? 'бодогдоогүй' : tugrug(une)}'),
          ],
        ),
      ),
    );
  }
}
