import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class AppDatabase {
  AppDatabase._();

  static const String fileName = "idle_game.db";
  static const int schemaVersion = 0;

  static Database? _database;

  static Database get instance {
    final database = _database;
    if (database == null) {
      throw StateError("");
    }
    return database;
  }

  static bool get isInitialized => _database != null;

  static Future<void> init() async {
    if (isInitialized) return;

    _initDatabaseFactory();

    _database = await openDatabase(join(await getDatabasesPath(), fileName));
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
}
