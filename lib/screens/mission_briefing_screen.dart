import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_text_styles.dart';
import '../widgets/fingerprint_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/banner_text.dart';
import '../widgets/team_badge.dart';
import '../widgets/spy_background.dart';
import '../models/team.dart';
import '../providers/game_provider.dart';

class MissionBriefingScreen extends ConsumerWidget {
  const MissionBriefingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);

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
              const BannerText(text: 'MISSION BRIEFING'),
              const SizedBox(height: 20),
              const ClassifiedStamp(text: 'TOP SECRET'),
              const SizedBox(height: 20),
              ContentPanel(
                child: Text(
                  'You\'ve received intelligence that ${state.virusCount} out of the ${state.players.length} of you are double agents working for VIRUS!\n\n'
                  'Your briefing will tell you which agency you work for and your objective. '
                  'You can only imprison one person so make sure it\'s the right one.\n\n'
                  'Remember each other\'s names, review the agency logos, and figure out who is lying about who they are.',
                  style: AppTextStyles.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      const TeamBadge(team: Team.service, size: 80),
                      const SizedBox(height: 8),
                      Text('The Service', style: AppTextStyles.bodyMedium),
                    ],
                  ),
                  Column(
                    children: [
                      const TeamBadge(team: Team.virus, size: 80),
                      const SizedBox(height: 8),
                      Text('VIRUS', style: AppTextStyles.bodyMedium),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      bottomWidget: FingerprintButton(
        label: 'CONTINUE',
        onActivated: () => notifier.startRoleReveal(),
      ),
    );
  }
}
