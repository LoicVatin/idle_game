import 'package:flutter/foundation.dart';
import 'package:idle_game/data/datasource/local/default_data.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class AppDatabase {
  AppDatabase._();

  static const String fileName = "idle_game.db";
  static const int schemaVersion = 1;

  static Database? _database;

  static Database get instance {
    final database = _database;
    if (database == null) {
      throw StateError("Database null");
    }
    return database;
  }

  static bool get isInitialized => _database != null;

  static Future<void> init() async {
    if (isInitialized) return;

    _initDatabaseFactory();

    _database = await openDatabase(
      join(await getDatabasesPath(), fileName),
      version: schemaVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  static void _initDatabaseFactory() {
    // replace with BuildContextHelper methods
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      return;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        databaseFactory = databaseFactorySqflitePlugin;
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
    }
  }

  static Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future _onCreate(Database db, int version) async {
    // Referential
    await db.execute('''
      CREATE TABLE resource_type_referential (
        id    INTEGER PRIMARY KEY,
        name  TEXT NOT NULL UNIQUE,
        icon  TEXT NOT NULL,
        color INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE creature_referential (
        id                INTEGER PRIMARY KEY,
        name              TEXT NOT NULL,
        primary_icon      TEXT NOT NULL,
        secondary_icon    TEXT NOT NULL,
        sprite_sheet      TEXT,
        max_level         INTEGER NOT NULL,
        default_health    REAL NOT NULL,
        health_increment  REAL NOT NULL,
        default_stamina   REAL NOT NULL,
        stamina_increment REAL NOT NULL,
        default_damage    REAL NOT NULL,
        damage_increment  REAL NOT NULL,
        stamina_cost      REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE loot_pool_referential (
        creature_id       INTEGER NOT NULL,
        resource_type_id  INTEGER NOT NULL,
        drop_rate         REAL NOT NULL,
        amount            REAL NOT NULL,
        FOREIGN KEY (creature_id)
          REFERENCES creature_referential (id),
        FOREIGN KEY (resource_type_id)
          REFERENCES resource_type_referential (id),
        PRIMARY KEY (creature_id, resource_type_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE scene_referential (
        id                            INTEGER PRIMARY KEY,
        type                          TEXT NOT NULL CHECK (type IN ('encounter', 'rest')),
        name                          TEXT NOT NULL,
        icon                          TEXT NOT NULL,
        background_color              INTEGER NOT NULL,
        sprite_sheet                  TEXT,
        generation_rate_max_level     INTEGER NOT NULL,
        generation_rate_default_level INTEGER NOT NULL,
        upgrade_cost_resource_type_id INTEGER NOT NULL,
        health_regen_per_second       REAL,
        stamina_regen_per_second      REAL,
        FOREIGN KEY (upgrade_cost_resource_type_id)
          REFERENCES resource_type_referential (id)
      )
      ''');

    await db.execute('''
      CREATE TABLE scene_encounters_referential (
        creature_id     INTEGER NOT NULL,
        scene_id        INTEGER NOT NULL,
        encounter_rate  REAL NOT NULL,
        FOREIGN KEY (creature_id)
          REFERENCES creature_referential (id),
        FOREIGN KEY (scene_id)
          REFERENCES scene_referential (id),
        PRIMARY KEY (creature_id, scene_id)
      )
      ''');

    await db.execute('''
      CREATE TABLE adventure_referential (
        id              INTEGER PRIMARY KEY,
        name            TEXT NOT NULL,
        first_scene_id  INTEGER NOT NULL,
        second_scene_id INTEGER NOT NULL,
        third_scene_id  INTEGER NOT NULL,
        FOREIGN KEY (first_scene_id)
          REFERENCES scene_referential (id),
        FOREIGN KEY (second_scene_id)
          REFERENCES scene_referential (id),
        FOREIGN KEY (third_scene_id)
          REFERENCES scene_referential (id)
      )
      ''');

    // Dynamic
    await db.execute('''
      CREATE TABLE resource (
        id                INTEGER PRIMARY KEY,
        amount            REAL NOT NULL,
        resource_type_id  INTEGER NOT NULL,
        FOREIGN KEY (resource_type_id)
          REFERENCES resource_type_referential (id)
      )
      ''');

    await db.execute('''
      CREATE TABLE playground (
        id            INTEGER PRIMARY KEY,
        position      INTEGER NOT NULL,
        name          TEXT NOT NULL,
        worker_id     INTEGER NOT NULL,
        FOREIGN KEY (worker_id)
          REFERENCES worker (id)
      )
      ''');

    await db.execute('''
      CREATE TABLE worker (
        id          INTEGER PRIMARY KEY,
        level       INTEGER NOT NULL,
        experience  REAL NOT NULL,
        health      REAL NOT NULL,
        stamina     REAL NOT NULL,
        creature_id INTEGER NOT NULL,
        FOREIGN KEY (creature_id)
          REFERENCES creature_referential (id)
      )
      ''');

    await db.execute('''
      CREATE TABLE playground_adventure (
        id                  INTEGER PRIMARY KEY,
        playground_id       INTEGER NOT NULL,
        adventure_id        INTEGER NOT NULL,
        active_scene        INTEGER NOT NULL,
        first_scene_level   INTEGER NOT NULL,
        second_scene_level  INTEGER NOT NULL,
        third_scene_level   INTEGER NOT NULL,
        FOREIGN KEY (playground_id)
          REFERENCES playground (id),
        FOREIGN KEY (adventure_id)
          REFERENCES adventure_referential (id)
      )
      ''');

    await insertDefaultData(db);
  }
}
