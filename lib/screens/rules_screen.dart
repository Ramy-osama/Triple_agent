import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/banner_text.dart';
import '../models/operation.dart';
import '../models/role.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('RULES', style: AppTextStyles.headline3),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BannerText(text: 'GAME OVERVIEW'),
            const SizedBox(height: 12),
            _buildInfoCard(
              'Each player gets a secret team assignment (The Service or VIRUS) '
              'and one secret operation. After all operations are done, '
              'discuss and vote to imprison one player. If a VIRUS agent '
              'is imprisoned, The Service wins. Otherwise, VIRUS wins!',
            ),
            const SizedBox(height: 24),
            const BannerText(text: 'PHASES'),
            const SizedBox(height: 12),
            _buildPhaseStep('1', 'BRIEFING', 'Each agent receives their team assignment and role.'),
            _buildPhaseStep('2', 'OPERATIONS', 'Each agent completes one secret operation.'),
            _buildPhaseStep('3', 'DISCUSSION', '2 minutes to discuss, accuse, and deduce.'),
            _buildPhaseStep('4', 'VOTING', 'Each agent secretly votes to imprison someone.'),
            _buildPhaseStep('5', 'RESULTS', 'The imprisoned agent\'s team is revealed.'),
            const SizedBox(height: 24),
            const BannerText(text: 'ROLES'),
            const SizedBox(height: 12),
            ...AgentRole.values.where((r) => r != AgentRole.normal).map(_buildRoleCard),
            const SizedBox(height: 24),
            const BannerText(text: 'BASE OPERATIONS'),
            const SizedBox(height: 12),
            _buildOperationsGrid(
              OperationType.values.where((o) => !o.isDeepCover).toList(),
            ),
            const SizedBox(height: 12),
            ...OperationType.values
                .where((o) => !o.isDeepCover)
                .map(_buildOperationDetail),
            const SizedBox(height: 24),
            const BannerText(text: 'DEEP COVER OPERATIONS'),
            const SizedBox(height: 12),
            _buildOperationsGrid(
              OperationType.values.where((o) => o.isDeepCover).toList(),
            ),
            const SizedBox(height: 12),
            ...OperationType.values
                .where((o) => o.isDeepCover)
                .map(_buildOperationDetail),
            const SizedBox(height: 32),
            const BannerText(text: 'WIN CONDITIONS'),
            const SizedBox(height: 12),
            _buildInfoCard(
              'THE SERVICE wins if the imprisoned player is '
              'currently on VIRUS team.\n\n'
              'VIRUS wins if no VIRUS agent is imprisoned '
              '(tied vote or a Service agent is imprisoned).\n\n'
              'Hidden Agendas can override your win condition!',
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.2)),
      ),
      child: Text(text, style: AppTextStyles.bodyMedium),
    );
  }

  Widget _buildPhaseStep(String number, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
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
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge),
                const SizedBox(height: 2),
                Text(description, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard(AgentRole role) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_getRoleIcon(role), size: 36, color: _getRoleColor(role)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  role.displayName.toUpperCase(),
                  style: AppTextStyles.labelLarge.copyWith(color: _getRoleColor(role)),
                ),
                const SizedBox(height: 4),
                Text(role.description, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getRoleIcon(AgentRole role) {
    switch (role) {
      case AgentRole.rogueAgent:
        return Icons.person_off;
      case AgentRole.tripleAgent:
        return Icons.help_outline;
      case AgentRole.deepCoverAgent:
        return Icons.shield;
      case AgentRole.suspiciousAgent:
        return Icons.warning_amber;
      case AgentRole.serviceLoyalist:
        return Icons.verified_user;
      case AgentRole.virusLoyalist:
        return Icons.bug_report;
      default:
        return Icons.person;
    }
  }

  Color _getRoleColor(AgentRole role) {
    switch (role) {
      case AgentRole.rogueAgent:
        return AppColors.warning;
      case AgentRole.tripleAgent:
        return AppColors.accent;
      case AgentRole.deepCoverAgent:
        return AppColors.serviceBlue;
      case AgentRole.suspiciousAgent:
        return AppColors.warning;
      case AgentRole.serviceLoyalist:
        return AppColors.serviceBlue;
      case AgentRole.virusLoyalist:
        return AppColors.virusRed;
      default:
        return AppColors.textSecondary;
    }
  }

  Widget _buildOperationsGrid(List<OperationType> ops) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ops.map((op) {
        return Container(
          width: 80,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_getOpIcon(op), size: 32, color: _getOpColor(op)),
              const SizedBox(height: 4),
              Text(
                op.displayName.toUpperCase(),
                style: AppTextStyles.bodySmall.copyWith(fontSize: 8, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOperationDetail(OperationType op) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_getOpIcon(op), size: 28, color: _getOpColor(op)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        op.displayName.toUpperCase(),
                        style: AppTextStyles.labelLarge,
                      ),
                    ),
                    if (op.isHiddenAgenda)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'HIDDEN AGENDA',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (op.involvesTeamSwap)
                      Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.warning,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'TEAM SWAP',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.background,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(op.publicDescription('The active player'), style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getOpIcon(OperationType op) {
    switch (op) {
      case OperationType.grudge:
        return Icons.gavel;
      case OperationType.infatuation:
        return Icons.favorite;
      case OperationType.confession:
        return Icons.person;
      case OperationType.secretIntel:
        return Icons.groups;
      case OperationType.operationScapegoat:
        return Icons.pets;
      case OperationType.sleeperAgent:
        return Icons.hotel;
      case OperationType.secretTip:
        return Icons.tips_and_updates;
      case OperationType.oldPhotographs:
        return Icons.photo_camera;
      case OperationType.danishIntelligence:
        return Icons.cell_tower;
      case OperationType.anonymousTip:
        return Icons.phone;
      case OperationType.defector:
        return Icons.directions_walk;
      case OperationType.deepUndercover:
        return Icons.visibility_off;
      case OperationType.unfortunateEncounter:
        return Icons.people;
      case OperationType.incriminatingEvidence:
        return Icons.description;
      case OperationType.spyTransfer:
        return Icons.swap_horiz;
    }
  }

  Color _getOpColor(OperationType op) {
    if (op.isHiddenAgenda) return AppColors.danger;
    if (op.involvesTeamSwap) return AppColors.warning;
    if (op.isDeepCover) return AppColors.virusRed;
    return AppColors.accent;
  }
}
