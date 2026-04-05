import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/fingerprint_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/team_badge.dart';
import '../widgets/role_illustration.dart';
import '../widgets/for_your_eyes_only.dart';
import '../widgets/spy_background.dart';
import '../models/team.dart';
import '../models/role.dart';
import '../providers/game_provider.dart';

class RoleRevealScreen extends ConsumerStatefulWidget {
  const RoleRevealScreen({super.key});

  @override
  ConsumerState<RoleRevealScreen> createState() => _RoleRevealScreenState();
}

class _RoleRevealScreenState extends ConsumerState<RoleRevealScreen> {
  bool _revealed = false;
  int _lastPlayerIndex = -1;

  @override
  void initState() {
    super.initState();
    _lastPlayerIndex = -1;
  }

  void _onPlayerChanged(int newIndex) {
    if (_lastPlayerIndex != newIndex) {
      _lastPlayerIndex = newIndex;
      setState(() {
        _revealed = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    final player = state.currentPlayer;

    if (player == null) return const SizedBox();

    ref.listen<int>(
      gameProvider.select((s) => s.currentPlayerIndex),
      (prev, next) => _onPlayerChanged(next),
    );

    if (_lastPlayerIndex == -1) {
      _lastPlayerIndex = state.currentPlayerIndex;
    }

    if (!_revealed) {
      return GameScaffold(
        showSettingsButton: true,
        onSettingsTap: () {},
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(player.name.toUpperCase(), style: AppTextStyles.playerName, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                SpyIcon(size: 100, color: AppColors.accent),
                const SizedBox(height: 24),
                ContentPanel(
                  child: Text(
                    'Tap and hold below to receive your mission briefing.\n\nAlways keep the screen hidden while reviewing.',
                    style: AppTextStyles.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomWidget: FingerprintButton(
          label: 'REVEAL YOUR ROLE',
          onActivated: () => setState(() => _revealed = true),
        ),
      );
    }

    final displayTeam =
        player.role == AgentRole.tripleAgent ? Team.service : player.currentTeam;
    final isVirus =
        player.currentTeam == Team.virus && player.role != AgentRole.tripleAgent;
    final teammates = notifier.getVirusTeammatesFor(player);
    final hasSpecialRole = player.role != AgentRole.normal;

    return GameScaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              DossierHeader(playerName: player.name),
              const SizedBox(height: 20),

              // Team badge
              TeamBadge(team: displayTeam, size: 120)
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .scaleXY(begin: 0.5, end: 1.0, duration: 500.ms, curve: Curves.elasticOut),
              const SizedBox(height: 20),

              ContentPanel(
                borderColor: isVirus
                    ? AppColors.virusRed.withValues(alpha: 0.3)
                    : AppColors.serviceBlue.withValues(alpha: 0.3),
                child: Text(
                  isVirus
                      ? 'For the moment you work for VIRUS. Your mission is to stay hidden and get the agents to imprison one of their own.'
                      : 'For the moment you work for The Service.',
                  style: AppTextStyles.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),

              if (!isVirus && player.role != AgentRole.tripleAgent) ...[
                const SizedBox(height: 12),
                ContentPanel(
                  child: Column(
                    children: [
                      Text(
                        'There are ${state.virusCount} VIRUS agents.',
                        style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'To win you must imprison one of them or anyone they recruit!',
                        style: AppTextStyles.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],

              if (isVirus && teammates.isNotEmpty) ...[
                const SizedBox(height: 12),
                ContentPanel(
                  borderColor: AppColors.virusRed.withValues(alpha: 0.3),
                  child: Column(
                    children: [
                      Text(
                        'There ${teammates.length == 1 ? "is" : "are"} ${teammates.length} other VIRUS agent${teammates.length > 1 ? "s" : ""} working with you.',
                        style: AppTextStyles.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      for (final name in teammates)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.virusRed.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.virusRed.withValues(alpha: 0.3)),
                          ),
                          child: Text(name.toUpperCase(), style: AppTextStyles.labelLarge, textAlign: TextAlign.center),
                        ),
                    ],
                  ),
                ),
              ],

              // Special role section with illustration
              if (hasSpecialRole) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.08),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'SPECIAL ROLE',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.textMuted,
                          letterSpacing: 3,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 12),
                      RoleIllustration(
                        role: player.role,
                        team: player.currentTeam,
                        size: 120,
                      ).animate()
                          .fadeIn(duration: 500.ms, delay: 200.ms)
                          .scaleXY(begin: 0.7, end: 1.0, duration: 400.ms, curve: Curves.elasticOut),
                      const SizedBox(height: 14),
                      Text(
                        player.role.displayName.toUpperCase(),
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.accent,
                          letterSpacing: 2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          player.role.description,
                          style: AppTextStyles.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),
              Text(
                'AFTER PRESSING, PASS THE DEVICE',
                style: AppTextStyles.labelMedium.copyWith(color: AppColors.warning),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const ForYourEyesOnly(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomWidget: FingerprintButton(
        label: 'DONE',
        onActivated: () {
          notifier.nextRoleReveal();
        },
      ),
    );
  }
}
