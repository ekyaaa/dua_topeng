import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/app_constants.dart';

part 'app_database.g.dart';

/// ─── Tabel Players ───
class Players extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  IntColumn get score => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// ─── Tabel WordPairs ───
class WordPairEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get wordA => text()();
  TextColumn get wordB => text()();
  IntColumn get mentionedCount => integer().withDefault(const Constant(0))();
}

/// ─── Database utama ───
@DriftDatabase(tables: [Players, WordPairEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor untuk testing.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(wordPairEntries, wordPairEntries.mentionedCount);
          }
        },
      );

  // ─── Player Operations ───

  Future<List<Player>> getAllPlayers() => select(players).get();

  Stream<List<Player>> watchAllPlayers() => select(players).watch();

  Future<Player> getPlayerById(int id) =>
      (select(players)..where((p) => p.id.equals(id))).getSingle();

  Future<int> insertPlayer(PlayersCompanion player) =>
      into(players).insert(player);

  Future<bool> updatePlayer(Player player) => update(players).replace(player);

  Future<int> deletePlayer(int id) =>
      (delete(players)..where((p) => p.id.equals(id))).go();

  Future<void> addScore(int playerId, int points) async {
    final player = await getPlayerById(playerId);
    await (update(players)..where((p) => p.id.equals(playerId))).write(
      PlayersCompanion(score: Value(player.score + points)),
    );
  }

  // ─── WordPair Operations ───

  Future<List<WordPairEntry>> getAllWordPairs() =>
      select(wordPairEntries).get();

  Future<int> getWordPairCount() async {
    final count = countAll();
    final query = selectOnly(wordPairEntries)..addColumns([count]);
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }

  Future<WordPairEntry> getRandomWordPair() async {
    final query = select(wordPairEntries)
      ..orderBy([(t) => OrderingTerm.random()])
      ..limit(1);
    return query.getSingle();
  }

  Future<WordPairEntry> getRandomWordPairWithMinMentioned() async {
    final minColumn = wordPairEntries.mentionedCount.min();
    final queryMin = selectOnly(wordPairEntries)..addColumns([minColumn]);
    final resultMin = await queryMin.getSingle();
    final minCount = resultMin.read(minColumn) ?? 0;

    final queryPair = select(wordPairEntries)
      ..where((t) => t.mentionedCount.equals(minCount))
      ..orderBy([(t) => OrderingTerm.random()])
      ..limit(1);
    return queryPair.getSingle();
  }

  Future<void> incrementMentionedCount(int id) async {
    final query = select(wordPairEntries)..where((t) => t.id.equals(id));
    final entry = await query.getSingle();
    await (update(wordPairEntries)..where((t) => t.id.equals(id))).write(
      WordPairEntriesCompanion(mentionedCount: Value(entry.mentionedCount + 1)),
    );
  }

  Future<void> insertWordPairs(List<WordPairEntriesCompanion> pairs) async {
    await batch((batch) {
      batch.insertAll(wordPairEntries, pairs);
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, AppConstants.databaseName));
    return NativeDatabase.createInBackground(file);
  });
}
