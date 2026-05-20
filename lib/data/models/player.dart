/// Model pemain yang tersimpan di database lokal.
class Player {
  final int? id;
  final String name;
  final int score;
  final DateTime createdAt;

  Player({
    this.id,
    required this.name,
    this.score = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Player copyWith({
    int? id,
    String? name,
    int? score,
    DateTime? createdAt,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      score: score ?? this.score,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Player && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Player(id: $id, name: $name, score: $score)';
}
