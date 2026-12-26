import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router.dart';
import '../models/parcel_status.dart';
import '../providers/admin_parcels_provider.dart';
import 'widgets/cargo_app_bar.dart';
import 'widgets/logout_button.dart';
import 'widgets/parcel_card.dart';
import 'widgets/sync_tuluv.dart';
import 'widgets/tuluvt_body.dart';

// buh achaa: hailt, tuluvuur shuuh, tuluv burii too
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminParcelsProvider>();
    return Scaffold(
      appBar: CargoAppBar(
        garchig: 'Админ: бүх ачаа',
        actions: [
          ShinechlehTovch(provider: provider),
          const LogoutButton(),
        ],
      ),
      body: Column(
        children: [
          SyncAnhaaruulga(provider: provider),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              onChanged: provider.haih,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Трак код эсвэл утас',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          _TuluvShuult(provider: provider),
          Expanded(
            child: TuluvtBody(
              provider: provider,
              hoosonText: (u) => u.achaanuud.isNotEmpty
                  ? null
                  : (provider.shuusen ? 'Илэрц олдсонгүй' : 'Ачаа алга'),
              builder: (u) => ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: u.achaanuud.length,
                itemBuilder: (_, i) {
                  final achaa = u.achaanuud[i];
                  return ParcelCard(
                    parcel: achaa.parcel,
                    ezen: '${achaa.ezniiNer} · ${achaa.ezniiUtas}',
                    onTap: () =>
                        context.go(Routes.adminParcel(achaa.parcel.id)),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// tuluv burii tovch, ard n heden achaa baigaa
class _TuluvShuult extends StatelessWidget {
  const _TuluvShuult({required this.provider});

  final AdminParcelsProvider provider;

  @override
  Widget build(BuildContext context) {
    final too = provider.ugugdul?.too ?? const <ParcelStatus, int>{};
    final niit = too.values.fold(0, (a, b) => a + b);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          ChoiceChip(
            label: Text('Бүгд: $niit'),
            selected: provider.tuluv == null,
            onSelected: (_) => provider.shuuh(null),
          ),
          for (final s in ParcelStatus.values)
            ChoiceChip(
              label: Text('${s.label}: ${too[s] ?? 0}'),
              selected: provider.tuluv == s,
              onSelected: (_) => provider.shuuh(s),
            ),
        ],
      ),
    );
  }
}
