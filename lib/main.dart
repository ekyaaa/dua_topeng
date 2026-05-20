import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/providers/core_providers.dart';
import 'data/database/app_database.dart';
import 'data/database/database_seeder.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Force portrait mode untuk party game
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0D0B1A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize database & seeding
  final db = AppDatabase();
  final seeder = DatabaseSeeder(db);
  await seeder.seedIfNeeded();

  runApp(
    ProviderScope(
      overrides: [
        // Override database provider dengan instance yang sudah di-seed
        databaseProvider.overrideWithValue(db),
      ],
      child: const DuaTopengApp(),
    ),
  );
}
