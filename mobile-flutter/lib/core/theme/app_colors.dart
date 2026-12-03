import 'package:flutter/material.dart';

/// Palette de l'application (mêmes rôles en clair et en sombre).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.primaryTop,
    required this.primaryGlow,
    required this.onPrimary,
    required this.background,
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.surface,
    required this.surfaceVariant,
    required this.text,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.warningLight,
    required this.error,
    required this.errorLight,
    required this.overlay,
    required this.toast,
    required this.onToast,
    required this.glass,
    required this.glassStrong,
    required this.glassBorder,
    required this.shadow,
  });

  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color primaryTop;
  final Color primaryGlow;
  final Color onPrimary;
  final Color background;
  final Color backgroundTop;
  final Color backgroundBottom;
  final Color surface;
  final Color surfaceVariant;
  final Color text;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color warning;
  final Color warningLight;
  final Color error;
  final Color errorLight;
  final Color overlay;
  final Color toast;
  final Color onToast;
  final Color glass;
  final Color glassStrong;
  final Color glassBorder;
  final Color shadow;

  static const light = AppColors(
    primary: Color(0xFF087F5B),
    primaryDark: Color(0xFF065F46),
    primaryLight: Color(0xFFD1FAE5),
    primaryTop: Color(0xFF16A37A),
    primaryGlow: Color(0x73087F5B),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF8FAFC),
    backgroundTop: Color(0xFFEEF7F3),
    backgroundBottom: Color(0xFFF4F6FA),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFF1F5F9),
    text: Color(0xFF111827),
    textSecondary: Color(0xFF6B7280),
    border: Color(0xFFE5E7EB),
    success: Color(0xFF16A34A),
    warning: Color(0xFFF59E0B),
    warningLight: Color(0xFFFEF3C7),
    error: Color(0xFFDC2626),
    errorLight: Color(0xFFFEE2E2),
    overlay: Color(0x99111827),
    toast: Color(0xFF111827),
    onToast: Color(0xFFFFFFFF),
    glass: Color(0xB8FFFFFF),
    glassStrong: Color(0xE0FFFFFF),
    glassBorder: Color(0xE6FFFFFF),
    shadow: Color(0xFF0F2A22),
  );

  static const dark = AppColors(
    primary: Color(0xFF10B981),
    primaryDark: Color(0xFF059669),
    primaryLight: Color(0xFF064E3B),
    primaryTop: Color(0xFF34D399),
    primaryGlow: Color(0x7310B981),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFF0B1220),
    backgroundTop: Color(0xFF0D1B1A),
    backgroundBottom: Color(0xFF0B1220),
    surface: Color(0xFF111827),
    surfaceVariant: Color(0xFF1F2937),
    text: Color(0xFFF9FAFB),
    textSecondary: Color(0xFF9CA3AF),
    border: Color(0xFF1F2937),
    success: Color(0xFF22C55E),
    warning: Color(0xFFFBBF24),
    warningLight: Color(0xFF422006),
    error: Color(0xFFF87171),
    errorLight: Color(0xFF450A0A),
    overlay: Color(0xB3000000),
    toast: Color(0xFFF9FAFB),
    onToast: Color(0xFF111827),
    glass: Color(0x9E111827),
    glassStrong: Color(0xD1111827),
    glassBorder: Color(0x1FFFFFFF),
    shadow: Color(0xFF000000),
  );

  @override
  AppColors copyWith() => this;

  // Pas d'animation entre les thèmes : bascule à mi-parcours.
  @override
  AppColors lerp(AppColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
