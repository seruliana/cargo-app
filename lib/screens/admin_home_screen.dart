import 'package:material_ui/material_ui.dart';

import 'widgets/cargo_app_bar.dart';
import 'widgets/logout_button.dart';

// TODO: buh achaa, hailt, shuult, tuluv burii too
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CargoAppBar(
        garchig: 'Админ: бүх ачаа',
        actions: const [LogoutButton()],
      ),
      body: const Center(child: Text('Ачаа алга')),
    );
  }
}
