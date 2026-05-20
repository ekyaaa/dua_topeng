import 'enums.dart';

/// Model pemain dalam sesi game aktif (in-memory).
class GamePlayer {
  final int playerId;
  final String name;
  final GameRole role;
  final String word;
  bool isEliminated;

  GamePlayer({
    required this.playerId,
    required this.name,
    required this.role,
    required this.word,
    this.isEliminated = false,
  });

  GamePlayer copyWith({
    int? playerId,
    String? name,
    GameRole? role,
    String? word,
    bool? isEliminated,
  }) {
    return GamePlayer(
      playerId: playerId ?? this.playerId,
      name: name ?? this.name,
      role: role ?? this.role,
      word: word ?? this.word,
      isEliminated: isEliminated ?? this.isEliminated,
    );
  }

  bool get isActive => !isEliminated;

  @override
  String toString() =>
      'GamePlayer(name: $name, role: ${role.name}, eliminated: $isEliminated)';
}
