import 'dart:math';

import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../models/enums.dart';
import '../models/game_player.dart';
import '../models/game_round.dart';
import '../models/player.dart';
import '../models/vote.dart';
import '../models/word_pair.dart';
import '../repositories/player_repository.dart';
import '../repositories/word_pair_repository.dart';

/// Service inti untuk mengelola sesi game Undercover.
class GameSessionService {
  final PlayerRepository playerRepo;
  final WordPairRepository wordPairRepo;
  final _random = Random();
  final _uuid = const Uuid();

  GameSessionService({
    required this.playerRepo,
    required this.wordPairRepo,
  });

  /// Generate ronde baru.
  ///
  /// 1. Ambil random word pair dari database.
  /// 2. Random assign: mana kata citizen, mana kata undercover.
  /// 3. Random pilih [totalUndercover] pemain sebagai undercover.
  /// 4. Sisanya jadi citizen.
  Future<GameRound> generateRound({
    required List<Player> selectedPlayers,
    required int totalUndercover,
    int? durationSeconds,
  }) async {
    // Validasi
    if (selectedPlayers.length < AppConstants.minPlayers) {
      throw ArgumentError(
          'Minimal ${AppConstants.minPlayers} pemain untuk bermain.');
    }
    if (totalUndercover < AppConstants.minUndercover) {
      throw ArgumentError('Minimal ${AppConstants.minUndercover} undercover.');
    }
    if (totalUndercover >= selectedPlayers.length - 1) {
      throw ArgumentError(
          'Jumlah undercover terlalu banyak untuk ${selectedPlayers.length} pemain.');
    }

    // Ambil pasangan kata acak dengan frekuensi 'berapa kali disebutkan' terendah
    final wordPair = await wordPairRepo.getRandomWordPair();

    // Logika pembagian kata: wordA digunakan untuk warga saat 'berapa kali disebutkan' habis dibagi 2
    final citizenIsWordA = (wordPair.mentionedCount % 2 == 0);
    final citizenWord = citizenIsWordA ? wordPair.wordA : wordPair.wordB;
    final undercoverWord = citizenIsWordA ? wordPair.wordB : wordPair.wordA;

    // Shuffle pemain dan pilih undercover
    final shuffled = List<Player>.from(selectedPlayers)..shuffle(_random);
    final undercoverIds =
        shuffled.take(totalUndercover).map((p) => p.id!).toSet();

    // Buat GamePlayer list
    final gamePlayers = selectedPlayers.map((p) {
      final isUndercover = undercoverIds.contains(p.id);
      return GamePlayer(
        playerId: p.id!,
        name: p.name,
        role: isUndercover ? GameRole.undercover : GameRole.citizen,
        word: isUndercover ? undercoverWord : citizenWord,
      );
    }).toList();

    // Shuffle urutan pembagian kartu
    gamePlayers.shuffle(_random);

    return GameRound(
      id: _uuid.v4(),
      players: gamePlayers,
      citizenWord: citizenWord,
      undercoverWord: undercoverWord,
      totalUndercover: totalUndercover,
      durationSeconds: durationSeconds,
      status: GameStatus.cardDistribution,
      wordPairId: wordPair.id,
    );
  }

  /// Proses voting: hitung siapa yang dieliminasi.
  /// Return: list pemain yang dieliminasi (biasanya 1, bisa >1 jika diputuskan).
  VotingResult processVotes(List<Vote> votes, GameRound round) {
    // Hitung vote per target
    final voteCount = <int, int>{};
    for (final vote in votes) {
      voteCount[vote.targetPlayerId] =
          (voteCount[vote.targetPlayerId] ?? 0) + 1;
    }

    if (voteCount.isEmpty) {
      return VotingResult(
        eliminatedPlayer: null,
        isTie: false,
        tieCandidates: [],
        voteCount: voteCount,
      );
    }

    // Cari vote terbanyak
    final maxVotes = voteCount.values.reduce(max);
    final topCandidates = voteCount.entries
        .where((e) => e.value == maxVotes)
        .map((e) => e.key)
        .toList();

    // Seri → perlu vote ulang
    if (topCandidates.length > 1) {
      return VotingResult(
        eliminatedPlayer: null,
        isTie: true,
        tieCandidates: topCandidates,
        voteCount: voteCount,
      );
    }

    // Eliminasi pemain dengan vote terbanyak
    final eliminatedId = topCandidates.first;
    final eliminatedPlayer = round.players.firstWhere(
      (p) => p.playerId == eliminatedId,
    );
    eliminatedPlayer.isEliminated = true;

    return VotingResult(
      eliminatedPlayer: eliminatedPlayer,
      isTie: false,
      tieCandidates: [],
      voteCount: voteCount,
    );
  }

  /// Update skor pemain pemenang di database dan tingkatkan mentionedCount kata.
  Future<void> updateScores(GameRound round, GameResult result) async {
    final winners = round.players.where((p) {
      if (result == GameResult.citizenWin) {
        return p.role == GameRole.citizen;
      } else {
        return p.role == GameRole.undercover;
      }
    });

    for (final winner in winners) {
      await playerRepo.addScore(winner.playerId, AppConstants.winPoints);
    }

    if (round.wordPairId != null) {
      await wordPairRepo.incrementMentionedCount(round.wordPairId!);
    }
  }
}

/// Hasil proses voting.
class VotingResult {
  final GamePlayer? eliminatedPlayer;
  final bool isTie;
  final List<int> tieCandidates;
  final Map<int, int> voteCount;

  const VotingResult({
    required this.eliminatedPlayer,
    required this.isTie,
    required this.tieCandidates,
    required this.voteCount,
  });
}
