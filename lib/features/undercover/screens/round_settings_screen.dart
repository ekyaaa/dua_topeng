import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../providers/game_session_provider.dart';
import '../providers/player_setup_provider.dart';
import '../providers/round_settings_provider.dart';

/// Halaman setting ronde: jumlah undercover & durasi.
class RoundSettingsScreen extends ConsumerWidget {
  const RoundSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(roundSettingsProvider);
    final players = ref.watch(playerSetupProvider).selectedPlayers;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // ── App Bar ──
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.go('/undercover/setup'),
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: AppColors.textPrimary),
                    ),
                    const SizedBox(width: 8),
                    Text('Setting Ronde',
                        style: AppTextStyles.headlineSmall),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Player Info ──
                      GlassCard(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.accentViolet
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.group_rounded,
                                  color: AppColors.accentViolet),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${players.length} Pemain',
                                    style: AppTextStyles.titleLarge),
                                Text('siap bermain',
                                    style: AppTextStyles.bodySmall),
                              ],
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 100.ms, duration: 300.ms),

                      const SizedBox(height: 24),

                      // ── Undercover Count ──
                      Text('Jumlah Undercover',
                          style: AppTextStyles.titleMedium)
                          .animate()
                          .fadeIn(delay: 200.ms, duration: 300.ms),
                      const SizedBox(height: 12),

                      GlassCard(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${settings.totalUndercover}',
                                  style: AppTextStyles.displayMedium.copyWith(
                                    color: AppColors.accentPink,
                                  ),
                                ),
                                Text(
                                  'dari max ${settings.maxUndercover}',
                                  style: AppTextStyles.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SliderTheme(
                              data: SliderThemeData(
                                activeTrackColor: AppColors.accentPink,
                                inactiveTrackColor:
                                    AppColors.primaryLight,
                                thumbColor: AppColors.accentPink,
                                overlayColor: AppColors.accentPink
                                    .withValues(alpha: 0.2),
                              ),
                              child: Slider(
                                value:
                                    settings.totalUndercover.toDouble(),
                                min: 1,
                                max: settings.maxUndercover.toDouble(),
                                divisions: settings.maxUndercover > 1
                                    ? settings.maxUndercover - 1
                                    : 1,
                                onChanged: (v) => ref
                                    .read(roundSettingsProvider.notifier)
                                    .setTotalUndercover(v.round()),
                              ),
                            ),
                            Text(
                              '${players.length - settings.totalUndercover} Warga vs ${settings.totalUndercover} Undercover',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.accentViolet,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 300.ms, duration: 300.ms),

                      const SizedBox(height: 24),

                      // ── Duration ──
                      Text('Durasi Diskusi', style: AppTextStyles.titleMedium)
                          .animate()
                          .fadeIn(delay: 400.ms, duration: 300.ms),
                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ...AppConstants.durationPresets.map(
                            (seconds) => _DurationChip(
                              label: _formatDuration(seconds),
                              isSelected:
                                  settings.durationSeconds == seconds,
                              onTap: () => ref
                                  .read(roundSettingsProvider.notifier)
                                  .setDuration(seconds),
                            ),
                          ),
                          _DurationChip(
                            label: '∞ Unlimited',
                            isSelected: settings.isUnlimited,
                            onTap: () => ref
                                .read(roundSettingsProvider.notifier)
                                .setUnlimited(),
                            isSpecial: true,
                          ),
                        ],
                      ).animate().fadeIn(delay: 500.ms, duration: 300.ms),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),

              // ── Start Button ──
              Container(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => _startRound(context, ref),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Mulai Ronde!'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentPink,
                    ),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: 600.ms, duration: 300.ms),
            ],
          ),
        ),
      ),
    );
  }

  void _startRound(BuildContext context, WidgetRef ref) async {
    final players = ref.read(playerSetupProvider).selectedPlayers;
    final settings = ref.read(roundSettingsProvider);

    await ref.read(gameSessionProvider.notifier).generateRound(
          players: players,
          totalUndercover: settings.totalUndercover,
          durationSeconds: settings.durationSeconds,
        );

    if (context.mounted) {
      context.go('/undercover/cards');
    }
  }

  String _formatDuration(int seconds) {
    if (seconds >= 60) {
      final mins = seconds ~/ 60;
      final secs = seconds % 60;
      return secs > 0 ? '${mins}m ${secs}s' : '${mins} menit';
    }
    return '${seconds}s';
  }
}

class _DurationChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isSpecial;

  const _DurationChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isSpecial = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? (isSpecial
                  ? AppColors.accentCyan.withValues(alpha: 0.2)
                  : AppColors.accentViolet.withValues(alpha: 0.2))
              : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? (isSpecial ? AppColors.accentCyan : AppColors.accentViolet)
                : AppColors.primaryLight,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            color: isSelected
                ? (isSpecial ? AppColors.accentCyan : AppColors.accentViolet)
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
