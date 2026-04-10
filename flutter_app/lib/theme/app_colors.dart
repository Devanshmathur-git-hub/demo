import 'package:flutter/material.dart';

/// SmartSign & SmartBuy Color System
/// Dark theme with light purple and green accents
/// All colors derived from HSL values in the React design system
class AppColors {
  AppColors._();

  // ============================================
  // CORE BRAND COLORS
  // ============================================

  /// Background: HSL(220, 8%, 15%)
  static const Color background = Color(0xFF252830);

  /// Foreground: HSL(0, 0%, 95%)
  static const Color foreground = Color(0xFFF2F2F2);

  // ============================================
  // CARD & SURFACE COLORS
  // ============================================

  /// Card: HSL(220, 10%, 18%)
  static const Color card = Color(0xFF2A2E38);

  /// Card Foreground: HSL(0, 0%, 95%)
  static const Color cardForeground = Color(0xFFF2F2F2);

  // ============================================
  // PRIMARY - Light Purple
  // ============================================

  /// Primary: HSL(285, 100%, 75%)
  static const Color primary = Color(0xFFDA80FF);

  /// Primary Foreground: HSL(220, 8%, 15%)
  static const Color primaryForeground = Color(0xFF252830);

  /// Primary Hover: HSL(285, 100%, 70%)
  static const Color primaryHover = Color(0xFFD066FF);

  // ============================================
  // SECONDARY - Darker Grey
  // ============================================

  /// Secondary: HSL(220, 12%, 22%)
  static const Color secondary = Color(0xFF31363F);

  /// Secondary Foreground: HSL(0, 0%, 95%)
  static const Color secondaryForeground = Color(0xFFF2F2F2);

  // ============================================
  // ACCENT - Light Green (CTAs)
  // ============================================

  /// Accent: HSL(142, 70%, 65%)
  static const Color accent = Color(0xFF6DD5A0);

  /// Accent Foreground: HSL(220, 8%, 15%)
  static const Color accentForeground = Color(0xFF252830);

  /// Accent Hover: HSL(142, 70%, 60%)
  static const Color accentHover = Color(0xFF5ACC94);

  // ============================================
  // SUCCESS - Same as Accent Green
  // ============================================

  /// Success: HSL(142, 70%, 65%)
  static const Color success = Color(0xFF6DD5A0);

  /// Success Foreground: HSL(220, 8%, 15%)
  static const Color successForeground = Color(0xFF252830);

  // ============================================
  // MUTED - Subtle Elements
  // ============================================

  /// Muted: HSL(220, 15%, 25%)
  static const Color muted = Color(0xFF363C47);

  /// Muted Foreground: HSL(215, 16%, 65%)
  static const Color mutedForeground = Color(0xFF9CA3B0);

  // ============================================
  // DESTRUCTIVE - Errors
  // ============================================

  /// Destructive: HSL(0, 84%, 60%)
  static const Color destructive = Color(0xFFEF4444);

  /// Destructive Foreground: HSL(210, 40%, 98%)
  static const Color destructiveForeground = Color(0xFFF8FAFC);

  // ============================================
  // WARNING
  // ============================================

  /// Warning: HSL(38, 92%, 50%)
  static const Color warning = Color(0xFFF59E0B);

  /// Warning Foreground
  static const Color warningForeground = Color(0xFF252830);

  // ============================================
  // BORDER & INPUT
  // ============================================

  /// Border: HSL(220, 15%, 30%)
  static const Color border = Color(0xFF3F4654);

  /// Input: HSL(220, 15%, 25%)
  static const Color input = Color(0xFF363C47);

  /// Input Focus: HSL(285, 100%, 75%)
  static const Color inputFocus = Color(0xFFDA80FF);

  /// Ring: HSL(285, 100%, 75%)
  static const Color ring = Color(0xFFDA80FF);

  // ============================================
  // GRADIENTS
  // ============================================

  /// Primary Gradient
  static const LinearGradient gradientPrimary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryHover],
  );

  /// Accent Gradient
  static const LinearGradient gradientAccent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, accentHover],
  );

  /// Hero Background Gradient
  static const LinearGradient gradientHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF252830), // background
      Color(0xFF2A2E38), // card
      Color(0xFF2F3440), // slightly lighter
    ],
  );

  /// Card Gradient
  static const LinearGradient gradientCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2A2E38),
      Color(0xFF2F3440),
    ],
  );

  // ============================================
  // SHADOWS
  // ============================================

  /// Small Shadow
  static List<BoxShadow> get shadowSm => [
        BoxShadow(
          color: primary.withOpacity(0.05),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ];

  /// Medium Shadow
  static List<BoxShadow> get shadowMd => [
        BoxShadow(
          color: primary.withOpacity(0.1),
          blurRadius: 6,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: primary.withOpacity(0.06),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];

  /// Large Shadow
  static List<BoxShadow> get shadowLg => [
        BoxShadow(
          color: primary.withOpacity(0.1),
          blurRadius: 15,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: primary.withOpacity(0.05),
          blurRadius: 6,
          offset: const Offset(0, 4),
        ),
      ];

  /// Glow Shadow (for accent buttons)
  static List<BoxShadow> get shadowGlow => [
        BoxShadow(
          color: accent.withOpacity(0.4),
          blurRadius: 20,
          spreadRadius: 0,
        ),
      ];

  // ============================================
  // CONVENIENCE ALIASES
  // (used across screens for readability)
  // ============================================

  /// Surface = Card color (used for dialog backgrounds, cards)
  static const Color surface = card; // HSL(220, 10%, 18%) → #2A2E38

  /// Surface Light = Muted (used for inner containers, input backgrounds)
  static const Color surfaceLight = muted; // HSL(220, 15%, 25%) → #363C47

  /// Text Primary = Foreground
  static const Color textPrimary = foreground; // HSL(0, 0%, 95%) → #F2F2F2

  /// Text Secondary = Muted Foreground
  static const Color textSecondary =
      mutedForeground; // HSL(215, 16%, 65%) → #9CA3B0

  /// Error = Destructive (for cancel buttons, error states)
  static const Color error = destructive; // HSL(0, 84%, 60%) → #EF4444

  /// Success Hover: HSL(142, 70%, 55%)
  static const Color successHover = Color(0xFF5ACC94);

  // ============================================
  // HELPER METHODS
  // ============================================

  /// Get color with opacity
  static Color withOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }

  /// Create overlay color for buttons/cards on hover
  static Color overlay(Color base, {double opacity = 0.1}) {
    return Color.lerp(base, Colors.white, opacity) ?? base;
  }
}
