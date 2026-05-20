import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../widgets/game_card.dart';

/// Halaman utama: pilihan game Undercover & Werewolf.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 40),

                // ── Logo & Title ──
                _buildHeader(),

                const SizedBox(height: 48),

                // ── Game Cards ──
                Expanded(
                  child: Column(
                    children: [
                      GameCard(
                        title: 'Undercover',
                        subtitle:
                            'Temukan penyusup di antara kalian! 🕵️',
                        icon: Icons.person_search_rounded,
                        gradientColors: AppColors.undercoverGradient,
                        onTap: () => context.go('/undercover/setup'),
                      ),
                      const SizedBox(height: 20),
                      GameCard(
                        title: 'Werewolf',
                        subtitle:
                            'Lindungi desa dari para serigala! 🐺',
                        icon: Icons.nights_stay_rounded,
                        gradientColors: AppColors.werewolfGradient,
                        isComingSoon: true,
                        onTap: () => context.go('/werewolf'),
                      ),
                    ],
                  ),
                ),

                // ── Footer ──
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Text(
                    'v1.0.0 • Made with ❤️',
                    style: AppTextStyles.bodySmall,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 800.ms, duration: 500.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Mask icon
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [AppColors.accentViolet, AppColors.accentPink],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentViolet.withValues(alpha: 0.4),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(
            Icons.theater_comedy_rounded,
            color: Colors.white,
            size: 48,
          ),
        )
            .animate()
            .fadeIn(duration: 600.ms)
            .scale(begin: const Offset(0.5, 0.5), duration: 600.ms),

        const SizedBox(height: 16),

        Text(
          'Dua Topeng',
          style: AppTextStyles.displayMedium.copyWith(
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [AppColors.accentViolet, AppColors.accentPink],
              ).createShader(const Rect.fromLTWH(0, 0, 250, 50)),
          ),
        )
            .animate()
            .fadeIn(delay: 200.ms, duration: 500.ms),

        const SizedBox(height: 4),

        Text(
          'Party Game Collection',
          style: AppTextStyles.bodyMedium,
        )
            .animate()
            .fadeIn(delay: 400.ms, duration: 500.ms),
      ],
    );
  }
}
