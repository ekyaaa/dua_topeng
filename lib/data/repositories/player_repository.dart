import 'package:drift/drift.dart';

import '../database/app_database.dart' as db;
import '../database/app_database.dart';
import '../models/player.dart' as model;

/// Repository untuk operasi CRUD pemain.
class PlayerRepository {
  final AppDatabase _db;

  PlayerRepository(this._db);

  /// Ambil semua pemain.
  Future<List<model.Player>> getAllPlayers() async {
    final rows = await _db.getAllPlayers();
    return rows.map(_toModel).toList();
  }

  /// Stream semua pemain (reactive).
  Stream<List<model.Player>> watchAllPlayers() {
    return _db.watchAllPlayers().map(
          (rows) => rows.map(_toModel).toList(),
        );
  }

  /// Tambah pemain baru, return ID.
  Future<int> addPlayer(String name) async {
    return _db.insertPlayer(
      PlayersCompanion(name: Value(name)),
    );
  }

  /// Update skor pemain (tambah poin).
  Future<void> addScore(int playerId, int points) async {
    await _db.addScore(playerId, points);
  }

  /// Hapus pemain.
  Future<void> deletePlayer(int id) async {
    await _db.deletePlayer(id);
  }

  /// Ambil pemain by ID.
  Future<model.Player> getPlayerById(int id) async {
    final row = await _db.getPlayerById(id);
    return _toModel(row);
  }

  /// Convert Drift-generated Player row ke domain model.
  model.Player _toModel(db.Player row) {
    return model.Player(
      id: row.id,
      name: row.name,
      score: row.score,
      createdAt: row.createdAt,
    );
  }
}
