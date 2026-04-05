import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/fingerprint_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/spy_background.dart';
import '../providers/game_provider.dart';

class WaitingScreen extends ConsumerWidget {
  const WaitingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(gameProvider.notifier);

    return GameScaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'WAITING FOR NEXT OPERATION...',
                style: AppTextStyles.headline3,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SpyIcon(size: 90, color: AppColors.accent),
              const SizedBox(height: 32),
              ContentPanel(
                child: Text(
                  'Return device to the table.\nYou may tell the truth or lie about your new information.',
                  style: AppTextStyles.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomWidget: FingerprintButton(
        label: 'NEXT OPERATION',
        onActivated: () => notifier.showNextOperationCard(),
      ),
    );
  }
}
