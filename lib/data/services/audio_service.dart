import 'package:audioplayers/audioplayers.dart';

/// Service untuk memutar efek suara.
class AudioService {
  AudioPlayer? _player;

  /// Play sound ketika ronde diskusi selesai.
  Future<void> playRoundEnd() async {
    try {
      _player?.dispose();
      _player = AudioPlayer();
      await _player!.play(AssetSource('sounds/round_end.mp3'));
    } catch (_) {
      // Jika file tidak ada atau error, abaikan saja
    }
  }

  /// Play sound untuk notifikasi umum.
  Future<void> playNotification() async {
    try {
      _player?.dispose();
      _player = AudioPlayer();
      // Fallback: gunakan system sound jika asset tidak ada
      await _player!.play(AssetSource('sounds/round_end.mp3'));
    } catch (_) {
      // Abaikan error
    }
  }

  /// Bersihkan resources.
  void dispose() {
    _player?.dispose();
    _player = null;
  }
}
