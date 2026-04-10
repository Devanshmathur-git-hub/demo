import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'providers/app_state.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/vin_scan_screen.dart';
import 'screens/vin_result_screen.dart';
import 'screens/premium_upgrade_screen.dart';
import 'screens/premium_report_screen.dart';
import 'screens/consultation_booking_screen.dart';
import 'screens/consultation_confirmation_screen.dart';
import 'screens/consultations_screen.dart';
import 'screens/consultation_detail_screen.dart';
import 'screens/document_upload_screen.dart';
import 'screens/document_analysis_screen.dart';
import 'screens/history_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/change_password_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/terms_conditions_screen.dart';
import 'screens/help_center_screen.dart';
import 'models/consultation_item.dart';
import 'widgets/main_bottom_nav.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set system UI overlay style for dark theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF252830),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const SmartSignApp());
}

class SmartSignApp extends StatelessWidget {
  const SmartSignApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'Dealyn',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AppNavigator(),
      ),
    );
  }
}

class AppNavigator extends StatelessWidget {
  const AppNavigator({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return Navigator(
          pages: [
            // Splash Screen
            if (appState.currentScreen == AppScreen.splash)
              const MaterialPage(child: SplashScreen()),
            
            // Auth Screen
            if (appState.currentScreen == AppScreen.auth)
              const MaterialPage(child: AuthScreen()),

            // Forgot Password
            if (appState.currentScreen == AppScreen.forgotPassword)
              MaterialPage(
                child: ForgotPasswordScreen(
                  onBack: () => appState.goBack(),
                ),
              ),
            
            // Home Screen with Bottom Navigation
            if (appState.isLoggedIn && 
                [AppScreen.home, AppScreen.history, AppScreen.consultations, AppScreen.settings]
                    .contains(appState.currentScreen))
              MaterialPage(
                child: MainShell(
                  currentIndex: _getBottomNavIndex(appState.currentScreen),
                  child: _getMainScreen(appState.currentScreen, appState),
                ),
              ),
            
            // VIN Scan Flow
            if (appState.currentScreen == AppScreen.vinScan)
              const MaterialPage(child: VinScanScreen()),
            
            if (appState.currentScreen == AppScreen.vinResult)
              const MaterialPage(child: VinResultScreen()),
            
            if (appState.currentScreen == AppScreen.premiumUpgrade)
              const MaterialPage(child: PremiumUpgradeScreen()),
            
            if (appState.currentScreen == AppScreen.premiumReport)
              const MaterialPage(child: PremiumReportScreen()),
            
            // Consultation Flow
            if (appState.currentScreen == AppScreen.consultationBooking)
              const MaterialPage(child: ConsultationBookingScreen()),
            
            if (appState.currentScreen == AppScreen.consultationConfirmation)
              const MaterialPage(child: ConsultationConfirmationScreen()),
            
            if (appState.currentScreen == AppScreen.consultationDetail)
              MaterialPage(
                child: ConsultationDetailScreen(
                  onBack: () => appState.navigateTo(AppScreen.consultations),
                  consultation: appState.selectedConsultation ??
                      const ConsultationItem(
                        id: '',
                        date: '',
                        time: '',
                        expertName: '',
                        expertTitle: '',
                        vehicleName: '',
                        vin: '',
                        status: '',
                        isPaid: false,
                      ),
                ),
              ),
            
            // Document Flow
            if (appState.currentScreen == AppScreen.docUpload)
              const MaterialPage(child: DocumentUploadScreen()),
            
            if (appState.currentScreen == AppScreen.docAnalysis)
              const MaterialPage(child: DocumentAnalysisScreen()),
            
            // Profile
            if (appState.currentScreen == AppScreen.profile)
              const MaterialPage(child: ProfileScreen()),

            // Change Password
            if (appState.currentScreen == AppScreen.changePassword)
              const MaterialPage(child: ChangePasswordScreen()),
            
            // Privacy Policy
            if (appState.currentScreen == AppScreen.privacyPolicy)
              MaterialPage(
                child: PrivacyPolicyScreen(
                  onBack: () => appState.navigateTo(AppScreen.settings),
                ),
              ),
            
            // Terms & Conditions
            if (appState.currentScreen == AppScreen.termsConditions)
              MaterialPage(
                child: TermsConditionsScreen(
                  onBack: () => appState.navigateTo(AppScreen.settings),
                ),
              ),
            
            // Help Center
            if (appState.currentScreen == AppScreen.helpCenter)
              MaterialPage(
                child: HelpCenterScreen(
                  onBack: () => appState.navigateTo(AppScreen.settings),
                ),
              ),
          ],
          onDidRemovePage: (page) {
            // Keep AppState history in sync with Navigator stack.
            appState.goBack();
          },
          onPopPage: (route, result) => route.didPop(result),
        );
      },
    );
  }

  int _getBottomNavIndex(AppScreen screen) {
    switch (screen) {
      case AppScreen.home:
        return 0;
      case AppScreen.history:
        return 1;
      case AppScreen.consultations:
        return 2;
      case AppScreen.settings:
        return 3;
      default:
        return 0;
    }
  }

  Widget _getMainScreen(AppScreen screen, AppState appState) {
    switch (screen) {
      case AppScreen.home:
        return const HomeScreen();
      case AppScreen.history:
        return const HistoryScreen();
      case AppScreen.consultations:
        return ConsultationsScreen(
          onViewDetail: (consultation) {
            appState.setSelectedConsultation(consultation);
            appState.navigateTo(AppScreen.consultationDetail);
          },
          onBookNew: () => appState.navigateTo(AppScreen.consultationBooking),
        );
      case AppScreen.settings:
        return const SettingsScreen();
      default:
        return const HomeScreen();
    }
  }
}

class MainShell extends StatelessWidget {
  final int currentIndex;
  final Widget child;

  const MainShell({
    super.key,
    required this.currentIndex,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: MainBottomNav(currentIndex: currentIndex),
    );
  }
}
