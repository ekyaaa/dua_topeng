import '../database/app_database.dart';
import '../models/word_pair.dart' as model;

/// Repository untuk operasi pasangan kata.
class WordPairRepository {
  final AppDatabase _db;

  WordPairRepository(this._db);

  /// Ambil semua pasangan kata.
  Future<List<model.WordPair>> getAllWordPairs() async {
    final rows = await _db.getAllWordPairs();
    return rows.map(_toModel).toList();
  }

  /// Ambil 1 pasangan kata secara acak dengan 'berapa kali disebutkan' terendah.
  Future<model.WordPair> getRandomWordPair() async {
    final row = await _db.getRandomWordPairWithMinMentioned();
    return _toModel(row);
  }

  /// Increment jumlah disebutkan untuk pasangan kata tertentu.
  Future<void> incrementMentionedCount(int id) async {
    await _db.incrementMentionedCount(id);
  }

  /// Jumlah pasangan kata di database.
  Future<int> getCount() => _db.getWordPairCount();

  model.WordPair _toModel(WordPairEntry row) {
    return model.WordPair(
      id: row.id,
      wordA: row.wordA,
      wordB: row.wordB,
      mentionedCount: row.mentionedCount,
    );
  }
}
