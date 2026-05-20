import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/models/wiki_data.dart';

/// Kartu rahasia animatif yang menampilkan kata, gambar, dan deskripsi.
class SecretCard extends StatelessWidget {
  final String playerName;
  final String secretWord;
  final WikiData? wikiData;
  final bool isRevealed;
  final VoidCallback onReveal;
  final VoidCallback onHide;

  const SecretCard({
    super.key,
    required this.playerName,
    required this.secretWord,
    this.wikiData,
    required this.isRevealed,
    required this.onReveal,
    required this.onHide,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.8, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            ),
            child: child,
          ),
        );
      },
      child: isRevealed ? _buildRevealedCard() : _buildHiddenCard(),
    );
  }

  Widget _buildHiddenCard() {
    return Container(
      key: const ValueKey('hidden'),
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.cardGradient,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.accentViolet.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentViolet.withValues(alpha: 0.2),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Player name
          Text(
            'Berikan device ke',
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            playerName,
            style: AppTextStyles.headlineLarge.copyWith(
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: AppColors.undercoverGradient,
                ).createShader(const Rect.fromLTWH(0, 0, 250, 40)),
            ),
          ),
          const SizedBox(height: 32),

          // Mystery icon
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentViolet.withValues(alpha: 0.15),
            ),
            child: const Icon(
              Icons.help_outline_rounded,
              color: AppColors.accentViolet,
              size: 64,
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.08, 1.08),
                duration: 1500.ms,
              ),

          const SizedBox(height: 32),

          // Reveal button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: onReveal,
              icon: const Icon(Icons.visibility_rounded),
              label: const Text('Lihat Kartu'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentViolet,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevealedCard() {
    return Container(
      key: const ValueKey('revealed'),
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.cardGradient,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.accentPink.withValues(alpha: 0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentPink.withValues(alpha: 0.3),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Player name badge
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.accentViolet.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              playerName,
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.accentViolet,
              ),
            ),
          )
              .animate()
              .fadeIn(duration: 300.ms),

          const SizedBox(height: 20),

          // Wikipedia image
          if (wikiData?.hasImage ?? false)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: wikiData!.imageUrl!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: 160,
                  color: AppColors.surfaceLight,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.accentViolet,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                errorWidget: (_, __, ___) => _buildPlaceholderImage(),
              ),
            )
                .animate()
                .fadeIn(delay: 200.ms, duration: 400.ms)
          else
            _buildPlaceholderImage()
                .animate()
                .fadeIn(delay: 200.ms, duration: 400.ms),

          const SizedBox(height: 20),

          // Secret word
          Text(
            'Kata Rahasiamu:',
            style: AppTextStyles.bodySmall,
          )
              .animate()
              .fadeIn(delay: 300.ms, duration: 300.ms),

          const SizedBox(height: 8),

          Text(
            secretWord,
            style: AppTextStyles.secretWord.copyWith(
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: AppColors.goldGradient,
                ).createShader(const Rect.fromLTWH(0, 0, 300, 50)),
            ),
            textAlign: TextAlign.center,
          )
              .animate()
              .fadeIn(delay: 400.ms, duration: 400.ms)
              .scale(
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1, 1),
                  duration: 400.ms),

          const SizedBox(height: 16),

          // Wikipedia description
          if (wikiData?.hasDescription ?? false)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                wikiData!.description!.length > 200
                    ? '${wikiData!.description!.substring(0, 200)}...'
                    : wikiData!.description!,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            )
                .animate()
                .fadeIn(delay: 500.ms, duration: 300.ms)
          else
            Text(
              'Deskripsi tidak ditemukan di Wikipedia.',
              style: AppTextStyles.bodySmall.copyWith(
                  fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            )
                .animate()
                .fadeIn(delay: 500.ms, duration: 300.ms),

          const SizedBox(height: 24),

          // Hide button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton.icon(
              onPressed: onHide,
              icon: const Icon(Icons.visibility_off_rounded),
              label: const Text('Sembunyikan & Lanjut'),
            ),
          )
              .animate()
              .fadeIn(delay: 600.ms, duration: 300.ms),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.image_not_supported_rounded,
            color: AppColors.textMuted,
            size: 40,
          ),
          const SizedBox(height: 8),
          Text(
            'Gambar tidak tersedia',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }
}
