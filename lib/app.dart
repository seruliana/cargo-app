import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'core/app_theme.dart';
import 'core/router.dart';
import 'data/auth_repository.dart';
import 'data/cloud/cloud_store.dart';
import 'data/local/parcel_dao.dart';
import 'data/local/user_dao.dart';
import 'data/parcel_repository.dart';
import 'providers/auth_provider.dart';

class CargoApp extends StatefulWidget {
  const CargoApp({
    super.key,
    required this.database,
    required this.prefs,
    required this.cloud,
  });

  final Database database;
  final SharedPreferences prefs;
  final CloudStore cloud;

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  // router auth-iig sonsdog tul 2uulaa end neg l udaa uusne
  late final _auth = AuthProvider(
    AuthRepository(UserDao(widget.database), widget.prefs, widget.cloud),
  );
  late final _router = createRouter(_auth);

  @override
  void initState() {
    super.initState();
    _auth.restore();
  }

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // db, cloud -> repository -> provider
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        Provider(
          create: (_) => ParcelRepository(
            ParcelDao(widget.database),
            UserDao(widget.database),
            widget.cloud,
          ),
          dispose: (_, repository) => repository.haah(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Карго',
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        routerConfig: _router,
      ),
    );
  }
}
