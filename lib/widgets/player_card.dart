import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class PlayerCard extends StatelessWidget {
  final String name;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool isSelected;
  final bool isHighlighted;
  final Widget? trailing;

  const PlayerCard({
    super.key,
    required this.name,
    this.onTap,
    this.onDelete,
    this.isSelected = false,
    this.isHighlighted = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppColors.accentSubtle
                  : isHighlighted
                  ? AppColors.surfaceLight
                  : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                isSelected
                    ? AppColors.accent
                    : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                name.toUpperCase(),
                style: AppTextStyles.labelLarge.copyWith(
                  color:
                      isSelected ? AppColors.accent : AppColors.textPrimary,
                ),
              ),
            ),
            if (trailing != null) trailing!,  // ignore: use_null_aware_elements
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.textMuted),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ),
      ),
    );
  }
}
