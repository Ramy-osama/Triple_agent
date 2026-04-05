import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/fingerprint_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/team_badge.dart';
import '../widgets/spy_background.dart';
import '../models/team.dart';
import '../models/player.dart';
import '../providers/game_provider.dart';

class WinnerRevealScreen extends ConsumerWidget {
  const WinnerRevealScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    final voteResult = notifier.voteResult;

    if (voteResult == null) return const SizedBox();

    final imprisoned = voteResult.imprisonedName;
    Player? imprisonedPlayer;
    if (imprisoned != null) {
      imprisonedPlayer = state.players.firstWhere((p) => p.name == imprisoned);
    }

    return GameScaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (imprisoned != null) ...[
                Text(imprisoned.toUpperCase(), style: AppTextStyles.playerName, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text('THEY WORKED FOR...', style: AppTextStyles.labelMedium, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                TeamBadge(team: imprisonedPlayer!.currentTeam, size: 130)
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 300.ms)
                    .scaleXY(begin: 0.3, end: 1.0, duration: 700.ms, curve: Curves.elasticOut),
                const SizedBox(height: 32),
              ],

              if (voteResult.winningTeam != null)
                ContentPanel(
                  borderColor: voteResult.winningTeam == Team.service
                      ? AppColors.serviceBlue
                      : AppColors.virusRed,
                  child: Text(
                    '${voteResult.winningTeam!.displayName.toUpperCase()} WINS!',
                    style: AppTextStyles.headline2.copyWith(
                      color: voteResult.winningTeam == Team.service
                          ? AppColors.serviceBlue
                          : AppColors.virusRed,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ContentPanel(
                  borderColor: AppColors.warning,
                  child: Text(
                    'SCAPEGOAT WINS!\nEveryone else loses.',
                    style: AppTextStyles.headline3.copyWith(color: AppColors.warning),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomWidget: FingerprintButton(
        label: 'CONTINUE',
        onActivated: () => notifier.showEndScreen(),
      ),
    );
  }
}
