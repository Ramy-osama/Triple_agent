import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../models/operation.dart';

class OperationIllustration extends StatelessWidget {
  final OperationType operation;
  final double size;

  const OperationIllustration({
    super.key,
    required this.operation,
    this.size = 160,
  });

  @override
  Widget build(BuildContext context) {
    if (operation.isHiddenAgenda) {
      return _buildHiddenAgendaIllustration();
    }
    return _buildOperationIllustration();
  }

  Widget _buildHiddenAgendaIllustration() {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.15,
            child: Container(
              width: size * 0.85,
              height: size * 0.6,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.textMuted, width: 1.5),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: -0.1,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        'TOP SECRET',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: Colors.white,
                          fontSize: size * 0.1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOperationIllustration() {
    final config = _getConfig();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: config.bgColor,
        shape: BoxShape.circle,
        border: Border.all(color: config.borderColor, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(config.icon, size: size * 0.4, color: config.iconColor),
          if (config.subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              config.subtitle!,
              style: AppTextStyles.labelMedium.copyWith(
                color: config.iconColor,
                fontSize: size * 0.07,
              ),
            ),
          ],
        ],
      ),
    );
  }

  _OpConfig _getConfig() {
    switch (operation) {
      case OperationType.confession:
        return _OpConfig(
          icon: Icons.person,
          bgColor: AppColors.surface,
          borderColor: AppColors.accent.withValues(alpha: 0.4),
          iconColor: AppColors.accent,
          subtitle: 'CONFESSION',
        );
      case OperationType.secretIntel:
        return _OpConfig(
          icon: Icons.groups,
          bgColor: AppColors.surface,
          borderColor: AppColors.serviceBlue.withValues(alpha: 0.4),
          iconColor: AppColors.serviceBlue,
          subtitle: 'SECRET INTEL',
        );
      case OperationType.oldPhotographs:
        return _OpConfig(
          icon: Icons.photo_camera,
          bgColor: AppColors.surface,
          borderColor: AppColors.textMuted.withValues(alpha: 0.4),
          iconColor: AppColors.textSecondary,
          subtitle: 'OLD PHOTOS',
        );
      case OperationType.danishIntelligence:
        return _OpConfig(
          icon: Icons.cell_tower,
          bgColor: AppColors.surface,
          borderColor: AppColors.accent.withValues(alpha: 0.4),
          iconColor: AppColors.accent,
          subtitle: 'DANISH INTEL',
        );
      case OperationType.anonymousTip:
        return _OpConfig(
          icon: Icons.phone_in_talk,
          bgColor: AppColors.surface,
          borderColor: AppColors.textMuted.withValues(alpha: 0.4),
          iconColor: AppColors.textSecondary,
          subtitle: 'ANONYMOUS',
        );
      case OperationType.defector:
        return _OpConfig(
          icon: Icons.directions_walk,
          bgColor: AppColors.surface,
          borderColor: AppColors.warning.withValues(alpha: 0.4),
          iconColor: AppColors.warning,
          subtitle: 'DEFECTOR',
        );
      case OperationType.deepUndercover:
        return _OpConfig(
          icon: Icons.visibility_off,
          bgColor: AppColors.surface,
          borderColor: AppColors.virusRed.withValues(alpha: 0.4),
          iconColor: AppColors.virusRed,
          subtitle: 'UNDERCOVER',
        );
      case OperationType.unfortunateEncounter:
        return _OpConfig(
          icon: Icons.people,
          bgColor: AppColors.surface,
          borderColor: AppColors.warning.withValues(alpha: 0.4),
          iconColor: AppColors.warning,
          subtitle: 'ENCOUNTER',
        );
      case OperationType.incriminatingEvidence:
        return _OpConfig(
          icon: Icons.description,
          bgColor: AppColors.surface,
          borderColor: AppColors.danger.withValues(alpha: 0.4),
          iconColor: AppColors.danger,
          subtitle: 'EVIDENCE',
        );
      case OperationType.spyTransfer:
        return _OpConfig(
          icon: Icons.swap_horiz,
          bgColor: AppColors.surface,
          borderColor: AppColors.virusRed.withValues(alpha: 0.4),
          iconColor: AppColors.virusRed,
          subtitle: 'SPY TRANSFER',
        );
      default:
        return _OpConfig(
          icon: Icons.lock,
          bgColor: AppColors.surface,
          borderColor: AppColors.accent.withValues(alpha: 0.4),
          iconColor: AppColors.accent,
        );
    }
  }
}

class _OpConfig {
  final IconData icon;
  final Color bgColor;
  final Color borderColor;
  final Color iconColor;
  final String? subtitle;

  const _OpConfig({
    required this.icon,
    required this.bgColor,
    required this.borderColor,
    required this.iconColor,
    this.subtitle,
  });
}
