import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../../models/parcel.dart';

// jagsaaltiin neg mur: track code, tuluv, une
class ParcelCard extends StatelessWidget {
  const ParcelCard({super.key, required this.parcel, this.ezen, this.onTap});

  final Parcel parcel;

  // zuvhun admin-d: ezniih n ner, utas
  final String? ezen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final une = parcel.price;
    final ezen = this.ezen;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        title: Text(
          parcel.trackCode,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              parcel.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (ezen != null) Text(ezen),
            Text(
              parcel.status.label,
              style: const TextStyle(color: Ungu.baraanYagaan),
            ),
          ],
        ),
        trailing: Text(
          une == null ? 'Жинлээгүй' : tugrug(une),
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
    );
  }
}
