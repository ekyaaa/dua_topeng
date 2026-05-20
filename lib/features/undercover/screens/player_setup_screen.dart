import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/extensions.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../providers/player_setup_provider.dart';
import '../providers/round_settings_provider.dart';

/// Halaman setup pemain: tambah, pilih, dan kelola daftar pemain.
class PlayerSetupScreen extends ConsumerStatefulWidget {
  const PlayerSetupScreen({super.key});

  @override
  ConsumerState<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends ConsumerState<PlayerSetupScreen> {
  final _nameController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _addPlayer() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      context.showSnackBar('Masukkan nama pemain!', isError: true);
      return;
    }
    ref.read(playerSetupProvider.notifier).addPlayer(name);
    _nameController.clear();
    _focusNode.requestFocus();
  }

  void _proceedToSettings() {
    final notifier = ref.read(playerSetupProvider.notifier);
    if (!notifier.hasEnoughPlayers) {
      context.showSnackBar(
        'Minimal ${AppConstants.minPlayers} pemain untuk bermain!',
        isError: true,
      );
      return;
    }

    // Set total players ke round settings
    final selectedCount =
        ref.read(playerSetupProvider).selectedPlayers.length;
    ref.read(roundSettingsProvider.notifier).setTotalPlayers(selectedCount);

    context.go('/undercover/settings');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(playerSetupProvider);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // ── App Bar ──
              _buildAppBar(),

              // ── Input Area ──
              _buildInputSection(),

              // ── Player Count Info ──
              _buildPlayerCount(state),

              // ── Player List ──
              Expanded(
                child: _buildPlayerList(state),
              ),

              // ── Bottom Action ──
              _buildBottomAction(state),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.arrow_back_rounded,
                color: AppColors.textPrimary),
          ),
          const SizedBox(width: 8),
          Text('Setup Pemain', style: AppTextStyles.headlineSmall),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildInputSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _nameController,
              focusNode: _focusNode,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'Nama pemain...',
                prefixIcon: Icon(Icons.person_add_rounded,
                    color: AppColors.accentViolet),
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _addPlayer(),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _addPlayer,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppColors.undercoverGradient,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPink.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.add_rounded,
                  color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms, duration: 300.ms);
  }

  Widget _buildPlayerCount(PlayerSetupState state) {
    final selected = state.selectedPlayers.length;
    final total = state.allPlayers.length;
    final isEnough = selected >= AppConstants.minPlayers;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isEnough
                  ? AppColors.accentGreen.withValues(alpha: 0.2)
                  : AppColors.accentOrange.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$selected terpilih',
              style: AppTextStyles.labelLarge.copyWith(
                color:
                    isEnough ? AppColors.accentGreen : AppColors.accentOrange,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'dari $total pemain',
            style: AppTextStyles.bodySmall,
          ),
          const Spacer(),
          if (state.allPlayers.isNotEmpty) ...[
            TextButton(
              onPressed: () =>
                  ref.read(playerSetupProvider.notifier).selectAll(),
              child: Text('Semua',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.accentViolet)),
            ),
            TextButton(
              onPressed: () =>
                  ref.read(playerSetupProvider.notifier).deselectAll(),
              child: Text('Reset',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.textMuted)),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 300.ms);
  }

  Widget _buildPlayerList(PlayerSetupState state) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentViolet),
      );
    }

    if (state.allPlayers.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.group_add_rounded,
                color: AppColors.textMuted, size: 64),
            const SizedBox(height: 16),
            Text(
              'Belum ada pemain.\nTambahkan nama di atas!',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: state.allPlayers.length,
      itemBuilder: (context, index) {
        final player = state.allPlayers[index];
        final isSelected =
            state.selectedPlayers.any((p) => p.id == player.id);

        return _PlayerTile(
          player: player,
          isSelected: isSelected,
          onToggle: () =>
              ref.read(playerSetupProvider.notifier).togglePlayer(player),
          onDelete: () =>
              ref.read(playerSetupProvider.notifier).deletePlayer(player),
        )
            .animate()
            .fadeIn(delay: (50 * index).ms, duration: 300.ms)
            .slideX(begin: 0.1, end: 0, duration: 300.ms);
      },
    );
  }

  Widget _buildBottomAction(PlayerSetupState state) {
    final isEnough =
        state.selectedPlayers.length >= AppConstants.minPlayers;

    return Container(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: isEnough ? _proceedToSettings : null,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isEnough ? null : AppColors.surfaceLight,
            disabledBackgroundColor: AppColors.surfaceLight,
            disabledForegroundColor: AppColors.textMuted,
          ),
          child: Text(
            isEnough
                ? 'Lanjut ke Setting (${state.selectedPlayers.length} pemain)'
                : 'Minimal ${AppConstants.minPlayers} pemain',
            style: AppTextStyles.buttonText.copyWith(
              color: isEnough ? AppColors.textOnAccent : AppColors.textMuted,
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 300.ms);
  }
}

/// Tile individual untuk setiap pemain.
class _PlayerTile extends StatelessWidget {
  final dynamic player;
  final bool isSelected;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _PlayerTile({
    required this.player,
    required this.isSelected,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.accentViolet.withValues(alpha: 0.15)
            : AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected
              ? AppColors.accentViolet.withValues(alpha: 0.5)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: isSelected
              ? AppColors.accentViolet
              : AppColors.surfaceLight,
          child: Text(
            player.name[0].toUpperCase(),
            style: AppTextStyles.titleMedium.copyWith(
              color: isSelected
                  ? AppColors.textOnAccent
                  : AppColors.textSecondary,
            ),
          ),
        ),
        title: Text(
          player.name,
          style: AppTextStyles.titleMedium.copyWith(
            color: isSelected
                ? AppColors.textPrimary
                : AppColors.textSecondary,
          ),
        ),
        subtitle: Text(
          'Skor: ${player.score}',
          style: AppTextStyles.bodySmall,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Checkbox toggle
            GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.accentViolet
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.accentViolet
                        : AppColors.textMuted,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 18)
                    : null,
              ),
            ),
            const SizedBox(width: 8),
            // Delete
            IconButton(
              onPressed: onDelete,
              icon: Icon(Icons.close_rounded,
                  color: AppColors.textMuted, size: 20),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        onTap: onToggle,
      ),
    );
  }
}
