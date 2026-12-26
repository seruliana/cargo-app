import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/app_config.dart';
import '../../core/password_hasher.dart';
import '../../models/app_user.dart';

const _dbName = 'cargo.db';
// 2: users.uid nemsen (Firebase)
const _dbVersion = 2;

// users -> parcels -> status_history
// test deer factory, path-iig gadnaas ugnu
Future<Database> openAppDatabase({
  DatabaseFactory? factory,
  String? path,
}) async {
  final f = factory ?? databaseFactory;
  final dbPath = path ?? p.join(await f.getDatabasesPath(), _dbName);
  return f.openDatabase(
    dbPath,
    options: OpenDatabaseOptions(
      version: _dbVersion,
      // sqlite-d foreign key default-aar untraalttai
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      // v1-iin achaa Firebase-d baihgui tul huuchin table-uudiig shineer uusgene
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute('DROP TABLE status_history');
        await db.execute('DROP TABLE parcels');
        await db.execute('DROP TABLE users');
        await _createTables(db);
      },
      onCreate: (db, version) => _createTables(db),
    ),
  );
}

Future<void> _createTables(Database db) async {
  await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            uid TEXT UNIQUE,
            name TEXT NOT NULL,
            phone TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL,
            role TEXT NOT NULL CHECK(role IN ('user', 'admin')),
            created_at TEXT NOT NULL
          )''');
  await db.execute('''
          CREATE TABLE parcels(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            track_code TEXT NOT NULL UNIQUE,
            description TEXT NOT NULL,
            owner_id INTEGER NOT NULL REFERENCES users(id),
            status TEXT NOT NULL,
            weight_kg REAL,
            price INTEGER,
            created_at TEXT NOT NULL
          )''');
  await db.execute('''
          CREATE TABLE status_history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            parcel_id INTEGER NOT NULL
              REFERENCES parcels(id) ON DELETE CASCADE,
            status TEXT NOT NULL,
            changed_at TEXT NOT NULL,
            UNIQUE(parcel_id, status)
          )''');
  await db.execute('CREATE INDEX idx_parcels_owner ON parcels(owner_id)');

  // test admin, app-aas admin burtguuleh bolomjgui
  await db.insert('users', {
    'name': AppConfig.adminName,
    'phone': AppConfig.adminPhone,
    'password_hash': const PasswordHasher().hash(AppConfig.adminPassword),
    'role': UserRole.admin.name,
    'created_at': DateTime.now().toIso8601String(),
  });
}
