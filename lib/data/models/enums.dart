/// Role pemain dalam game Undercover.
enum GameRole {
  citizen,
  undercover,
}

/// Status game round.
enum GameStatus {
  setup,
  cardDistribution,
  discussion,
  voting,
  tieBreaker,
  finished,
}

/// Hasil akhir game.
enum GameResult {
  citizenWin,
  undercoverWin,
}
