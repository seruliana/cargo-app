import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/parcel.dart';
import '../providers/user_parcels_provider.dart';
import 'widgets/cargo_app_bar.dart';
import 'widgets/parcel_form.dart';
import 'widgets/tuluvt_body.dart';

class EditParcelScreen extends StatelessWidget {
  const EditParcelScreen({super.key, required this.parcelId});

  final int parcelId;

  // jagsaalt zuvhun uuriinh n tul busdiin achaa end oldohgui
  Parcel? _oloh(List<Parcel> achaanuud) =>
      achaanuud.where((p) => p.id == parcelId).firstOrNull;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const CargoAppBar(garchig: 'Ачаа засах'),
    body: TuluvtBody(
      provider: context.watch<UserParcelsProvider>(),
      hoosonText: (u) => _oloh(u) == null ? 'Ачаа олдсонгүй' : null,
      builder: (u) => ParcelForm(
        parcel: _oloh(u),
        submitLabel: 'Хадгалах',
        onSubmit: (trackCode, tailbar) async {
          await context.read<UserParcelsProvider>().zasah(
            parcelId,
            trackCode: trackCode,
            tailbar: tailbar,
          );
          if (context.mounted) context.pop();
        },
      ),
    ),
  );
}
