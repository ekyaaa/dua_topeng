import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/providers/core_providers.dart';
import '../../../data/models/wiki_data.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../providers/game_session_provider.dart';
import '../widgets/secret_card.dart';

/// Halaman pembagian kartu: device bergantian ke setiap pemain.
class CardDistributionScreen extends ConsumerStatefulWidget {
  const CardDistributionScreen({super.key});

  @override
  ConsumerState<CardDistributionScreen> createState() =>
      _CardDistributionScreenState();
}

class _CardDistributionScreenState
    extends ConsumerState<CardDistributionScreen> {
  final Map<String, WikiData> _wikiCache = {};
  bool _isLoadingWiki = false;

  @override
  void initState() {
    super.initState();
    _prefetchWikiData();
  }

  /// Pre-fetch Wikipedia data untuk kedua kata.
  Future<void> _prefetchWikiData() async {
    final gameState = ref.read(gameSessionProvider);
    final round = gameState.currentRound;
    if (round == null) return;

    setState(() => _isLoadingWiki = true);

    final wikiService = ref.read(wikipediaServiceProvider);

    // Fetch kedua kata secara paralel
    final futures = [
      wikiService.fetchSummary(round.citizenWord),
      wikiService.fetchSummary(round.undercoverWord),
    ];
    final results = await Future.wait(futures);

    _wikiCache[round.citizenWord.toLowerCase()] = results[0];
    _wikiCache[round.undercoverWord.toLowerCase()] = results[1];

    if (mounted) {
      setState(() => _isLoadingWiki = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameSessionProvider);
    final round = gameState.currentRound;

    if (round == null) {
      return const Scaffold(
        body: Center(child: Text('Error: No round data')),
      );
    }

    // Semua kartu sudah dibagikan?
    if (gameState.allCardsDistributed) {
      // Auto-navigate ke ronde aktif
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(gameSessionProvider.notifier).finishCardDistribution();
        context.go('/undercover/round');
      });
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.accentViolet),
        ),
      );
    }

    final currentPlayer = gameState.currentPlayer!;
    final wikiData =
        _wikiCache[currentPlayer.word.toLowerCase()];

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // ── Progress ──
                _buildProgress(gameState),
                const SizedBox(height: 16),

                // ── Card ──
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: SecretCard(
                        playerName: currentPlayer.name,
                        secretWord: currentPlayer.word,
                        wikiData: _isLoadingWiki ? null : wikiData,
                        isRevealed: gameState.isCardRevealed,
                        onReveal: () => ref
                            .read(gameSessionProvider.notifier)
                            .revealCard(),
                        onHide: () => ref
                            .read(gameSessionProvider.notifier)
                            .hideCardAndNext(),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Warning ──
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentOrange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.accentOrange.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: AppColors.accentOrange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Jangan biarkan pemain lain melihat kartumu!',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.accentOrange,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 300.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgress(GameSessionState gameState) {
    final total = gameState.currentRound!.players.length;
    final current = gameState.currentCardIndex + 1;
    final progress = current / total;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pembagian Kartu',
              style: AppTextStyles.titleMedium,
            ),
            Text(
              '$current / $total',
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.accentViolet,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.surfaceLight,
            valueColor: const AlwaysStoppedAnimation(AppColors.accentViolet),
            minHeight: 4,
          ),
        ),
      ],
    ).animate().fadeIn(duration: 300.ms);
  }
}
