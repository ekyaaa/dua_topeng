import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../providers/game_session_provider.dart';

class VotingScreen extends ConsumerStatefulWidget {
  const VotingScreen({super.key});
  @override
  ConsumerState<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends ConsumerState<VotingScreen> {
  bool _showVoteUI = false;
  bool _voteSubmitted = false;

  void _resetForNextVoter() {
    setState(() {
      _showVoteUI = false;
      _voteSubmitted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameSessionProvider);
    final round = gameState.currentRound;
    if (round == null) return const Scaffold(body: Center(child: Text('Error')));

    // Semua vote masuk? → proses
    if (gameState.allVotesIn && !_voteSubmitted) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await ref.read(gameSessionProvider.notifier).processVotes();
      });
    }

    // Ada hasil voting?
    final votingResult = gameState.lastVotingResult;
    if (votingResult != null) {
      // Tie → tampilkan tie-break UI
      if (votingResult.isTie && gameState.tieBreakCandidates != null) {
        return _buildTieBreakScreen(gameState);
      }
      // Ada eliminasi → tampilkan hasil
      if (votingResult.eliminatedPlayer != null) {
        return _buildEliminationResult(gameState);
      }
    }

    // Game selesai?
    if (gameState.gameResult != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/undercover/result');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final voter = gameState.currentVoter;
    if (voter == null) return const Scaffold(body: Center(child: Text('Loading...')));

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Progress
                _buildVotingProgress(gameState),
                const SizedBox(height: 24),
                Expanded(
                  child: _voteSubmitted
                      ? _buildVoteConfirmation(voter.name)
                      : _showVoteUI
                          ? _buildVoteSelection(gameState)
                          : _buildHandoverScreen(voter.name),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVotingProgress(GameSessionState gameState) {
    final total = gameState.activePlayersForVoting.length;
    final current = gameState.currentVoterIndex;
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Voting', style: AppTextStyles.titleMedium),
        Text('${current + 1} / $total', style: AppTextStyles.labelLarge.copyWith(color: AppColors.accentPink)),
      ]),
      const SizedBox(height: 8),
      ClipRRect(borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: total > 0 ? (current + 1) / total : 0, minHeight: 4,
          backgroundColor: AppColors.surfaceLight,
          valueColor: const AlwaysStoppedAnimation(AppColors.accentPink))),
    ]).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildHandoverScreen(String voterName) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(shape: BoxShape.circle,
            color: AppColors.accentPink.withValues(alpha: 0.15)),
          child: const Icon(Icons.how_to_vote_rounded, color: AppColors.accentPink, size: 64),
        ).animate(onPlay: (c) => c.repeat(reverse: true))
            .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 1500.ms),
        const SizedBox(height: 32),
        Text('Giliran Voting', style: AppTextStyles.bodyMedium),
        const SizedBox(height: 8),
        Text(voterName, style: AppTextStyles.headlineLarge.copyWith(
          foreground: Paint()..shader = const LinearGradient(colors: AppColors.undercoverGradient)
              .createShader(const Rect.fromLTWH(0, 0, 250, 40)))),
        const SizedBox(height: 32),
        SizedBox(width: double.infinity, height: 56,
          child: ElevatedButton.icon(
            onPressed: () => setState(() => _showVoteUI = true),
            icon: const Icon(Icons.visibility_rounded),
            label: const Text('Mulai Vote'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentPink))),
        const SizedBox(height: 12),
        Text('Pastikan hanya kamu yang melihat layar!',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.accentOrange), textAlign: TextAlign.center),
      ]),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildVoteSelection(GameSessionState gameState) {
    final voter = gameState.currentVoter!;
    final candidates = gameState.activePlayersForVoting
        .where((p) => p.playerId != voter.playerId).toList();
    final tieCandidates = gameState.tieBreakCandidates;

    final votablePlayers = tieCandidates != null
        ? candidates.where((p) => tieCandidates.contains(p.playerId)).toList()
        : candidates;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Siapa yang mencurigakan?', style: AppTextStyles.titleMedium),
      const SizedBox(height: 4),
      Text('Tap untuk memilih', style: AppTextStyles.bodySmall),
      const SizedBox(height: 16),
      Expanded(
        child: ListView.builder(
          itemCount: votablePlayers.length,
          itemBuilder: (context, index) {
            final player = votablePlayers[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _confirmVote(context, player.playerId, player.name),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      CircleAvatar(
                        backgroundColor: AppColors.accentViolet.withValues(alpha: 0.2),
                        child: Text(player.name[0].toUpperCase(),
                          style: AppTextStyles.titleMedium.copyWith(color: AppColors.accentViolet))),
                      const SizedBox(width: 16),
                      Text(player.name, style: AppTextStyles.titleMedium),
                      const Spacer(),
                      const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 16),
                    ]),
                  ),
                ),
              ),
            ).animate().fadeIn(delay: (50 * index).ms, duration: 200.ms)
                .slideX(begin: 0.05, end: 0, duration: 200.ms);
          },
        ),
      ),
    ]).animate().fadeIn(duration: 300.ms);
  }

  void _confirmVote(BuildContext context, int targetId, String targetName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Konfirmasi Vote', style: AppTextStyles.titleLarge),
        content: Text('Kamu memilih $targetName sebagai undercover?',
          style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: AppColors.textMuted))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(gameSessionProvider.notifier).submitVote(targetId);
              setState(() => _voteSubmitted = true);
              Future.delayed(const Duration(seconds: 2), () {
                if (mounted) _resetForNextVoter();
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentPink),
            child: const Text('Konfirmasi')),
        ],
      ),
    );
  }

  Widget _buildVoteConfirmation(String voterName) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.check_circle_rounded, color: AppColors.accentGreen, size: 80),
        const SizedBox(height: 16),
        Text('Vote Tersimpan!', style: AppTextStyles.headlineMedium.copyWith(color: AppColors.accentGreen)),
        const SizedBox(height: 8),
        Text('Berikan device ke pemain berikutnya.', style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
      ]),
    ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.8, 0.8), duration: 300.ms);
  }

  Widget _buildTieBreakScreen(GameSessionState gameState) {
    final candidates = gameState.tieBreakCandidates!;
    final round = gameState.currentRound!;
    final tiedPlayers = round.players.where((p) => candidates.contains(p.playerId)).toList();

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.balance_rounded, color: AppColors.accentOrange, size: 64),
              const SizedBox(height: 24),
              Text('Hasil Seri!', style: AppTextStyles.headlineLarge.copyWith(color: AppColors.accentOrange)),
              const SizedBox(height: 8),
              Text('Pemain berikut memiliki jumlah vote yang sama:', style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ...tiedPlayers.map((p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Chip(
                  label: Text(p.name, style: AppTextStyles.labelLarge),
                  backgroundColor: AppColors.accentOrange.withValues(alpha: 0.2)),
              )),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ref.read(gameSessionProvider.notifier).startTieBreakVoting();
                    _resetForNextVoter();
                  },
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Vote Ulang (Kandidat Seri)'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentOrange))),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildEliminationResult(GameSessionState gameState) {
    final result = gameState.lastVotingResult!;
    final eliminated = result.eliminatedPlayer!;
    final isUndercover = eliminated.role.name == 'undercover';

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.person_remove_rounded,
                color: AppColors.accentRed, size: 64),
              const SizedBox(height: 24),
              Text('${eliminated.name}', style: AppTextStyles.headlineLarge),
              const SizedBox(height: 8),
              Text('telah dieliminasi!', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.accentRed)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: (isUndercover ? AppColors.accentGreen : AppColors.accentRed).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20)),
                child: Text(
                  isUndercover ? '🕵️ Dia adalah Undercover!' : '👤 Dia adalah Warga!',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: isUndercover ? AppColors.accentGreen : AppColors.accentRed))),
              const SizedBox(height: 32),
              if (gameState.gameResult != null)
                SizedBox(width: double.infinity, height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/undercover/result'),
                    icon: const Icon(Icons.emoji_events_rounded),
                    label: const Text('Lihat Hasil'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentGold)))
              else
                SizedBox(width: double.infinity, height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(gameSessionProvider.notifier).continueToNextRound();
                      context.go('/undercover/round');
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Lanjut Diskusi'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentViolet))),
            ]),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}
