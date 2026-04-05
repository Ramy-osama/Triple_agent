import 'package:flutter/material.dart';
import '../models/operation.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class OperationToggleCard extends StatelessWidget {
  final OperationType operation;
  final bool enabled;
  final ValueChanged<bool> onToggle;

  const OperationToggleCard({
    super.key,
    required this.operation,
    required this.enabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final config = _configFor(operation);
    return GestureDetector(
      onTap: () => onToggle(!enabled),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: enabled
              ? config.color.withValues(alpha: 0.1)
              : AppColors.surface.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: enabled
                ? config.color.withValues(alpha: 0.4)
                : AppColors.textMuted.withValues(alpha: 0.12),
            width: enabled ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: enabled
                    ? config.color.withValues(alpha: 0.2)
                    : AppColors.surfaceLight,
              ),
              child: Icon(
                config.icon,
                color: enabled ? config.color : AppColors.textMuted,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          operation.displayName.toUpperCase(),
                          style: AppTextStyles.labelMedium.copyWith(
                            color: enabled
                                ? AppColors.textPrimary
                                : AppColors.textMuted,
                            fontSize: 12,
                            letterSpacing: 0.8,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (operation.isHiddenAgenda) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            'HIDDEN',
                            style: TextStyle(
                              color: AppColors.danger,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                      if (operation.isDeepCover && !operation.isHiddenAgenda) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            'DEEP COVER',
                            style: TextStyle(
                              color: AppColors.warning,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _shortDescription(operation),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: enabled
                          ? AppColors.textSecondary
                          : AppColors.textMuted.withValues(alpha: 0.5),
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: enabled ? config.color : Colors.transparent,
                border: Border.all(
                  color: enabled ? config.color : AppColors.textMuted,
                  width: 2,
                ),
              ),
              child: enabled
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  static String _shortDescription(OperationType op) {
    switch (op) {
      case OperationType.grudge:
        return 'Win condition: target must be imprisoned';
      case OperationType.infatuation:
        return 'Win condition tied to another player';
      case OperationType.confession:
        return 'Show your team to one player';
      case OperationType.secretIntel:
        return 'Check if two players include VIRUS';
      case OperationType.operationScapegoat:
        return 'Win if you get imprisoned';
      case OperationType.sleeperAgent:
        return 'Switch teams secretly';
      case OperationType.secretTip:
        return 'Learn one player\'s team';
      case OperationType.oldPhotographs:
        return 'See two players from same original team';
      case OperationType.danishIntelligence:
        return 'Two names: one VIRUS, one not';
      case OperationType.anonymousTip:
        return 'Learn one player\'s agency';
      case OperationType.defector:
        return 'Choose to switch teams';
      case OperationType.deepUndercover:
        return 'Check one player, may join VIRUS';
      case OperationType.unfortunateEncounter:
        return 'Both players see mutual status';
      case OperationType.incriminatingEvidence:
        return 'Add or remove a vote against someone';
      case OperationType.spyTransfer:
        return 'Swap teams with another player';
    }
  }

  static _OpCardConfig _configFor(OperationType op) {
    if (op.isHiddenAgenda) {
      return const _OpCardConfig(Icons.lock, AppColors.danger);
    }
    switch (op) {
      case OperationType.confession:
        return const _OpCardConfig(Icons.person, AppColors.accent);
      case OperationType.secretIntel:
        return const _OpCardConfig(Icons.groups, AppColors.serviceBlue);
      case OperationType.oldPhotographs:
        return _OpCardConfig(Icons.photo_camera, AppColors.textSecondary);
      case OperationType.danishIntelligence:
        return const _OpCardConfig(Icons.cell_tower, AppColors.accent);
      case OperationType.anonymousTip:
        return _OpCardConfig(Icons.phone_in_talk, AppColors.textSecondary);
      case OperationType.defector:
        return const _OpCardConfig(Icons.directions_walk, AppColors.warning);
      case OperationType.deepUndercover:
        return const _OpCardConfig(Icons.visibility_off, AppColors.virusRed);
      case OperationType.unfortunateEncounter:
        return const _OpCardConfig(Icons.people, AppColors.warning);
      case OperationType.incriminatingEvidence:
        return const _OpCardConfig(Icons.description, AppColors.danger);
      case OperationType.spyTransfer:
        return const _OpCardConfig(Icons.swap_horiz, AppColors.virusRed);
      default:
        return const _OpCardConfig(Icons.lock, AppColors.accent);
    }
  }
}

class _OpCardConfig {
  final IconData icon;
  final Color color;
  const _OpCardConfig(this.icon, this.color);
}
