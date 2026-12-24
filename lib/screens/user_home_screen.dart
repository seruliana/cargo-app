import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router.dart';
import '../providers/user_parcels_provider.dart';
import 'widgets/cargo_app_bar.dart';
import 'widgets/logout_button.dart';
import 'widgets/parcel_card.dart';
import 'widgets/tuluvt_body.dart';

// TODO: niit tulbur, delgerengui, zasah, ustgah
class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CargoAppBar(
        garchig: 'Миний ачаа',
        actions: [LogoutButton()],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Ачаа нэмэх',
        onPressed: () => context.go(Routes.addParcel),
        child: const Icon(Icons.add),
      ),
      body: TuluvtBody(
        provider: context.watch<UserParcelsProvider>(),
        hoosonText: (achaanuud) => achaanuud.isEmpty ? 'Ачаа алга' : null,
        builder: (achaanuud) => ListView.builder(
          // suuliin mur "+" tovchnii door orohgui
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
          itemCount: achaanuud.length,
          itemBuilder: (_, i) => ParcelCard(parcel: achaanuud[i]),
        ),
      ),
    );
  }
}
