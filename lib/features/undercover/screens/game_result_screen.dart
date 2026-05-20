import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/providers/core_providers.dart';
import '../../../data/models/enums.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../providers/game_session_provider.dart';
import '../providers/player_setup_provider.dart';

class GameResultScreen extends ConsumerWidget {
  const GameResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameSessionProvider);
    final round = gameState.currentRound;
    final result = gameState.gameResult;

    if (round == null || result == null) {
      return const Scaffold(body: Center(child: Text('Error')));
    }

    final isCitizenWin = result == GameResult.citizenWin;
    final winnerLabel = isCitizenWin ? '👥 Warga Menang!' : '🕵️ Undercover Menang!';
    final winColor = isCitizenWin ? AppColors.accentCyan : AppColors.accentPink;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const SizedBox(height: 20),
              // Trophy
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(shape: BoxShape.circle,
                  color: winColor.withValues(alpha: 0.15),
                  boxShadow: [BoxShadow(color: winColor.withValues(alpha: 0.3), blurRadius: 30)]),
                child: Icon(Icons.emoji_events_rounded, color: winColor, size: 64),
              ).animate().fadeIn(duration: 500.ms)
                  .scale(begin: const Offset(0.5, 0.5), duration: 500.ms, curve: Curves.easeOutBack),

              const SizedBox(height: 24),

              Text(winnerLabel, style: AppTextStyles.headlineLarge.copyWith(color: winColor))
                  .animate().fadeIn(delay: 300.ms, duration: 400.ms),

              const SizedBox(height: 8),

              Text('Kata Warga: ${round.citizenWord}  •  Kata Undercover: ${round.undercoverWord}',
                style: AppTextStyles.bodyMedium, textAlign: TextAlign.center)
                  .animate().fadeIn(delay: 400.ms, duration: 300.ms),

              const SizedBox(height: 32),

              // Player results table
              Text('Daftar Pemain', style: AppTextStyles.titleMedium)
                  .animate().fadeIn(delay: 500.ms, duration: 300.ms),
              const SizedBox(height: 12),

              ...round.players.asMap().entries.map((entry) {
                final idx = entry.key;
                final player = entry.value;
                final isUC = player.role == GameRole.undercover;
                final isWinner = (isCitizenWin && !isUC) || (!isCitizenWin && isUC);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isWinner
                        ? winColor.withValues(alpha: 0.1)
                        : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isWinner ? winColor.withValues(alpha: 0.4) : Colors.transparent, width: 1.5)),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: isUC
                          ? AppColors.accentPink.withValues(alpha: 0.2)
                          : AppColors.accentCyan.withValues(alpha: 0.2),
                      child: Text(player.name[0].toUpperCase(),
                        style: AppTextStyles.labelLarge.copyWith(
                          color: isUC ? AppColors.accentPink : AppColors.accentCyan))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(player.name, style: AppTextStyles.titleMedium.copyWith(
                        decoration: player.isEliminated ? TextDecoration.lineThrough : null)),
                      Text('${isUC ? "Undercover" : "Warga"} • "${player.word}"',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: isUC ? AppColors.accentPink : AppColors.accentCyan)),
                    ])),
                    if (isWinner)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accentGold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12)),
                        child: Text('+10', style: AppTextStyles.labelLarge.copyWith(color: AppColors.accentGold))),
                    if (player.isEliminated)
                      const Icon(Icons.close_rounded, color: AppColors.accentRed, size: 20),
                  ]),
                ).animate().fadeIn(delay: (600 + 80 * idx).ms, duration: 300.ms)
                    .slideX(begin: 0.05, end: 0, duration: 300.ms);
              }),

              const SizedBox(height: 32),

              // Play Again
              Text('Main lagi?', style: AppTextStyles.headlineSmall)
                  .animate().fadeIn(delay: 1000.ms, duration: 300.ms),
              const SizedBox(height: 16),

              Row(children: [
                Expanded(
                  child: SizedBox(height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ref.read(gameSessionProvider.notifier).resetGame();
                        context.go('/undercover/settings');
                      },
                      icon: const Icon(Icons.replay_rounded, size: 20),
                      label: const Text('Main Lagi'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentViolet)))),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ref.read(gameSessionProvider.notifier).resetGame();
                        context.go('/');
                      },
                      icon: const Icon(Icons.home_rounded, size: 20),
                      label: const Text('Menu')))),
              ]).animate().fadeIn(delay: 1100.ms, duration: 300.ms),

              const SizedBox(height: 24),
            ]),
          ),
        ),
      ),
    );
  }
}
