import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/banner_text.dart';
import '../models/team.dart';
import '../models/role.dart';
import '../providers/game_provider.dart';

class EndScreen extends ConsumerWidget {
  const EndScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    final voteResult = notifier.voteResult;

    if (voteResult == null) return const SizedBox();

    final winners = state.players.where((p) => voteResult.winners[p.name] == true).toList();
    final losers = state.players.where((p) => voteResult.winners[p.name] != true).toList();

    return GameScaffold(
      showSettingsButton: true,
      onSettingsTap: () {},
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),

              const BannerText(text: 'WINNERS', backgroundColor: AppColors.accentDark),
              const SizedBox(height: 8),
              for (final p in winners)
                _playerRow(p.name, p.currentTeam, p.role, isWinner: true,
                  imprisoned: voteResult.imprisonedName == p.name),

              const SizedBox(height: 16),

              const BannerText(text: 'LOSERS', backgroundColor: AppColors.virusBadge),
              const SizedBox(height: 8),
              for (final p in losers)
                _playerRow(p.name, p.currentTeam, p.role, isWinner: false,
                  imprisoned: voteResult.imprisonedName == p.name),

              const SizedBox(height: 32),

              // New Game button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => notifier.newGame(),
                  icon: const Icon(Icons.refresh),
                  label: Text('NEW GAME', style: AppTextStyles.button.copyWith(color: AppColors.textOnAccent)),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => notifier.resetGame(),
                  icon: const Icon(Icons.replay, color: AppColors.accent),
                  label: Text('PLAY AGAIN (SAME PLAYERS)', style: AppTextStyles.button.copyWith(color: AppColors.accent)),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.accent)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _playerRow(String name, Team team, AgentRole role, {required bool isWinner, required bool imprisoned}) {
    final roleIcon = _roleIcon(role);
    final teamColor = team == Team.service ? AppColors.serviceBlue : AppColors.virusRed;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: teamColor.withValues(alpha: 0.15),
              border: Border.all(color: teamColor.withValues(alpha: 0.4)),
            ),
            child: Icon(
              team == Team.service ? Icons.visibility : Icons.bug_report,
              color: teamColor,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name.toUpperCase(), style: AppTextStyles.labelLarge),
                if (role != AgentRole.normal)
                  Row(
                    children: [
                      Icon(roleIcon, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        role.displayName,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (imprisoned)
            const Icon(Icons.lock, color: AppColors.danger, size: 20),
        ],
      ),
    );
  }

  IconData _roleIcon(AgentRole role) {
    switch (role) {
      case AgentRole.tripleAgent:
        return Icons.psychology_alt;
      case AgentRole.rogueAgent:
        return Icons.nights_stay;
      case AgentRole.deepCoverAgent:
        return Icons.masks;
      case AgentRole.suspiciousAgent:
        return Icons.help_outline;
      case AgentRole.serviceLoyalist:
      case AgentRole.virusLoyalist:
        return Icons.military_tech;
      case AgentRole.normal:
        return Icons.person;
    }
  }
}
