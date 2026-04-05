import 'package:flutter/material.dart';
import '../models/team.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class TeamBadge extends StatelessWidget {
  final Team team;
  final double size;

  const TeamBadge({super.key, required this.team, this.size = 120});

  @override
  Widget build(BuildContext context) {
    final isService = team == Team.service;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isService ? AppColors.serviceGradient : AppColors.virusGradient,
        boxShadow: [
          BoxShadow(
            color: (isService ? AppColors.serviceBlue : AppColors.virusRed)
                .withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isService ? Icons.visibility : Icons.bug_report,
            color: Colors.white,
            size: size * 0.35,
          ),
          const SizedBox(height: 4),
          Text(
            isService ? 'SERVICE' : 'VIRUS',
            style: AppTextStyles.labelMedium.copyWith(
              color: Colors.white,
              fontSize: size * 0.11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
