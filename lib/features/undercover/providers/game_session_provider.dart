import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/game_player.dart';
import '../../../data/models/game_round.dart';
import '../../../data/models/player.dart';
import '../../../data/models/vote.dart';
import '../../../data/services/game_session_service.dart';

/// State utama sesi game Undercover.
class GameSessionState {
  final GameRound? currentRound;
  final int currentCardIndex; // Index pemain saat card distribution
  final bool isCardRevealed;
  final List<Vote> currentVotes;
  final VotingResult? lastVotingResult;
  final GameResult? gameResult;
  final int currentVoterIndex;
  final bool isLoading;
  final List<int>? tieBreakCandidates; // null jika tidak ada tie

  const GameSessionState({
    this.currentRound,
    this.currentCardIndex = 0,
    this.isCardRevealed = false,
    this.currentVotes = const [],
    this.lastVotingResult,
    this.gameResult,
    this.currentVoterIndex = 0,
    this.isLoading = false,
    this.tieBreakCandidates,
  });

  GameSessionState copyWith({
    GameRound? currentRound,
    int? currentCardIndex,
    bool? isCardRevealed,
    List<Vote>? currentVotes,
    VotingResult? Function()? lastVotingResult,
    GameResult? Function()? gameResult,
    int? currentVoterIndex,
    bool? isLoading,
    List<int>? Function()? tieBreakCandidates,
  }) {
    return GameSessionState(
      currentRound: currentRound ?? this.currentRound,
      currentCardIndex: currentCardIndex ?? this.currentCardIndex,
      isCardRevealed: isCardRevealed ?? this.isCardRevealed,
      currentVotes: currentVotes ?? this.currentVotes,
      lastVotingResult: lastVotingResult != null
          ? lastVotingResult()
          : this.lastVotingResult,
      gameResult: gameResult != null ? gameResult() : this.gameResult,
      currentVoterIndex: currentVoterIndex ?? this.currentVoterIndex,
      isLoading: isLoading ?? this.isLoading,
      tieBreakCandidates: tieBreakCandidates != null
          ? tieBreakCandidates()
          : this.tieBreakCandidates,
    );
  }

  /// Pemain yang sedang melihat kartu.
  GamePlayer? get currentPlayer {
    if (currentRound == null) return null;
    if (currentCardIndex >= currentRound!.players.length) return null;
    return currentRound!.players[currentCardIndex];
  }

  /// Pemain aktif untuk voting.
  List<GamePlayer> get activePlayersForVoting {
    if (currentRound == null) return [];
    return currentRound!.activePlayers;
  }

  /// Voter saat ini.
  GamePlayer? get currentVoter {
    final active = activePlayersForVoting;
    if (currentVoterIndex >= active.length) return null;
    return active[currentVoterIndex];
  }

  /// Sudah semua pemain lihat kartu?
  bool get allCardsDistributed {
    if (currentRound == null) return false;
    return currentCardIndex >= currentRound!.players.length;
  }

  /// Sudah semua vote masuk?
  bool get allVotesIn {
    final active = activePlayersForVoting;
    return currentVotes.length >= active.length;
  }
}

class GameSessionNotifier extends StateNotifier<GameSessionState> {
  final Ref ref;

  GameSessionNotifier(this.ref) : super(const GameSessionState());

  /// Generate ronde baru.
  Future<void> generateRound({
    required List<Player> players,
    required int totalUndercover,
    int? durationSeconds,
  }) async {
    state = state.copyWith(isLoading: true);

    final service = ref.read(gameSessionServiceProvider);
    final round = await service.generateRound(
      selectedPlayers: players,
      totalUndercover: totalUndercover,
      durationSeconds: durationSeconds,
    );

    state = GameSessionState(
      currentRound: round,
      isLoading: false,
    );
  }

  // ─── Card Distribution ───

  /// Reveal kartu pemain saat ini.
  void revealCard() {
    state = state.copyWith(isCardRevealed: true);
  }

  /// Sembunyikan kartu dan lanjut ke pemain berikutnya.
  void hideCardAndNext() {
    state = state.copyWith(
      isCardRevealed: false,
      currentCardIndex: state.currentCardIndex + 1,
    );
  }

  /// Tandai card distribution selesai.
  void finishCardDistribution() {
    final round = state.currentRound;
    if (round != null) {
      round.status = GameStatus.discussion;
      state = state.copyWith(currentRound: round);
    }
  }

  // ─── Discussion / Timer ───

  /// Akhiri diskusi (manual / timer habis).
  void endDiscussion() {
    final round = state.currentRound;
    if (round != null) {
      round.status = GameStatus.voting;
      state = state.copyWith(
        currentRound: round,
        currentVotes: [],
        currentVoterIndex: 0,
        tieBreakCandidates: () => null,
      );
    }
  }

  // ─── Voting ───

  /// Submit vote dari pemain saat ini.
  void submitVote(int targetPlayerId) {
    final voter = state.currentVoter;
    if (voter == null) return;

    final vote = Vote(
      voterPlayerId: voter.playerId,
      targetPlayerId: targetPlayerId,
    );

    state = state.copyWith(
      currentVotes: [...state.currentVotes, vote],
      currentVoterIndex: state.currentVoterIndex + 1,
    );
  }

  /// Proses semua vote dan tentukan eliminasi.
  Future<void> processVotes() async {
    final round = state.currentRound;
    if (round == null) return;

    final service = ref.read(gameSessionServiceProvider);
    final votesToProcess = state.tieBreakCandidates != null
        ? state.currentVotes
        : state.currentVotes;

    final result = service.processVotes(votesToProcess, round);

    if (result.isTie) {
      // Seri → perlu vote ulang untuk kandidat
      state = state.copyWith(
        lastVotingResult: () => result,
        tieBreakCandidates: () => result.tieCandidates,
        currentVotes: [],
        currentVoterIndex: 0,
      );
      return;
    }

    // Cek win condition
    final winResult = round.checkWinCondition();

    if (winResult != null) {
      // Game selesai
      round.status = GameStatus.finished;
      await service.updateScores(round, winResult);

      state = state.copyWith(
        currentRound: round,
        lastVotingResult: () => result,
        gameResult: () => winResult,
        tieBreakCandidates: () => null,
      );
    } else {
      // Game berlanjut → kembali ke diskusi
      state = state.copyWith(
        lastVotingResult: () => result,
        tieBreakCandidates: () => null,
      );
    }
  }

  /// Kembali ke ronde diskusi setelah eliminasi.
  void continueToNextRound() {
    final round = state.currentRound;
    if (round == null) return;

    round.status = GameStatus.discussion;
    state = state.copyWith(
      currentRound: round,
      currentVotes: [],
      currentVoterIndex: 0,
      lastVotingResult: () => null,
      tieBreakCandidates: () => null,
    );
  }

  /// Start voting ulang untuk tie-break.
  void startTieBreakVoting() {
    state = state.copyWith(
      currentVotes: [],
      currentVoterIndex: 0,
    );
  }

  /// Reset untuk game baru.
  void resetGame() {
    state = const GameSessionState();
  }
}

final gameSessionProvider =
    StateNotifierProvider<GameSessionNotifier, GameSessionState>(
  (ref) => GameSessionNotifier(ref),
);
