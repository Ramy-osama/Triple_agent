import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_text_styles.dart';
import '../widgets/fingerprint_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/banner_text.dart';
import '../widgets/spy_background.dart';
import '../providers/game_provider.dart';

class OperationsPhaseScreen extends ConsumerWidget {
  const OperationsPhaseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(gameProvider.notifier);

    return GameScaffold(
      showSettingsButton: true,
      onSettingsTap: () {},
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const BannerText(text: 'OPERATIONS PHASE'),
              const SizedBox(height: 28),
              ContentPanel(
                child: Text(
                  'Each person will be given one operation before you move on to the Accusation Phase.',
                  style: AppTextStyles.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              ContentPanel(
                child: Text(
                  'Always read the operation description out loud before handing the device to the assigned agent to secretly look at the results.',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomWidget: FingerprintButton(
        label: 'BEGIN OPERATIONS',
        onActivated: () => notifier.startOperations(),
      ),
    );
  }
}
