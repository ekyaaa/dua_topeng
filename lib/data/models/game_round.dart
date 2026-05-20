import 'enums.dart';
import 'game_player.dart';

/// Model ronde game Undercover (in-memory).
class GameRound {
  final String id;
  final List<GamePlayer> players;
  final String citizenWord;
  final String undercoverWord;
  final int totalUndercover;
  final int? durationSeconds; // null = unlimited
  final int? wordPairId;
  GameStatus status;

  GameRound({
    required this.id,
    required this.players,
    required this.citizenWord,
    required this.undercoverWord,
    required this.totalUndercover,
    this.durationSeconds,
    this.wordPairId,
    this.status = GameStatus.setup,
  });

  /// Semua pemain yang masih aktif (belum dieliminasi).
  List<GamePlayer> get activePlayers =>
      players.where((p) => p.isActive).toList();

  /// Jumlah undercover aktif.
  int get activeUndercoverCount =>
      activePlayers.where((p) => p.role == GameRole.undercover).length;

  /// Jumlah warga aktif.
  int get activeCitizenCount =>
      activePlayers.where((p) => p.role == GameRole.citizen).length;

  /// Cek apakah game sudah selesai.
  GameResult? checkWinCondition() {
    // Semua undercover tereliminasi → warga menang
    if (activeUndercoverCount == 0) {
      return GameResult.citizenWin;
    }
    // Undercover >= warga → undercover menang
    if (activeUndercoverCount >= activeCitizenCount) {
      return GameResult.undercoverWin;
    }
    return null; // Game berlanjut
  }

  @override
  String toString() =>
      'GameRound(id: $id, status: ${status.name}, '
      'citizens: $activeCitizenCount, undercovers: $activeUndercoverCount)';
}
