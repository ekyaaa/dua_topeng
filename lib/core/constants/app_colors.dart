import 'dart:ui';

/// Palet warna utama aplikasi Dua Topeng.
/// Menggunakan tema gelap dengan aksen neon untuk feel party game.
class AppColors {
  AppColors._();

  // ── Primary Palette ──
  static const Color primaryDark = Color(0xFF0D0B1A);
  static const Color primaryDeep = Color(0xFF1A1533);
  static const Color primaryMid = Color(0xFF2D2650);
  static const Color primaryLight = Color(0xFF3E366D);

  // ── Accent Colors ──
  static const Color accentPurple = Color(0xFF7B5EA7);
  static const Color accentViolet = Color(0xFF9B6DFF);
  static const Color accentPink = Color(0xFFFF6B9D);
  static const Color accentCyan = Color(0xFF00E5FF);
  static const Color accentGold = Color(0xFFFFD700);
  static const Color accentGreen = Color(0xFF4ADE80);
  static const Color accentOrange = Color(0xFFFF8A50);
  static const Color accentRed = Color(0xFFFF4757);

  // ── Surface Colors ──
  static const Color surface = Color(0xFF1E1A2E);
  static const Color surfaceLight = Color(0xFF2A2540);
  static const Color surfaceCard = Color(0xFF252040);
  static const Color surfaceOverlay = Color(0x80000000);

  // ── Text Colors ──
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFFB0AAC5);
  static const Color textMuted = Color(0xFF6E6888);
  static const Color textOnAccent = Color(0xFFFFFFFF);

  // ── Game Specific ──
  static const Color undercoverCard = Color(0xFF2A1F4E);
  static const Color citizenCard = Color(0xFF1A3350);
  static const Color eliminatedBg = Color(0xFF3D1F1F);
  static const Color voteHighlight = Color(0xFF4A2D7A);

  // ── Gradients ──
  static const List<Color> backgroundGradient = [
    Color(0xFF0D0B1A),
    Color(0xFF1A1040),
    Color(0xFF0D0B1A),
  ];

  static const List<Color> undercoverGradient = [
    Color(0xFFFF6B9D),
    Color(0xFF9B6DFF),
  ];

  static const List<Color> werewolfGradient = [
    Color(0xFF4ADE80),
    Color(0xFF00E5FF),
  ];

  static const List<Color> cardGradient = [
    Color(0xFF2D2650),
    Color(0xFF1A1533),
  ];

  static const List<Color> goldGradient = [
    Color(0xFFFFD700),
    Color(0xFFFF8A50),
  ];

  static const List<Color> dangerGradient = [
    Color(0xFFFF4757),
    Color(0xFFFF6B9D),
  ];
}
