import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/cloud/firebase_cloud.dart';
import 'data/local/app_database.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  final firestore = FirebaseFirestore.instance;
  // internetgui uyed bichsen zuiliig utsandaa hadgalaad, holbogdmogts ilgeene
  firestore.settings = const Settings(persistenceEnabled: true);
  final database = await openAppDatabase();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    CargoApp(
      database: database,
      prefs: prefs,
      cloud: FirebaseCloud(FirebaseAuth.instance, firestore),
    ),
  );
}
