import 'package:go_router/go_router.dart';

import '../screens/home_screen.dart';

// TODO: /login, /register, /user, /admin zam + role-iin redirect
GoRouter createRouter() => GoRouter(
  routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
);
