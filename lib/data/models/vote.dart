/// Model vote dalam sesi voting.
class Vote {
  final int voterPlayerId;
  final int targetPlayerId;

  const Vote({
    required this.voterPlayerId,
    required this.targetPlayerId,
  });

  @override
  String toString() =>
      'Vote(voter: $voterPlayerId, target: $targetPlayerId)';
}
