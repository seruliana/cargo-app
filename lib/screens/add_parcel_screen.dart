import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router.dart';
import '../providers/user_parcels_provider.dart';
import 'widgets/cargo_app_bar.dart';
import 'widgets/parcel_form.dart';

class AddParcelScreen extends StatelessWidget {
  const AddParcelScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const CargoAppBar(garchig: 'Ачаа нэмэх'),
    body: ParcelForm(
      submitLabel: 'Нэмэх',
      onSubmit: (trackCode, tailbar) async {
        await context.read<UserParcelsProvider>().nemeh(
          trackCode: trackCode,
          tailbar: tailbar,
        );
        if (context.mounted) context.go(Routes.user);
      },
    ),
  );
}
