import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/banner_text.dart';
import '../widgets/game_scaffold.dart';
import '../widgets/spy_background.dart';
import '../widgets/role_illustration.dart';
import '../widgets/operation_toggle_card.dart';
import '../models/game_state.dart';
import '../models/operation.dart';
import '../models/role.dart';
import '../providers/game_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);

    final effectiveOps = state.enabledOperations.isEmpty
        ? state.operationPreset.enabledOperations.toSet()
        : state.enabledOperations;

    return GameScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            const BannerText(text: 'GAME SETTINGS'),
            const SizedBox(height: 20),

            // ── Sound ──
            ContentPanel(
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        state.isMusicEnabled ? Icons.volume_up : Icons.volume_off,
                        color: AppColors.accent,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Text('SOUND', style: AppTextStyles.labelLarge),
                      const Spacer(),
                      Switch(
                        value: state.isMusicEnabled,
                        onChanged: (_) => notifier.toggleMusic(),
                        activeTrackColor: AppColors.accent,
                      ),
                    ],
                  ),
                  if (state.isMusicEnabled)
                    Slider(
                      value: state.musicVolume,
                      onChanged: notifier.setMusicVolume,
                      activeColor: AppColors.accent,
                      inactiveColor: AppColors.surfaceLight,
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Roles Section ──
            const BannerText(text: 'ROLES'),
            const SizedBox(height: 12),

            ContentPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose whether special roles are active. Without roles, all players are standard agents.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      for (final setting in RoleSetting.values)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: _RoleSettingButton(
                              label: setting.displayName,
                              selected: state.roleSetting == setting,
                              onTap: () => notifier.setRoleSetting(setting),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      state.roleSetting.description,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),

            if (state.roleSetting == RoleSetting.custom) ...[
              const SizedBox(height: 12),
              for (final role in AgentRole.values.where((r) => r != AgentRole.normal))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: RoleCard(
                    role: role,
                    enabled: state.enabledRoles.contains(role),
                    onToggle: (_) => notifier.toggleRole(role),
                  ),
                ),
            ],

            const SizedBox(height: 24),

            // ── Operations Section ──
            const BannerText(text: 'OPERATIONS'),
            const SizedBox(height: 12),

            ContentPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Toggle individual intel operations on or off. Pick a preset or customize your own mix.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final preset in OperationPreset.values)
                        _PresetChip(
                          label: preset.displayName,
                          selected: state.operationPreset == preset,
                          onTap: () => notifier.setOperationPreset(preset),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Base Operations
            _SectionLabel(text: 'BASE OPERATIONS'),
            const SizedBox(height: 8),
            for (final op in OperationType.values.where((o) => !o.isDeepCover))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: OperationToggleCard(
                  operation: op,
                  enabled: effectiveOps.contains(op),
                  onToggle: (_) => notifier.toggleOperation(op),
                ),
              ),

            const SizedBox(height: 16),

            // Deep Cover Operations
            _SectionLabel(text: 'DEEP COVER OPERATIONS'),
            const SizedBox(height: 8),
            for (final op in OperationType.values.where((o) => o.isDeepCover))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: OperationToggleCard(
                  operation: op,
                  enabled: effectiveOps.contains(op),
                  onToggle: (_) => notifier.toggleOperation(op),
                ),
              ),

            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomWidget: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => notifier.goToPhase(GamePhase.playerRegistration),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(
              'BACK',
              style: AppTextStyles.button.copyWith(
                color: AppColors.textOnAccent,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleSettingButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RoleSettingButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected
                ? AppColors.accent
                : AppColors.textMuted.withValues(alpha: 0.2),
          ),
        ),
        child: Center(
          child: Text(
            label.toUpperCase(),
            style: AppTextStyles.labelMedium.copyWith(
              color: selected ? AppColors.textOnAccent : AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accent.withValues(alpha: 0.2)
              : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.accent
                : AppColors.textMuted.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label.toUpperCase(),
          style: AppTextStyles.labelMedium.copyWith(
            color: selected ? AppColors.accent : AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.textMuted,
            letterSpacing: 1.5,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
