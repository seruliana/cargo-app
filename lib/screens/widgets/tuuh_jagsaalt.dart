import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../../models/parcel.dart';

// tuluv burt orson ognoo, huuchnaas shine ruu
class TuuhJagsaalt extends StatelessWidget {
  const TuuhJagsaalt({super.key, required this.tuuh});

  final List<StatusEntry> tuuh;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Төлөвийн түүх', style: Theme.of(context).textTheme.titleMedium),
      for (final t in tuuh)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.check_circle, color: Ungu.yagaan),
          title: Text(t.status.label),
          subtitle: Text(ognooText(t.changedAt)),
        ),
    ],
  );
}
