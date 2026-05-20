import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../data/models/player.dart';

/// State untuk halaman setup pemain.
class PlayerSetupState {
  final List<Player> allPlayers; // Semua pemain tersimpan di DB
  final List<Player> selectedPlayers; // Pemain terpilih untuk game ini
  final bool isLoading;

  const PlayerSetupState({
    this.allPlayers = const [],
    this.selectedPlayers = const [],
    this.isLoading = false,
  });

  PlayerSetupState copyWith({
    List<Player>? allPlayers,
    List<Player>? selectedPlayers,
    bool? isLoading,
  }) {
    return PlayerSetupState(
      allPlayers: allPlayers ?? this.allPlayers,
      selectedPlayers: selectedPlayers ?? this.selectedPlayers,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class PlayerSetupNotifier extends StateNotifier<PlayerSetupState> {
  final Ref ref;

  PlayerSetupNotifier(this.ref) : super(const PlayerSetupState()) {
    loadPlayers();
  }

  /// Load semua pemain dari database.
  Future<void> loadPlayers() async {
    state = state.copyWith(isLoading: true);
    final players = await ref.read(playerRepositoryProvider).getAllPlayers();
    state = state.copyWith(
      allPlayers: players,
      isLoading: false,
    );
  }

  /// Tambah pemain baru ke database.
  Future<void> addPlayer(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    // Cek duplikat
    if (state.allPlayers.any(
        (p) => p.name.toLowerCase() == trimmed.toLowerCase())) {
      return;
    }

    final id = await ref.read(playerRepositoryProvider).addPlayer(trimmed);
    final newPlayer = Player(id: id, name: trimmed, createdAt: DateTime.now());

    state = state.copyWith(
      allPlayers: [...state.allPlayers, newPlayer],
      selectedPlayers: [...state.selectedPlayers, newPlayer],
    );
  }

  /// Toggle seleksi pemain.
  void togglePlayer(Player player) {
    final selected = List<Player>.from(state.selectedPlayers);
    if (selected.any((p) => p.id == player.id)) {
      selected.removeWhere((p) => p.id == player.id);
    } else {
      selected.add(player);
    }
    state = state.copyWith(selectedPlayers: selected);
  }

  /// Pilih semua pemain.
  void selectAll() {
    state = state.copyWith(selectedPlayers: List.from(state.allPlayers));
  }

  /// Deselect semua.
  void deselectAll() {
    state = state.copyWith(selectedPlayers: []);
  }

  /// Hapus pemain dari database.
  Future<void> deletePlayer(Player player) async {
    await ref.read(playerRepositoryProvider).deletePlayer(player.id!);
    state = state.copyWith(
      allPlayers: state.allPlayers.where((p) => p.id != player.id).toList(),
      selectedPlayers:
          state.selectedPlayers.where((p) => p.id != player.id).toList(),
    );
  }

  /// Cek apakah pemain sudah cukup.
  bool get hasEnoughPlayers => state.selectedPlayers.length >= 4;
}

final playerSetupProvider =
    StateNotifierProvider<PlayerSetupNotifier, PlayerSetupState>(
  (ref) => PlayerSetupNotifier(ref),
);
