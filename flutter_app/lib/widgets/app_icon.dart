import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Icon helper widget that provides consistent icon styling
/// Uses Material Icons (built-in) with styling matching the React/Lucide design
///
/// Usage:
/// ```dart
/// AppIcon(Icons.camera_alt, size: 24, color: AppColors.primary)
/// AppIcon.primary(Icons.home, size: 20)
/// AppIcon.accent(Icons.check_circle)
/// ```
class AppIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? color;

  const AppIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
  });

  /// Primary colored icon
  factory AppIcon.primary(IconData icon, {double size = 24}) {
    return AppIcon(icon, size: size, color: AppColors.primary);
  }

  /// Accent colored icon
  factory AppIcon.accent(IconData icon, {double size = 24}) {
    return AppIcon(icon, size: size, color: AppColors.accent);
  }

  /// Success colored icon
  factory AppIcon.success(IconData icon, {double size = 24}) {
    return AppIcon(icon, size: size, color: AppColors.success);
  }

  /// Destructive/error colored icon
  factory AppIcon.destructive(IconData icon, {double size = 24}) {
    return AppIcon(icon, size: size, color: AppColors.destructive);
  }

  /// Muted colored icon
  factory AppIcon.muted(IconData icon, {double size = 24}) {
    return AppIcon(icon, size: size, color: AppColors.mutedForeground);
  }

  /// Foreground colored icon (for dark backgrounds)
  factory AppIcon.foreground(IconData icon, {double size = 24}) {
    return AppIcon(icon, size: size, color: AppColors.foreground);
  }

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: color ?? AppColors.foreground,
    );
  }
}

/// Commonly used icons matching React mobile design
/// Maps to Material Icons (since Flutter doesn't have Lucide built-in)
class AppIcons {
  AppIcons._();

  // Navigation
  static const IconData home = Icons.home_outlined;
  static const IconData homeFilled = Icons.home;
  static const IconData history = Icons.history;
  static const IconData settings = Icons.settings_outlined;
  static const IconData settingsFilled = Icons.settings;
  static const IconData profile = Icons.person_outline;
  static const IconData profileFilled = Icons.person;

  // Actions
  static const IconData scan = Icons.qr_code_scanner;
  static const IconData camera = Icons.camera_alt_outlined;
  static const IconData cameraFilled = Icons.camera_alt;
  static const IconData upload = Icons.upload_file;
  static const IconData document = Icons.description_outlined;
  static const IconData documentFilled = Icons.description;
  static const IconData calendar = Icons.calendar_today_outlined;
  static const IconData calendarFilled = Icons.calendar_today;
  static const IconData search = Icons.search;
  static const IconData filter = Icons.filter_list;

  // Status
  static const IconData check = Icons.check;
  static const IconData checkCircle = Icons.check_circle;
  static const IconData checkCircleOutline = Icons.check_circle_outline;
  static const IconData warning = Icons.warning_amber_outlined;
  static const IconData warningFilled = Icons.warning;
  static const IconData error = Icons.error_outline;
  static const IconData errorFilled = Icons.error;
  static const IconData info = Icons.info_outline;
  static const IconData infoFilled = Icons.info;

  // Features
  static const IconData car = Icons.directions_car_outlined;
  static const IconData carFilled = Icons.directions_car;
  static const IconData shield = Icons.shield_outlined;
  static const IconData shieldFilled = Icons.shield;
  static const IconData star = Icons.star_outline;
  static const IconData starFilled = Icons.star;
  static const IconData crown = Icons.workspace_premium;
  static const IconData lock = Icons.lock_outline;
  static const IconData lockFilled = Icons.lock;
  static const IconData dollarSign = Icons.attach_money;
  static const IconData clock = Icons.access_time;
  static const IconData clockFilled = Icons.access_time_filled;
  static const IconData users = Icons.people_outline;
  static const IconData usersFilled = Icons.people;
  static const IconData fileText = Icons.article_outlined;
  static const IconData fileTextFilled = Icons.article;

  // Navigation arrows
  static const IconData chevronRight = Icons.chevron_right;
  static const IconData chevronLeft = Icons.chevron_left;
  static const IconData chevronDown = Icons.keyboard_arrow_down;
  static const IconData chevronUp = Icons.keyboard_arrow_up;
  static const IconData arrowLeft = Icons.arrow_back;
  static const IconData arrowRight = Icons.arrow_forward;
  static const IconData close = Icons.close;
  static const IconData menu = Icons.menu;

  // General actions
  static const IconData share = Icons.share_outlined;
  static const IconData download = Icons.download;
  static const IconData edit = Icons.edit_outlined;
  static const IconData editFilled = Icons.edit;
  static const IconData delete = Icons.delete_outline;
  static const IconData deleteFilled = Icons.delete;
  static const IconData refresh = Icons.refresh;
  static const IconData save = Icons.save_outlined;
  static const IconData saveFilled = Icons.save;

  // Contact
  static const IconData phone = Icons.phone_outlined;
  static const IconData phoneFilled = Icons.phone;
  static const IconData email = Icons.email_outlined;
  static const IconData emailFilled = Icons.email;
  static const IconData location = Icons.location_on_outlined;
  static const IconData locationFilled = Icons.location_on;

  // Misc
  static const IconData time = Icons.schedule;
  static const IconData money = Icons.monetization_on_outlined;
  static const IconData moneyFilled = Icons.monetization_on;
  static const IconData percent = Icons.percent;
  static const IconData lightbulb = Icons.lightbulb_outline;
  static const IconData lightbulbFilled = Icons.lightbulb;
  static const IconData trophy = Icons.emoji_events_outlined;
  static const IconData trophyFilled = Icons.emoji_events;
  static const IconData diamond = Icons.diamond_outlined;
  static const IconData diamondFilled = Icons.diamond;
  static const IconData target = Icons.gps_fixed;
  static const IconData visibility = Icons.visibility_outlined;
  static const IconData visibilityOff = Icons.visibility_off_outlined;
}

/// Icon container with background circle (matching React design)
class IconCircle extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final Color? backgroundColor;
  final double size;
  final double iconSize;

  const IconCircle({
    super.key,
    required this.icon,
    this.iconColor,
    this.backgroundColor,
    this.size = 48,
    this.iconSize = 24,
  });

  /// Primary background with white icon
  factory IconCircle.primary(IconData icon,
      {double size = 48, double iconSize = 24}) {
    return IconCircle(
      icon: icon,
      iconColor: AppColors.primaryForeground,
      backgroundColor: AppColors.primary.withOpacity(0.2),
      size: size,
      iconSize: iconSize,
    );
  }

  /// Accent background with dark icon
  factory IconCircle.accent(IconData icon,
      {double size = 48, double iconSize = 24}) {
    return IconCircle(
      icon: icon,
      iconColor: AppColors.accent,
      backgroundColor: AppColors.accent.withOpacity(0.1),
      size: size,
      iconSize: iconSize,
    );
  }

  /// Success background
  factory IconCircle.success(IconData icon,
      {double size = 48, double iconSize = 24}) {
    return IconCircle(
      icon: icon,
      iconColor: AppColors.success,
      backgroundColor: AppColors.success.withOpacity(0.2),
      size: size,
      iconSize: iconSize,
    );
  }

  /// White semi-transparent background (for gradient headers)
  factory IconCircle.white(IconData icon,
      {double size = 48, double iconSize = 24}) {
    return IconCircle(
      icon: icon,
      iconColor: Colors.white,
      backgroundColor: Colors.white.withOpacity(0.2),
      size: size,
      iconSize: iconSize,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.muted.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: iconColor ?? AppColors.foreground,
      ),
    );
  }
}
