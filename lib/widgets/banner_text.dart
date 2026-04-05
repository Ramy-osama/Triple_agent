import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class BannerText extends StatelessWidget {
  final String text;
  final Color? backgroundColor;
  final Color? textColor;

  const BannerText({
    super.key,
    required this.text,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.bannerDark,
      ),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.banner.copyWith(
          color: textColor ?? AppColors.textPrimary,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
