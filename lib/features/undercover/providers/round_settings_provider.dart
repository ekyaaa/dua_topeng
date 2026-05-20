import 'package:flutter_riverpod/flutter_riverpod.dart';

/// State untuk setting ronde.
class RoundSettingsState {
  final int totalUndercover;
  final int? durationSeconds; // null = unlimited
  final int totalPlayers;

  const RoundSettingsState({
    this.totalUndercover = 1,
    this.durationSeconds = 120,
    this.totalPlayers = 4,
  });

  RoundSettingsState copyWith({
    int? totalUndercover,
    int? Function()? durationSeconds,
    int? totalPlayers,
  }) {
    return RoundSettingsState(
      totalUndercover: totalUndercover ?? this.totalUndercover,
      durationSeconds: durationSeconds != null
          ? durationSeconds()
          : this.durationSeconds,
      totalPlayers: totalPlayers ?? this.totalPlayers,
    );
  }

  /// Maksimal undercover: total pemain - 2 (minimal 2 warga).
  int get maxUndercover => (totalPlayers - 2).clamp(1, totalPlayers);

  /// Apakah setting valid.
  bool get isValid =>
      totalUndercover >= 1 && totalUndercover <= maxUndercover;

  /// Apakah unlimited.
  bool get isUnlimited => durationSeconds == null;
}

class RoundSettingsNotifier extends StateNotifier<RoundSettingsState> {
  RoundSettingsNotifier() : super(const RoundSettingsState());

  void setTotalPlayers(int total) {
    state = state.copyWith(totalPlayers: total);
    // Auto-adjust undercover jika melebihi max
    if (state.totalUndercover > state.maxUndercover) {
      state = state.copyWith(totalUndercover: state.maxUndercover);
    }
  }

  void setTotalUndercover(int count) {
    if (count >= 1 && count <= state.maxUndercover) {
      state = state.copyWith(totalUndercover: count);
    }
  }

  void setDuration(int? seconds) {
    state = state.copyWith(durationSeconds: () => seconds);
  }

  void setUnlimited() {
    state = state.copyWith(durationSeconds: () => null);
  }
}

final roundSettingsProvider =
    StateNotifierProvider<RoundSettingsNotifier, RoundSettingsState>(
  (ref) => RoundSettingsNotifier(),
);
