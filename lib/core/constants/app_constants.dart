/// Konstanta aplikasi.
class AppConstants {
  AppConstants._();

  /// Minimum pemain untuk memulai game Undercover.
  static const int minPlayers = 4;

  /// Minimum undercover.
  static const int minUndercover = 1;

  /// Preset durasi ronde (dalam detik).
  static const List<int> durationPresets = [60, 90, 120, 180, 300];

  /// Poin untuk tim pemenang.
  static const int winPoints = 10;

  /// Wikipedia API base URLs.
  static const String wikiIdBaseUrl =
      'https://id.wikipedia.org/api/rest_v1/page/summary';
  static const String wikiEnBaseUrl =
      'https://en.wikipedia.org/api/rest_v1/page/summary';

  /// Timeout untuk HTTP requests.
  static const Duration httpTimeout = Duration(seconds: 5);

  /// Database name.
  static const String databaseName = 'dua_topeng.db';

  /// SharedPreferences key untuk cek seeding.
  static const String seedingDoneKey = 'db_seeding_done';
}
