import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_text_styles.dart';
import '../widgets/countdown_timer.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/banner_text.dart';
import '../widgets/spy_background.dart';
import '../providers/game_provider.dart';

class DiscussionPhaseScreen extends ConsumerWidget {
  const DiscussionPhaseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(gameProvider.notifier);

    return GameScaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const BannerText(text: 'DISCUSSION PHASE'),
              const SizedBox(height: 20),
              ContentPanel(
                child: Column(
                  children: [
                    Text(
                      'You have two minutes to discuss your suspicions. '
                      'When the time is up you\'ll pass the device around and secretly vote for an agent.',
                      style: AppTextStyles.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Whoever gets the most votes is imprisoned and their agency loses.',
                      style: AppTextStyles.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'If the vote is tied, no one is imprisoned. VIRUS wins unless there are no longer any VIRUS agents in play.',
                      style: AppTextStyles.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              CountdownTimer(
                duration: const Duration(minutes: 2),
                onFinished: () => notifier.startAccusation(),
                onSkip: () => notifier.startAccusation(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
