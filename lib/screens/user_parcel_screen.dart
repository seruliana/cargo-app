import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_exception.dart';
import '../core/router.dart';
import '../data/parcel_repository.dart';
import '../models/parcel.dart';
import '../models/parcel_status.dart';
import '../providers/auth_provider.dart';
import '../providers/parcel_provider.dart';
import '../providers/user_parcels_provider.dart';
import 'widgets/asuuh.dart';
import 'widgets/cargo_app_bar.dart';
import 'widgets/parcel_medeelel.dart';
import 'widgets/tuluvt_body.dart';
import 'widgets/tuuh_jagsaalt.dart';

// uuriin neg achaa: jin, une, tuuh, zasah, ustgah
class UserParcelScreen extends StatelessWidget {
  const UserParcelScreen({super.key, required this.parcelId});

  final int parcelId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => ParcelProvider(
      context.read<ParcelRepository>(),
      context.read<AuthProvider>().hereglegch!,
      parcelId,
    )..achaalah(),
    child: Builder(
      builder: (context) => Scaffold(
        appBar: const CargoAppBar(garchig: 'Ачааны дэлгэрэнгүй'),
        body: TuluvtBody(
          provider: context.watch<ParcelProvider>(),
          builder: (u) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ParcelMedeelel(parcel: u.achaa.parcel),
              const SizedBox(height: 16),
              _ZasahUstgah(parcel: u.achaa.parcel),
              const SizedBox(height: 24),
              TuuhJagsaalt(tuuh: u.tuuh),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ZasahUstgah extends StatelessWidget {
  const _ZasahUstgah({required this.parcel});

  final Parcel parcel;

  Future<void> _zasah(BuildContext context) async {
    final provider = context.read<ParcelProvider>();
    await context.push(Routes.editParcel(parcel.id));
    // zasaad butsaj irehed shine utga haragdana
    await provider.achaalah();
  }

  Future<void> _ustgah(BuildContext context) async {
    final jagsaalt = context.read<UserParcelsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final tiim = await asuuh(
      context,
      garchig: 'Ачааг устгах уу?',
      tailbar: '${parcel.trackCode} устсаны дараа сэргээх боломжгүй.',
    );
    if (!tiim) return;
    try {
      await jagsaalt.ustgah(parcel.id);
      if (context.mounted) context.go(Routes.user);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(aldaaText(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    // tovch nuuhaas gadna repository bas shalgana
    if (parcel.status != ParcelStatus.registered) {
      return const Text(
        'Агуулахад ирсэн ачааг засах, устгах боломжгүй',
        textAlign: TextAlign.center,
      );
    }
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: FilledButton(
            onPressed: () => _zasah(context),
            child: const Text('Засах'),
          ),
        ),
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () => _ustgah(context),
            child: const Text('Устгах'),
          ),
        ),
      ],
    );
  }
}
