import 'package:go_router/go_router.dart';

import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../screens/admin_home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/user_home_screen.dart';

class Routes {
  Routes._();

  static const splash = '/';
  static const login = '/login';
  static const register = '/login/register';
  static const user = '/user';
  static const admin = '/admin';
}

// zam burd shalgana: null bol oruulna, ugui bol butsaah zam
// tovch nuuh hangaltgui, /admin ruu shuud orson ch end barigdana
String? zamShalgah(
  String path, {
  required bool shalgajBaina,
  required AppUser? user,
}) {
  if (shalgajBaina) return path == Routes.splash ? null : Routes.splash;
  if (user == null) return _dotorhZam(path, Routes.login) ? null : Routes.login;
  final nuur = user.isAdmin ? Routes.admin : Routes.user;
  return _dotorhZam(path, nuur) ? null : nuur;
}

// /admin bolon /admin/... taarna, /administrator taarahgui
bool _dotorhZam(String zam, String undes) =>
    zam == undes || zam.startsWith('$undes/');

GoRouter createRouter(AuthProvider auth) => GoRouter(
  // login, logout bolohod redirect dahin ajillana
  refreshListenable: auth,
  redirect: (_, state) => zamShalgah(
    state.uri.path,
    shalgajBaina: auth.shalgajBaina,
    user: auth.hereglegch,
  ),
  routes: [
    GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
    GoRoute(
      path: Routes.login,
      builder: (_, _) => const LoginScreen(),
      routes: [
        // login dotor bairlasan bolohoor back tovch login ruu butsaana
        GoRoute(path: 'register', builder: (_, _) => const RegisterScreen()),
      ],
    ),
    GoRoute(path: Routes.user, builder: (_, _) => const UserHomeScreen()),
    GoRoute(path: Routes.admin, builder: (_, _) => const AdminHomeScreen()),
  ],
);
