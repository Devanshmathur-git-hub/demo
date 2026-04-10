import 'package:flutter/material.dart';
import '../models/consultation_item.dart';

/// App Screen Enum
enum AppScreen {
  splash,
  auth,
  home,
  vinScan,
  vinResult,
  premiumUpgrade,
  premiumReport,
  consultationBooking,
  consultationConfirmation,
  consultations,
  consultationDetail,
  docUpload,
  docAnalysis,
  history,
  historyDetail,
  settings,
  profile,
  changePassword,
  privacyPolicy,
  termsConditions,
  helpCenter,
  forgotPassword,
}

/// Navigation Provider - Handles all screen navigation
class NavigationProvider extends ChangeNotifier {
  AppScreen _currentScreen = AppScreen.splash;
  final List<AppScreen> _screenHistory = [AppScreen.splash];
  ConsultationItem? _selectedConsultation;

  // Getters
  AppScreen get currentScreen => _currentScreen;
  ConsultationItem? get selectedConsultation => _selectedConsultation;
  List<AppScreen> get screenHistory => List.unmodifiable(_screenHistory);
  bool get canGoBack => _screenHistory.length > 1;

  /// Navigate to a specific screen
  void navigateTo(AppScreen screen) {
    _screenHistory.add(screen);
    _currentScreen = screen;
    notifyListeners();
  }

  /// Go back to previous screen
  void goBack() {
    if (_screenHistory.length > 1) {
      _screenHistory.removeLast();
      _currentScreen = _screenHistory.last;
      notifyListeners();
    }
  }

  /// Navigate to home and clear history
  void navigateToHome() {
    _screenHistory.clear();
    _screenHistory.add(AppScreen.home);
    _currentScreen = AppScreen.home;
    notifyListeners();
  }

  /// Reset to splash screen
  void resetToSplash() {
    _screenHistory.clear();
    _screenHistory.add(AppScreen.splash);
    _currentScreen = AppScreen.splash;
    notifyListeners();
  }

  /// Continue past splash to auth
  void continuePastSplash() {
    navigateTo(AppScreen.auth);
  }

  /// Select a consultation and navigate to detail
  void viewConsultationDetail(ConsultationItem consultation) {
    _selectedConsultation = consultation;
    navigateTo(AppScreen.consultationDetail);
  }

  /// Get bottom nav index for current screen
  int getBottomNavIndex() {
    switch (_currentScreen) {
      case AppScreen.home:
        return 0;
      case AppScreen.history:
      case AppScreen.historyDetail:
        return 1;
      case AppScreen.consultations:
      case AppScreen.consultationDetail:
      case AppScreen.consultationBooking:
      case AppScreen.consultationConfirmation:
        return 2;
      case AppScreen.settings:
      case AppScreen.profile:
      case AppScreen.changePassword:
      case AppScreen.helpCenter:
      case AppScreen.privacyPolicy:
      case AppScreen.termsConditions:
        return 3;
      default:
        return 0;
    }
  }
}
