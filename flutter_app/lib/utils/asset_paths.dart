/// Centralized asset path constants for the Flutter app
/// This ensures consistency and makes it easy to update paths

class AssetPaths {
  AssetPaths._();

  // ============== Base Paths ==============
  static const String _imagesPath = 'assets/images';
  static const String _iconsPath = 'assets/icons';
  static const String _fontsPath = 'assets/fonts';

  // ============== Logo Assets ==============
  static const String logo = '$_imagesPath/logo.png';
  static const String logoDark = '$_imagesPath/logo_dark.png';
  static const String logoSmall = '$_imagesPath/logo_small.png';
  static const String smartSignLogo = '$_imagesPath/smart_sign_logo.png';

  // ============== Background Images ==============
  static const String heroBackground = '$_imagesPath/hero_background.png';
  static const String splashBackground = '$_imagesPath/splash_background.png';
  static const String gradientOverlay = '$_imagesPath/gradient_overlay.png';

  // ============== Onboarding Illustrations ==============
  static const String onboarding1 = '$_imagesPath/onboarding_1.png';
  static const String onboarding2 = '$_imagesPath/onboarding_2.png';
  static const String onboarding3 = '$_imagesPath/onboarding_3.png';

  // ============== Feature Illustrations ==============
  static const String vinScanGuide = '$_imagesPath/vin_scan_guide.png';
  static const String documentScanGuide = '$_imagesPath/document_scan_guide.png';
  static const String consultationIllustration = '$_imagesPath/consultation_illustration.png';
  static const String premiumIllustration = '$_imagesPath/premium_illustration.png';

  // ============== Status Illustrations ==============
  static const String successCheck = '$_imagesPath/success_check.png';
  static const String errorIllustration = '$_imagesPath/error_illustration.png';
  static const String emptyState = '$_imagesPath/empty_state.png';
  static const String loadingAnimation = '$_imagesPath/loading_animation.gif';

  // ============== Placeholder Images ==============
  static const String placeholderCar = '$_imagesPath/placeholder_car.png';
  static const String placeholderDocument = '$_imagesPath/placeholder_document.png';
  static const String placeholderUser = '$_imagesPath/placeholder_user.png';
  static const String placeholderAvatar = '$_imagesPath/placeholder_avatar.png';

  // ============== Testimonial Images ==============
  static const String testimonial1 = '$_imagesPath/testimonial_1.png';
  static const String testimonial2 = '$_imagesPath/testimonial_2.png';
  static const String testimonial3 = '$_imagesPath/testimonial_3.png';
  static const String testimonial4 = '$_imagesPath/testimonial_4.png';

  // ============== Navigation Icons (SVG) ==============
  static const String iconHome = '$_iconsPath/home.svg';
  static const String iconHistory = '$_iconsPath/history.svg';
  static const String iconSettings = '$_iconsPath/settings.svg';
  static const String iconProfile = '$_iconsPath/profile.svg';

  // ============== Action Icons (SVG) ==============
  static const String iconScan = '$_iconsPath/scan.svg';
  static const String iconCamera = '$_iconsPath/camera.svg';
  static const String iconUpload = '$_iconsPath/upload.svg';
  static const String iconDocument = '$_iconsPath/document.svg';
  static const String iconCalendar = '$_iconsPath/calendar.svg';
  static const String iconSearch = '$_iconsPath/search.svg';
  static const String iconFilter = '$_iconsPath/filter.svg';

  // ============== Status Icons (SVG) ==============
  static const String iconCheck = '$_iconsPath/check.svg';
  static const String iconCheckCircle = '$_iconsPath/check_circle.svg';
  static const String iconWarning = '$_iconsPath/warning.svg';
  static const String iconError = '$_iconsPath/error.svg';
  static const String iconInfo = '$_iconsPath/info.svg';

  // ============== Feature Icons (SVG) ==============
  static const String iconCar = '$_iconsPath/car.svg';
  static const String iconShield = '$_iconsPath/shield.svg';
  static const String iconStar = '$_iconsPath/star.svg';
  static const String iconCrown = '$_iconsPath/crown.svg';
  static const String iconLock = '$_iconsPath/lock.svg';
  static const String iconDollarSign = '$_iconsPath/dollar_sign.svg';
  static const String iconClock = '$_iconsPath/clock.svg';
  static const String iconUsers = '$_iconsPath/users.svg';
  static const String iconFileText = '$_iconsPath/file_text.svg';

  // ============== Navigation Icons (SVG) ==============
  static const String iconChevronRight = '$_iconsPath/chevron_right.svg';
  static const String iconChevronLeft = '$_iconsPath/chevron_left.svg';
  static const String iconChevronDown = '$_iconsPath/chevron_down.svg';
  static const String iconArrowLeft = '$_iconsPath/arrow_left.svg';
  static const String iconArrowRight = '$_iconsPath/arrow_right.svg';
  static const String iconClose = '$_iconsPath/close.svg';
  static const String iconMenu = '$_iconsPath/menu.svg';

  // ============== Action Icons (SVG) ==============
  static const String iconShare = '$_iconsPath/share.svg';
  static const String iconDownload = '$_iconsPath/download.svg';
  static const String iconEdit = '$_iconsPath/edit.svg';
  static const String iconDelete = '$_iconsPath/delete.svg';
  static const String iconRefresh = '$_iconsPath/refresh.svg';
  static const String iconSave = '$_iconsPath/save.svg';

  // ============== Contact Icons (SVG) ==============
  static const String iconPhone = '$_iconsPath/phone.svg';
  static const String iconEmail = '$_iconsPath/email.svg';
  static const String iconLocation = '$_iconsPath/location.svg';

  // ============== Misc Icons (SVG) ==============
  static const String iconTime = '$_iconsPath/time.svg';
  static const String iconMoney = '$_iconsPath/money.svg';
  static const String iconPercent = '$_iconsPath/percent.svg';
  static const String iconGoogle = '$_iconsPath/google.svg';
  static const String iconApple = '$_iconsPath/apple.svg';

  // ============== Font Files ==============
  static const String fontInterRegular = '$_fontsPath/Inter-Regular.ttf';
  static const String fontInterMedium = '$_fontsPath/Inter-Medium.ttf';
  static const String fontInterSemiBold = '$_fontsPath/Inter-SemiBold.ttf';
  static const String fontInterBold = '$_fontsPath/Inter-Bold.ttf';
}

/// Font family constants
class FontFamilies {
  FontFamilies._();
  
  static const String inter = 'Inter';
  static const String system = '.SF Pro Text';
}

/// Font weight constants matching Inter font
class AppFontWeights {
  AppFontWeights._();
  
  static const int regular = 400;
  static const int medium = 500;
  static const int semiBold = 600;
  static const int bold = 700;
}
