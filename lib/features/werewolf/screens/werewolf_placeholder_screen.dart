import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/gradient_background.dart';

/// Halaman placeholder Werewolf — masih dalam pengembangan.
class WerewolfPlaceholderScreen extends StatelessWidget {
  const WerewolfPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Back button
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => context.go('/'),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),

                const Spacer(),

                // Content
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surfaceCard,
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.accentCyan.withValues(alpha: 0.2),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.nights_stay_rounded,
                        color: AppColors.accentCyan,
                        size: 64,
                      ),
                    )
                        .animate(
                          onPlay: (c) => c.repeat(reverse: true),
                        )
                        .scale(
                          begin: const Offset(1, 1),
                          end: const Offset(1.05, 1.05),
                          duration: 2.seconds,
                        ),

                    const SizedBox(height: 32),

                    Text(
                      'Werewolf',
                      style: AppTextStyles.headlineLarge.copyWith(
                        foreground: Paint()
                          ..shader = const LinearGradient(
                            colors: AppColors.werewolfGradient,
                          ).createShader(
                              const Rect.fromLTWH(0, 0, 200, 40)),
                      ),
                    ).animate().fadeIn(duration: 500.ms),

                    const SizedBox(height: 16),

                    Text(
                      'Masih dalam tahap pengembangan.',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 200.ms, duration: 500.ms),

                    const SizedBox(height: 8),

                    Text(
                      'Stay tuned! 🐺',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.accentCyan,
                      ),
                    ).animate().fadeIn(delay: 400.ms, duration: 500.ms),
                  ],
                ),

                const Spacer(),

                // Back button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/'),
                    icon: const Icon(Icons.home_rounded),
                    label: const Text('Kembali ke Menu'),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 500.ms),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
