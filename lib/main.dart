import 'package:flame/flame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:idle_game/core/audio/soloud_audio_player.dart';
import 'package:idle_game/core/styles/app_theme.dart';
import 'package:idle_game/presentation/home/home_screen.dart';
import 'package:idle_game/utils/build_context_helper.dart';
import 'package:idle_game/utils/logger_helper.dart';
import 'package:idle_game/data/datasource/local/app_datatabase.dart';
import 'package:idle_game/data/repositories/playground_repository.dart';
import 'package:idle_game/presentation/core/game_provider.dart';

import 'generated/intl/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Flame.device.setPortrait();
  await Future.wait([SoLoudAudioPlayer.initialize(), AppDatabase.init()]);
  final playgrounds = await PlaygroundRepository(AppDatabase.instance)
      .getPlaygrounds();
  runApp(
    ProviderScope(
      overrides: [initialPlaygroundsProvider.overrideWithValue(playgrounds)],
      child: const IdleApp(),
    ),
  );
}

class IdleApp extends StatelessWidget {
  const IdleApp({super.key});

  @override
  Widget build(BuildContext context) {
    appLogger.d("IdleApp.build()");
    return MaterialApp(
      title: context.text.app_name,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.theme,
      home: SafeArea(top: false, child: const HomeScreen()),
    );
  }
}
