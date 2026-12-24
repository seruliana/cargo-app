import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'widgets/cargo_app_bar.dart';
import 'widgets/logout_button.dart';

// TODO: uuriin achaanii jagsaalt, niit tulbur, achaa nemeh
class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // garah uyed neg agshin null bolno
    final ner = context.watch<AuthProvider>().hereglegch?.name ?? '';
    return Scaffold(
      appBar: CargoAppBar(
        garchig: 'Миний ачаа',
        actions: const [LogoutButton()],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [Text('Сайн байна уу, $ner'), const Text('Ачаа алга')],
        ),
      ),
    );
  }
}
