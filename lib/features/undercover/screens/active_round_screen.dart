import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../providers/game_session_provider.dart';

class ActiveRoundScreen extends ConsumerStatefulWidget {
  const ActiveRoundScreen({super.key});
  @override
  ConsumerState<ActiveRoundScreen> createState() => _ActiveRoundScreenState();
}

class _ActiveRoundScreenState extends ConsumerState<ActiveRoundScreen>
    with TickerProviderStateMixin {
  Timer? _timer;
  int _remainingSeconds = 0;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    final round = ref.read(gameSessionProvider).currentRound;
    if (round?.durationSeconds != null) {
      _remainingSeconds = round!.durationSeconds!;
      _startTimer();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
        if (_remainingSeconds <= 10) {
          _pulseController.forward().then((_) => _pulseController.reverse());
        }
      } else {
        _onTimerEnd();
      }
    });
  }

  void _onTimerEnd() {
    _timer?.cancel();
    ref.read(audioServiceProvider).playRoundEnd();
    _goToVoting();
  }

  void _goToVoting() {
    ref.read(gameSessionProvider.notifier).endDiscussion();
    if (mounted) context.go('/undercover/voting');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameSessionProvider);
    final round = gameState.currentRound;
    final isUnlimited = round?.durationSeconds == null;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text('Diskusi Dimulai!', style: AppTextStyles.headlineLarge)
                    .animate().fadeIn(duration: 400.ms),
                const SizedBox(height: 8),
                Text('Diskusikan di luar aplikasi.\nJangan ungkap katamu secara langsung!',
                    style: AppTextStyles.bodyMedium, textAlign: TextAlign.center)
                    .animate().fadeIn(delay: 200.ms, duration: 300.ms),
                const Spacer(),
                if (isUnlimited) _buildUnlimitedMode() else _buildTimerMode(),
                const Spacer(),
                _buildActivePlayersInfo(gameState),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(audioServiceProvider).playRoundEnd();
                      _goToVoting();
                    },
                    icon: const Icon(Icons.gavel_rounded),
                    label: Text(isUnlimited ? 'Akhiri Diskusi & Voting' : 'Skip ke Voting'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentPink),
                  ),
                ).animate().fadeIn(delay: 400.ms, duration: 300.ms),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimerMode() {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final isUrgent = _remainingSeconds <= 10;
    final total = ref.read(gameSessionProvider).currentRound?.durationSeconds ?? 1;
    final progress = _remainingSeconds / total;

    return SizedBox(
      width: 220, height: 220,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox(width: 220, height: 220,
          child: CircularProgressIndicator(value: progress, strokeWidth: 8,
            backgroundColor: AppColors.surfaceLight,
            valueColor: AlwaysStoppedAnimation(isUrgent ? AppColors.accentRed : AppColors.accentViolet))),
        AnimatedBuilder(animation: _pulseController, builder: (context, child) {
          return Transform.scale(
            scale: isUrgent ? 1.0 + (_pulseController.value * 0.1) : 1.0, child: child);
        }, child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
            style: AppTextStyles.displayLarge.copyWith(
              color: isUrgent ? AppColors.accentRed : AppColors.textPrimary,
              fontFeatures: [const FontFeature.tabularFigures()])),
          Text(isUrgent ? 'Hampir habis!' : 'tersisa',
            style: AppTextStyles.bodySmall.copyWith(
              color: isUrgent ? AppColors.accentRed : AppColors.textMuted)),
        ])),
      ]),
    ).animate().fadeIn(duration: 500.ms)
        .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1), duration: 500.ms);
  }

  Widget _buildUnlimitedMode() {
    return Column(children: [
      Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(shape: BoxShape.circle,
          color: AppColors.accentCyan.withValues(alpha: 0.1),
          border: Border.all(color: AppColors.accentCyan.withValues(alpha: 0.3), width: 2)),
        child: const Icon(Icons.all_inclusive_rounded, color: AppColors.accentCyan, size: 80),
      ).animate(onPlay: (c) => c.repeat(reverse: true))
          .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 2.seconds),
      const SizedBox(height: 24),
      Text('Mode Unlimited', style: AppTextStyles.headlineMedium.copyWith(color: AppColors.accentCyan)),
      const SizedBox(height: 8),
      Text('Akhiri diskusi saat kalian siap voting.', style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
    ]).animate().fadeIn(duration: 500.ms);
  }

  Widget _buildActivePlayersInfo(GameSessionState gameState) {
    final round = gameState.currentRound;
    if (round == null) return const SizedBox.shrink();
    final active = round.activePlayers.length;
    final eliminated = round.players.length - active;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(16)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        _buildStat(Icons.person_rounded, 'Aktif', '$active', AppColors.accentGreen),
        _buildStat(Icons.person_off_rounded, 'Eliminasi', '$eliminated', AppColors.accentRed),
        _buildStat(Icons.help_outline_rounded, 'Undercover', '?', AppColors.accentOrange),
      ]),
    ).animate().fadeIn(delay: 300.ms, duration: 300.ms);
  }

  Widget _buildStat(IconData icon, String label, String value, Color color) {
    return Column(children: [
      Icon(icon, color: color, size: 24), const SizedBox(height: 4),
      Text(value, style: AppTextStyles.titleLarge.copyWith(color: color)),
      Text(label, style: AppTextStyles.bodySmall),
    ]);
  }
}
