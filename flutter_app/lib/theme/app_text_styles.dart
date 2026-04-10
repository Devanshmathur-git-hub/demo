import 'package:flutter/material.dart';
import 'app_colors.dart';

/// SmartSign & SmartBuy Typography System
/// Using Inter font family with consistent sizing
class AppTextStyles {
  AppTextStyles._();

  // ============================================
  // HEADINGS
  // ============================================

  /// H1 - 3rem / 48px
  static const TextStyle h1 = TextStyle(
    fontFamily: 'Inter',
    fontSize: 48,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
    color: AppColors.foreground,
    height: 1.2,
  );

  /// H2 - 2.25rem / 36px
  static const TextStyle h2 = TextStyle(
    fontFamily: 'Inter',
    fontSize: 36,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
    color: AppColors.foreground,
    height: 1.2,
  );

  /// H3 - 1.5rem / 24px
  static const TextStyle h3 = TextStyle(
    fontFamily: 'Inter',
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: AppColors.foreground,
    height: 1.3,
  );

  /// H4 - 1.25rem / 20px
  static const TextStyle h4 = TextStyle(
    fontFamily: 'Inter',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: AppColors.foreground,
    height: 1.3,
  );

  // ============================================
  // BODY TEXT
  // ============================================

  /// Body Large - 1.125rem / 18px
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppColors.foreground,
    height: 1.5,
  );

  /// Body Medium - 1rem / 16px
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.foreground,
    height: 1.5,
  );

  /// Body Small - 0.875rem / 14px
  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.foreground,
    height: 1.5,
  );

  // ============================================
  // LABELS
  // ============================================

  /// Label Large - 14px / Semi-bold
  static const TextStyle labelLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.foreground,
    height: 1.4,
  );

  /// Label Medium - 12px / Medium
  static const TextStyle labelMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.foreground,
    height: 1.4,
  );

  /// Label Small - 10px
  static const TextStyle labelSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.foreground,
    height: 1.4,
  );

  // ============================================
  // BUTTON TEXT
  // ============================================

  /// Button Large
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: AppColors.foreground,
    height: 1.2,
  );

  /// Button Medium
  static const TextStyle buttonMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: AppColors.foreground,
    height: 1.2,
  );

  /// Button Small
  static const TextStyle buttonSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    color: AppColors.foreground,
    height: 1.2,
  );

  // ============================================
  // CAPTION & HELPER
  // ============================================

  /// Caption - 12px muted
  static const TextStyle caption = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.mutedForeground,
    height: 1.4,
  );

  /// Helper Text - 11px muted
  static const TextStyle helper = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.mutedForeground,
    height: 1.4,
  );

  // ============================================
  // SPECIAL STYLES
  // ============================================

  /// Monospace - For VIN codes
  static const TextStyle mono = TextStyle(
    fontFamily: 'monospace',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.5,
    color: AppColors.foreground,
    height: 1.4,
  );

  /// Price Display - Large bold
  static const TextStyle price = TextStyle(
    fontFamily: 'Inter',
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
    height: 1.2,
  );

  /// Badge Text
  static const TextStyle badge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.2,
  );
}
