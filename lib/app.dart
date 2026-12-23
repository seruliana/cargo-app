import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'core/router.dart';
import 'data/auth_repository.dart';
import 'data/local/parcel_dao.dart';
import 'data/local/user_dao.dart';
import 'data/parcel_repository.dart';

class CargoApp extends StatefulWidget {
  const CargoApp({super.key, required this.database, required this.prefs});

  final Database database;
  final SharedPreferences prefs;

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // db -> dao -> repository
    return MultiProvider(
      providers: [
        Provider(
          create: (_) => AuthRepository(UserDao(widget.database), widget.prefs),
        ),
        Provider(create: (_) => ParcelRepository(ParcelDao(widget.database))),
      ],
      child: MaterialApp.router(
        title: 'Карго',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.teal),
        routerConfig: _router,
      ),
    );
  }
}
