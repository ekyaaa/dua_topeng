import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/repositories/player_repository.dart';
import '../../data/repositories/word_pair_repository.dart';
import '../../data/services/audio_service.dart';
import '../../data/services/game_session_service.dart';
import '../../data/services/wikipedia_service.dart';

/// ─── Database Provider ───
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// ─── Repository Providers ───
final playerRepositoryProvider = Provider<PlayerRepository>((ref) {
  return PlayerRepository(ref.watch(databaseProvider));
});

final wordPairRepositoryProvider = Provider<WordPairRepository>((ref) {
  return WordPairRepository(ref.watch(databaseProvider));
});

/// ─── Service Providers ───
final gameSessionServiceProvider = Provider<GameSessionService>((ref) {
  return GameSessionService(
    playerRepo: ref.watch(playerRepositoryProvider),
    wordPairRepo: ref.watch(wordPairRepositoryProvider),
  );
});

final wikipediaServiceProvider = Provider<WikipediaService>((ref) {
  return WikipediaService();
});

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  ref.onDispose(() => service.dispose());
  return service;
});
