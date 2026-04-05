import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get _base => GoogleFonts.blackOpsOne();

  // Headlines - stencil/military style
  static TextStyle headline1 = _base.copyWith(
    fontSize: 42,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
    letterSpacing: 2,
  );

  static TextStyle headline2 = _base.copyWith(
    fontSize: 32,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
    letterSpacing: 1.5,
  );

  static TextStyle headline3 = _base.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 1,
  );

  // Body text - clean sans-serif
  static TextStyle get _bodyBase => GoogleFonts.roboto();

  static TextStyle bodyLarge = _bodyBase.copyWith(
    fontSize: 18,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static TextStyle bodyMedium = _bodyBase.copyWith(
    fontSize: 16,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static TextStyle bodySmall = _bodyBase.copyWith(
    fontSize: 14,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  // Labels
  static TextStyle labelLarge = _base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 1.5,
  );

  static TextStyle labelMedium = _bodyBase.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
    letterSpacing: 0.5,
  );

  // Player names
  static TextStyle playerName = _base.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
    letterSpacing: 2,
  );

  // Banner text
  static TextStyle banner = _base.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
    letterSpacing: 1,
  );

  // Button text
  static TextStyle button = _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 1,
  );

  // Timer
  static TextStyle timer = _base.copyWith(
    fontSize: 56,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
  );
}
