import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import '../providers/admin_parcels_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/user_parcels_provider.dart';
import '../screens/add_parcel_screen.dart';
import '../screens/admin_home_screen.dart';
import '../screens/admin_parcel_screen.dart';
import '../screens/edit_parcel_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/user_home_screen.dart';
import '../screens/user_parcel_screen.dart';

class Routes {
  Routes._();

  static const splash = '/';
  static const login = '/login';
  static const register = '/login/register';
  static const user = '/user';
  static const admin = '/admin';
  static const addParcel = '/user/add';

  static String userParcel(int id) => '/user/parcels/$id';
  static String editParcel(int id) => '/user/parcels/$id/edit';
  static String adminParcel(int id) => '/admin/parcels/$id';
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

// zam dahi id, too bish bol 0: tiim achaa baihgui tul "oldsongui" garna
int _id(GoRouterState state) => int.tryParse(state.pathParameters['id']!) ?? 0;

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
    // ShellRoute: dotorh delgetsuud neg jagsaaltiin provider-iig huvaaltsana
    // garahad ustaj, daraagiin hun nevtrehed shineer uusne
    ShellRoute(
      builder: (_, _, child) => ChangeNotifierProvider(
        create: (context) => UserParcelsProvider(
          context.read<ParcelRepository>(),
          context.read<AuthProvider>().hereglegch!,
        )..shinechleh(),
        child: child,
      ),
      routes: [
        GoRoute(
          path: Routes.user,
          builder: (_, _) => const UserHomeScreen(),
          routes: [
            GoRoute(path: 'add', builder: (_, _) => const AddParcelScreen()),
            GoRoute(
              path: 'parcels/:id',
              builder: (_, state) => UserParcelScreen(parcelId: _id(state)),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (_, state) => EditParcelScreen(parcelId: _id(state)),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    ShellRoute(
      builder: (_, _, child) => ChangeNotifierProvider(
        create: (context) => AdminParcelsProvider(
          context.read<ParcelRepository>(),
          context.read<AuthProvider>().hereglegch!,
        )..shinechleh(),
        child: child,
      ),
      routes: [
        GoRoute(
          path: Routes.admin,
          builder: (_, _) => const AdminHomeScreen(),
          routes: [
            GoRoute(
              path: 'parcels/:id',
              builder: (_, state) => AdminParcelScreen(parcelId: _id(state)),
            ),
          ],
        ),
      ],
    ),
  ],
);
