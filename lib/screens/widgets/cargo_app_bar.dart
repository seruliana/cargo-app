import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

// buh delgetsiin deed heseg, 4 ungiin shiljilttei
class CargoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CargoAppBar({super.key, required this.garchig, this.actions});

  final String garchig;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(garchig, style: const TextStyle(fontWeight: FontWeight.bold)),
    actions: actions,
    foregroundColor: Colors.white,
    backgroundColor: Colors.transparent,
    flexibleSpace: const DecoratedBox(
      decoration: BoxDecoration(gradient: Ungu.shiljilt),
      child: SizedBox.expand(),
    ),
  );
}
