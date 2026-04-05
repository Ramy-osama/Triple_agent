import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/fingerprint_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/banner_text.dart';
import '../widgets/spy_background.dart';
import '../providers/game_provider.dart';

class ImprisonedScreen extends ConsumerWidget {
  const ImprisonedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(gameProvider.notifier);
    final voteResult = notifier.voteResult;

    if (voteResult == null) return const SizedBox();

    return GameScaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              const BannerText(text: 'RESULTS'),
              const SizedBox(height: 20),

              ContentPanel(
                child: Column(
                  children: [
                    for (final entry in voteResult.tally.entries)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          color: entry.key == voteResult.imprisonedName
                              ? AppColors.danger.withValues(alpha: 0.15)
                              : AppColors.background.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: entry.key == voteResult.imprisonedName ? AppColors.danger : AppColors.divider,
                            width: entry.key == voteResult.imprisonedName ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(entry.key.toUpperCase(), style: AppTextStyles.labelLarge),
                            ),
                            Text('${entry.value}', style: AppTextStyles.headline3),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              if (voteResult.isTied) ...[
                Text('TIED VOTE', style: AppTextStyles.headline2.copyWith(color: AppColors.warning), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text('No one is imprisoned.', style: AppTextStyles.bodyLarge, textAlign: TextAlign.center),
              ] else ...[
                Text(
                  '${voteResult.imprisonedName?.toUpperCase()}',
                  style: AppTextStyles.playerName,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text('was imprisoned.', style: AppTextStyles.bodyLarge, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.danger.withValues(alpha: 0.1),
                    border: Border.all(color: AppColors.danger.withValues(alpha: 0.4), width: 2),
                  ),
                  child: Icon(Icons.lock_person, size: 56, color: AppColors.danger),
                )
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .shakeX(duration: 600.ms, hz: 3, amount: 4),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomWidget: FingerprintButton(
        label: 'REVEAL TEAM',
        onActivated: () => notifier.revealWinner(),
      ),
    );
  }
}
