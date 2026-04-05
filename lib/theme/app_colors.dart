import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary backgrounds
  static const Color background = Color(0xFF0D0D0D);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color surfaceLight = Color(0xFF2A2A2A);
  static const Color cardBackground = Color(0xFF1E1E1E);

  // Accent
  static const Color accent = Color(0xFF4FC3F7);
  static const Color accentDark = Color(0xFF0288D1);
  static const Color accentSubtle = Color(0xFF1A3A4A);

  // Team colors
  static const Color serviceBlue = Color(0xFF42A5F5);
  static const Color serviceBadge = Color(0xFF1565C0);
  static const Color virusRed = Color(0xFFEF5350);
  static const Color virusBadge = Color(0xFFC62828);

  // Text
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFFBDBDBD);
  static const Color textMuted = Color(0xFF757575);
  static const Color textOnAccent = Color(0xFF0D0D0D);

  // Banners & bars
  static const Color bannerDark = Color(0xFF111111);
  static const Color bannerMedium = Color(0xFF2C2C2C);
  static const Color divider = Color(0xFF333333);

  // Status
  static const Color success = Color(0xFF66BB6A);
  static const Color warning = Color(0xFFFFA726);
  static const Color danger = Color(0xFFEF5350);

  // Fingerprint
  static const Color fingerprintGlow = Color(0x334FC3F7);
  static const Color fingerprintBorder = Color(0xFF4FC3F7);

  // Gradients
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0D0D0D), Color(0xFF1A1A1A)],
  );

  static const LinearGradient serviceGradient = LinearGradient(
    colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
  );

  static const LinearGradient virusGradient = LinearGradient(
    colors: [Color(0xFFC62828), Color(0xFFEF5350)],
  );
}
