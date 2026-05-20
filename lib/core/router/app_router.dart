import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/screens/home_screen.dart';
import '../../features/undercover/screens/active_round_screen.dart';
import '../../features/undercover/screens/card_distribution_screen.dart';
import '../../features/undercover/screens/game_result_screen.dart';
import '../../features/undercover/screens/player_setup_screen.dart';
import '../../features/undercover/screens/round_settings_screen.dart';
import '../../features/undercover/screens/voting_screen.dart';
import '../../features/werewolf/screens/werewolf_placeholder_screen.dart';

/// Router utama aplikasi Dua Topeng.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // ── Home ──
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ),

    // ── Werewolf Placeholder ──
    GoRoute(
      path: '/werewolf',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const WerewolfPlaceholderScreen(),
        transitionsBuilder: _slideTransition,
      ),
    ),

    // ── Undercover Flow ──
    GoRoute(
      path: '/undercover/setup',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const PlayerSetupScreen(),
        transitionsBuilder: _slideTransition,
      ),
    ),
    GoRoute(
      path: '/undercover/settings',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const RoundSettingsScreen(),
        transitionsBuilder: _slideTransition,
      ),
    ),
    GoRoute(
      path: '/undercover/cards',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const CardDistributionScreen(),
        transitionsBuilder: _slideTransition,
      ),
    ),
    GoRoute(
      path: '/undercover/round',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const ActiveRoundScreen(),
        transitionsBuilder: _slideTransition,
      ),
    ),
    GoRoute(
      path: '/undercover/voting',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const VotingScreen(),
        transitionsBuilder: _slideTransition,
      ),
    ),
    GoRoute(
      path: '/undercover/result',
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const GameResultScreen(),
        transitionsBuilder: _slideTransition,
      ),
    ),
  ],
);

/// Slide transition dari kanan.
Widget _slideTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final tween = Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
      .chain(CurveTween(curve: Curves.easeInOutCubic));
  return SlideTransition(
    position: animation.drive(tween),
    child: child,
  );
}
