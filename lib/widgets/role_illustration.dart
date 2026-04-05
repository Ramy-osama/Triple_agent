import 'package:flutter/material.dart';
import '../models/role.dart';
import '../models/team.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class RoleIllustration extends StatelessWidget {
  final AgentRole role;
  final Team team;
  final double size;

  const RoleIllustration({
    super.key,
    required this.role,
    required this.team,
    this.size = 140,
  });

  @override
  Widget build(BuildContext context) {
    if (role == AgentRole.normal) {
      return _buildNormalAgent();
    }
    final config = _configForRole();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  config.glowColor.withValues(alpha: 0.25),
                  config.glowColor.withValues(alpha: 0.05),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),
          Container(
            width: size * 0.78,
            height: size * 0.78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface,
              border: Border.all(color: config.borderColor, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: config.glowColor.withValues(alpha: 0.3),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(config.icon, size: size * 0.28, color: config.iconColor),
                const SizedBox(height: 6),
                Text(
                  config.label,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: config.iconColor,
                    fontSize: size * 0.065,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (config.badge != null)
            Positioned(
              top: size * 0.04,
              right: size * 0.04,
              child: Container(
                width: size * 0.24,
                height: size * 0.24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: config.badgeColor ?? AppColors.warning,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: Icon(
                  config.badge,
                  size: size * 0.12,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNormalAgent() {
    final isService = team == Team.service;
    final color = isService ? AppColors.serviceBlue : AppColors.virusRed;
    return Container(
      width: size * 0.78,
      height: size * 0.78,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surface,
        border: Border.all(color: color.withValues(alpha: 0.4), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isService ? Icons.shield : Icons.bug_report,
            size: size * 0.3,
            color: color,
          ),
          const SizedBox(height: 4),
          Text(
            'AGENT',
            style: AppTextStyles.labelMedium.copyWith(
              color: color,
              fontSize: size * 0.07,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  _RoleConfig _configForRole() {
    switch (role) {
      case AgentRole.tripleAgent:
        return _RoleConfig(
          icon: Icons.psychology_alt,
          label: 'TRIPLE\nAGENT',
          iconColor: const Color(0xFFCE93D8),
          borderColor: const Color(0xFFCE93D8),
          glowColor: const Color(0xFF9C27B0),
          badge: Icons.swap_horiz,
          badgeColor: const Color(0xFF9C27B0),
        );
      case AgentRole.rogueAgent:
        return _RoleConfig(
          icon: Icons.nights_stay,
          label: 'ROGUE\nAGENT',
          iconColor: const Color(0xFF80CBC4),
          borderColor: const Color(0xFF80CBC4),
          glowColor: const Color(0xFF009688),
          badge: Icons.visibility_off,
          badgeColor: const Color(0xFF00695C),
        );
      case AgentRole.deepCoverAgent:
        return _RoleConfig(
          icon: Icons.masks,
          label: 'DEEP\nCOVER',
          iconColor: const Color(0xFFFFCC80),
          borderColor: const Color(0xFFFFCC80),
          glowColor: const Color(0xFFFF9800),
          badge: Icons.security,
          badgeColor: const Color(0xFFE65100),
        );
      case AgentRole.suspiciousAgent:
        return _RoleConfig(
          icon: Icons.help_outline,
          label: 'SUSPICIOUS\nAGENT',
          iconColor: const Color(0xFFFFAB91),
          borderColor: const Color(0xFFFFAB91),
          glowColor: const Color(0xFFFF5722),
          badge: Icons.question_mark,
          badgeColor: const Color(0xFFBF360C),
        );
      case AgentRole.serviceLoyalist:
        return _RoleConfig(
          icon: Icons.military_tech,
          label: 'SERVICE\nLOYALIST',
          iconColor: AppColors.serviceBlue,
          borderColor: AppColors.serviceBlue,
          glowColor: const Color(0xFF1565C0),
          badge: Icons.lock,
          badgeColor: const Color(0xFF0D47A1),
        );
      case AgentRole.virusLoyalist:
        return _RoleConfig(
          icon: Icons.military_tech,
          label: 'VIRUS\nLOYALIST',
          iconColor: AppColors.virusRed,
          borderColor: AppColors.virusRed,
          glowColor: const Color(0xFFC62828),
          badge: Icons.lock,
          badgeColor: const Color(0xFFB71C1C),
        );
      case AgentRole.normal:
        return _RoleConfig(
          icon: Icons.person,
          label: 'AGENT',
          iconColor: AppColors.textSecondary,
          borderColor: AppColors.textMuted,
          glowColor: AppColors.textMuted,
        );
    }
  }
}

class _RoleConfig {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color borderColor;
  final Color glowColor;
  final IconData? badge;
  final Color? badgeColor;

  const _RoleConfig({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.borderColor,
    required this.glowColor,
    this.badge,
    this.badgeColor,
  });
}

class RoleCard extends StatelessWidget {
  final AgentRole role;
  final bool enabled;
  final ValueChanged<bool> onToggle;

  const RoleCard({
    super.key,
    required this.role,
    required this.enabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final config = _configForRole(role);
    return GestureDetector(
      onTap: () => onToggle(!enabled),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: enabled
              ? config.color.withValues(alpha: 0.12)
              : AppColors.surface.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: enabled
                ? config.color.withValues(alpha: 0.5)
                : AppColors.textMuted.withValues(alpha: 0.15),
            width: enabled ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: enabled
                    ? config.color.withValues(alpha: 0.2)
                    : AppColors.surfaceLight,
              ),
              child: Icon(
                config.icon,
                color: enabled ? config.color : AppColors.textMuted,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    role.displayName.toUpperCase(),
                    style: AppTextStyles.labelMedium.copyWith(
                      color: enabled ? config.color : AppColors.textMuted,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _shortDescription(role),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: enabled
                          ? AppColors.textSecondary
                          : AppColors.textMuted.withValues(alpha: 0.6),
                      fontSize: 11,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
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

  static _SimpleConfig _configForRole(AgentRole role) {
    switch (role) {
      case AgentRole.tripleAgent:
        return const _SimpleConfig(Icons.psychology_alt, Color(0xFFCE93D8));
      case AgentRole.rogueAgent:
        return const _SimpleConfig(Icons.nights_stay, Color(0xFF80CBC4));
      case AgentRole.deepCoverAgent:
        return const _SimpleConfig(Icons.masks, Color(0xFFFFCC80));
      case AgentRole.suspiciousAgent:
        return const _SimpleConfig(Icons.help_outline, Color(0xFFFFAB91));
      case AgentRole.serviceLoyalist:
        return _SimpleConfig(Icons.military_tech, AppColors.serviceBlue);
      case AgentRole.virusLoyalist:
        return _SimpleConfig(Icons.military_tech, AppColors.virusRed);
      case AgentRole.normal:
        return _SimpleConfig(Icons.person, AppColors.textMuted);
    }
  }

  static String _shortDescription(AgentRole role) {
    switch (role) {
      case AgentRole.tripleAgent:
        return 'Appears VIRUS to VIRUS, secretly Service';
      case AgentRole.rogueAgent:
        return 'Hidden from other VIRUS agents';
      case AgentRole.deepCoverAgent:
        return 'Appears as Service when checked';
      case AgentRole.suspiciousAgent:
        return 'Harder to determine true allegiance';
      case AgentRole.serviceLoyalist:
        return 'Cannot be swapped from Service';
      case AgentRole.virusLoyalist:
        return 'Cannot be swapped from VIRUS';
      case AgentRole.normal:
        return 'Standard agent';
    }
  }
}

class _SimpleConfig {
  final IconData icon;
  final Color color;
  const _SimpleConfig(this.icon, this.color);
}
