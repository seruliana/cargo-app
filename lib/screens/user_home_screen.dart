import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../core/pricing.dart';
import '../core/router.dart';
import '../models/parcel.dart';
import '../providers/user_parcels_provider.dart';
import 'widgets/cargo_app_bar.dart';
import 'widgets/logout_button.dart';
import 'widgets/parcel_card.dart';
import 'widgets/sync_tuluv.dart';
import 'widgets/tuluvt_body.dart';

// uuriin achaanii jagsaalt, deer n niit tulbur
class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserParcelsProvider>();
    return Scaffold(
      appBar: CargoAppBar(
        garchig: 'Миний ачаа',
        actions: [
          ShinechlehTovch(provider: provider),
          const LogoutButton(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Ачаа нэмэх',
        onPressed: () => context.go(Routes.addParcel),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          SyncAnhaaruulga(provider: provider),
          Expanded(
            child: TuluvtBody(
              provider: provider,
              hoosonText: (achaanuud) => achaanuud.isEmpty ? 'Ачаа алга' : null,
              builder: (achaanuud) => Column(
                children: [
                  _NiitTulbur(achaanuud: achaanuud),
                  Expanded(
                    child: ListView.builder(
                      // suuliin mur "+" tovchnii door orohgui
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
                      itemCount: achaanuud.length,
                      itemBuilder: (_, i) => ParcelCard(
                        parcel: achaanuud[i],
                        onTap: () =>
                            context.go(Routes.userParcel(achaanuud[i].id)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NiitTulbur extends StatelessWidget {
  const _NiitTulbur({required this.achaanuud});

  final List<Parcel> achaanuud;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Flexible(child: Text('Олгоогүй ачааны нийт төлбөр')),
        Text(
          tugrug(niitTulbur(achaanuud)),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    ),
  );
}
