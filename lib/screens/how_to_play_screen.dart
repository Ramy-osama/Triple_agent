import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/fingerprint_button.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/banner_text.dart';
import '../providers/game_provider.dart';
import 'rules_screen.dart';

class HowToPlayScreen extends ConsumerWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GameScaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Text(
                'TRIPLE\nAGENT!',
                style: AppTextStyles.headline1,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const BannerText(text: 'HOW TO PLAY'),
              const SizedBox(height: 24),
              _buildFlowStep('1', Icons.assignment, 'GET YOUR BRIEFING',
                  'Each agent receives a secret team assignment.'),
              _buildFlowStep('2', Icons.content_paste, 'COMPLETE OPERATIONS',
                  'Each agent gets a secret operation to complete.'),
              _buildFlowStep('3', Icons.how_to_vote, 'ACCUSE YOUR FRIENDS',
                  'Discuss and vote to imprison one suspect.'),
              _buildFlowStep('4', Icons.search, 'FIND THE TRAITORS',
                  'Discover who was working for VIRUS!'),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RulesScreen()),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  decoration: BoxDecoration(
                    color: AppColors.bannerDark,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          'CHECKOUT THE FULL RULES:',
                          style: AppTextStyles.labelLarge.copyWith(color: AppColors.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.menu_book, color: AppColors.surfaceLight, size: 32),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomWidget: FingerprintButton(
        label: 'PLAY!',
        onActivated: () {
          ref.read(gameProvider.notifier).startGame();
        },
      ),
    );
  }

  Widget _buildFlowStep(String number, IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: AppTextStyles.labelLarge.copyWith(color: AppColors.textOnAccent),
            ),
          ),
          const SizedBox(width: 14),
          Icon(icon, size: 28, color: AppColors.accent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge),
                const SizedBox(height: 2),
                Text(desc, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
