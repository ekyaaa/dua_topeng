/// Model pasangan kata Undercover.
class WordPair {
  final int? id;
  final String wordA;
  final String wordB;
  final int mentionedCount;

  const WordPair({
    this.id,
    required this.wordA,
    required this.wordB,
    this.mentionedCount = 0,
  });

  WordPair copyWith({
    int? id,
    String? wordA,
    String? wordB,
    int? mentionedCount,
  }) {
    return WordPair(
      id: id ?? this.id,
      wordA: wordA ?? this.wordA,
      wordB: wordB ?? this.wordB,
      mentionedCount: mentionedCount ?? this.mentionedCount,
    );
  }

  @override
  String toString() => 'WordPair(id: $id, wordA: $wordA, wordB: $wordB, mentionedCount: $mentionedCount)';
}
