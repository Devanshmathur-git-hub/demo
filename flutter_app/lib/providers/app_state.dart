import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'navigation_provider.dart' show AppScreen;
import '../services/auth_service.dart';
import '../services/vin_scan_service.dart';
import '../services/user_service.dart';
import '../services/help_service.dart';
import '../services/consultation_service.dart';
import '../models/consultation_item.dart';

export 'navigation_provider.dart' show AppScreen;

/// VIN Data Model
class VinData {
  final String vin;
  final double dealerPrice;
  final VehicleInfo vehicle;
  final double marketPrice;
  final String smartTip;
  final Map<String, dynamic> raw;

  VinData({
    required this.vin,
    required this.dealerPrice,
    required this.vehicle,
    required this.marketPrice,
    required this.smartTip,
    this.raw = const <String, dynamic>{},
  });
}

/// Vehicle Info Model
class VehicleInfo {
  final String year;
  final String make;
  final String model;
  final String trim;

  VehicleInfo({
    required this.year,
    required this.make,
    required this.model,
    required this.trim,
  });

  String get fullName => '$year $make $model $trim';
}

/// Document Analysis Data Model
class AnalysisData {
  final String documentName;
  final List<Fee> fees;
  final double totalSavings;

  AnalysisData({
    required this.documentName,
    required this.fees,
    required this.totalSavings,
  });
}

/// Fee Model
class Fee {
  final String name;
  final double amount;
  final String type; // 'required', 'negotiable', 'excessive'
  final bool isNegotiable;
  final String tip;

  Fee({
    required this.name,
    required this.amount,
    required this.type,
    required this.isNegotiable,
    required this.tip,
  });
}

/// User Profile Model
class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String location;
  final String avatarUrl;
  final String status;
  final DateTime? joinedAt;
  final int avgSavings;
  final int carsAnalyzed;
  final int analysesDone;
  final int totalSaved;

  UserProfile({
    required this.name,
    required this.email,
    this.phone = '',
    this.location = '',
    this.avatarUrl = '',
    this.status = '',
    this.joinedAt,
    this.avgSavings = 0,
    this.carsAnalyzed = 0,
    this.analysesDone = 0,
    this.totalSaved = 0,
  });
}

/// Main App State Provider
class AppState extends ChangeNotifier {
  AppState({
    AuthService? authService,
    VinScanService? vinScanService,
    UserService? userService,
    HelpService? helpService,
    ConsultationService? consultationService,
  })  : _authService = authService ?? AuthService(),
        _vinScanService = vinScanService ?? VinScanService(),
        _userService = userService ?? UserService(),
        _helpService = helpService ?? HelpService(),
        _consultationService = consultationService ?? ConsultationService() {
    _restoreSession();
    // Request native permissions on first launch (after install).
    Future.microtask(_requestPermissionsOnFirstLaunch);
  }

  final AuthService _authService;
  final VinScanService _vinScanService;
  final UserService _userService;
  final HelpService _helpService;
  final ConsultationService _consultationService;

  // Navigation State
  AppScreen _currentScreen = AppScreen.splash;
  final List<AppScreen> _screenHistory = [AppScreen.splash];

  // Auth State
  bool _isLoggedIn = false;
  UserProfile? _user;
  String? _token;
  String? _userId;
  bool _authLoading = false;
  String? _authError;
  bool _profileLoading = false;
  String? _profileError;

  // Data State
  VinData? _vinData;
  AnalysisData? _analysisData;
  ConsultationItem? _selectedConsultation;
  List<ConsultationItem> _upcomingConsultations = const [];
  List<ConsultationItem> _pastConsultations = const [];
  bool _consultationsLoading = false;
  String? _consultationsError;
  List<VinScanRecord> _vinScans = const [];
  bool _vinScansLoading = false;
  String? _vinScansError;
  String? _vinScanCreateError;

  // Getters
  AppScreen get currentScreen => _currentScreen;
  bool get isLoggedIn => _isLoggedIn;
  UserProfile? get user => _user;
  String? get token => _token;
  String? get userId => _userId;
  bool get isAuthLoading => _authLoading;
  String? get authError => _authError;
  bool get profileLoading => _profileLoading;
  String? get profileError => _profileError;
  VinData? get vinData => _vinData;
  AnalysisData? get analysisData => _analysisData;
  ConsultationItem? get selectedConsultation => _selectedConsultation;
  List<ConsultationItem> get upcomingConsultations => _upcomingConsultations;
  List<ConsultationItem> get pastConsultations => _pastConsultations;
  bool get consultationsLoading => _consultationsLoading;
  String? get consultationsError => _consultationsError;
  List<VinScanRecord> get vinScans => _vinScans;
  bool get vinScansLoading => _vinScansLoading;
  String? get vinScansError => _vinScansError;
  String? get vinScanCreateError => _vinScanCreateError;

  // Navigation Methods
  void navigateTo(AppScreen screen) {
    _screenHistory.add(screen);
    _currentScreen = screen;
    notifyListeners();
  }

  void goBack() {
    if (_screenHistory.length > 1) {
      _screenHistory.removeLast();
      _currentScreen = _screenHistory.last;
      notifyListeners();
    }
  }

  void navigateToHome() {
    _screenHistory.clear();
    _screenHistory.add(AppScreen.home);
    _currentScreen = AppScreen.home;
    notifyListeners();
  }

  // Auth Methods
  static const _kPermissionsRequested = 'permissions_requested_once';
  static const _kAvatarUrlPref = 'auth_user_avatar_url';

  Future<bool> _requestRequiredPermissions() async {
    // Request in the exact order requested.
    final camera = await Permission.camera.request();
    if (!camera.isGranted) return false;

    // Storage/media: request both modern media + legacy storage (permission_handler maps per-API).
    final storage = await Permission.storage.request();
    final photos = await Permission.photos.request();
    if (!(storage.isGranted || photos.isGranted)) return false;

    final location = await Permission.locationWhenInUse.request();
    if (!location.isGranted) return false;

    final contacts = await Permission.contacts.request();
    if (!contacts.isGranted) return false;

    return true;
  }

  Future<void> _requestPermissionsOnFirstLaunch() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final alreadyRequested = prefs.getBool(_kPermissionsRequested) ?? false;
      if (alreadyRequested) return;

      // Mark as requested before showing dialogs to avoid loops on restart.
      await prefs.setBool(_kPermissionsRequested, true);

      final ok = await _requestRequiredPermissions();
      if (!ok) {
        _authError =
            'Please allow camera, storage, location, and contacts permissions.';
        notifyListeners();
      }
    } catch (_) {
      // ignore permission bootstrapping errors
    }
  }

  Future<void> requestPermissionsNow() async {
    await _requestRequiredPermissions();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _authLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final res = await _authService.login(email: email, password: password);
      _isLoggedIn = true;
      _token = res.token;
      _userId = res.id;
      _user = UserProfile(name: email.split('@').first, email: res.email);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', res.token);
      await prefs.setString('auth_user_id', res.id);
      await prefs.setString('auth_user_name', _user!.name);
      await prefs.setString('auth_user_email', res.email);

      _authLoading = false;
      notifyListeners();
      navigateToHome();
      // best-effort profile fetch
      Future.microtask(loadMyProfile);
      // Trigger native permission dialogs (no extra screen).
      Future.microtask(() async {
        final ok = await _requestRequiredPermissions();
        if (!ok) {
          _authError =
              'Please allow camera, storage, location, and contacts permissions.';
          notifyListeners();
        }
      });
      return true;
    } catch (e) {
      _authLoading = false;
      _authError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _authLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final res = await _authService.register(
          name: name, email: email, password: password);
      _isLoggedIn = true;
      _token = res.token;
      _userId = res.id;
      _user = UserProfile(name: res.fullName, email: res.email);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', res.token);
      await prefs.setString('auth_user_id', res.id);
      await prefs.setString('auth_user_name', res.fullName);
      await prefs.setString('auth_user_email', res.email);

      _authLoading = false;
      notifyListeners();
      navigateToHome();
      Future.microtask(loadMyProfile);
      Future.microtask(() async {
        final ok = await _requestRequiredPermissions();
        if (!ok) {
          _authError =
              'Please allow camera, storage, location, and contacts permissions.';
          notifyListeners();
        }
      });
      return true;
    } catch (e) {
      _authLoading = false;
      _authError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<ForgotPasswordResponse?> forgotPassword(
      {required String email}) async {
    _authLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final res = await _authService.forgotPassword(email: email);
      _authLoading = false;
      notifyListeners();
      return res;
    } catch (e) {
      _authLoading = false;
      _authError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  void logout() {
    _isLoggedIn = false;
    _user = null;
    _token = null;
    _userId = null;
    _authError = null;
    _screenHistory.clear();
    _screenHistory.add(AppScreen.splash);
    _currentScreen = AppScreen.splash;
    SharedPreferences.getInstance().then((p) {
      p.remove('auth_token');
      p.remove('auth_user_id');
      p.remove('auth_user_name');
      p.remove('auth_user_email');
      p.remove(_kAvatarUrlPref);
    });
    notifyListeners();
  }

  /// Clears session and shows the login (auth) screen — e.g. after account deletion.
  void logoutToLogin() {
    _isLoggedIn = false;
    _user = null;
    _token = null;
    _userId = null;
    _authError = null;
    _screenHistory.clear();
    _screenHistory.add(AppScreen.auth);
    _currentScreen = AppScreen.auth;
    SharedPreferences.getInstance().then((p) {
      p.remove('auth_token');
      p.remove('auth_user_id');
      p.remove('auth_user_name');
      p.remove('auth_user_email');
      p.remove(_kAvatarUrlPref);
    });
    notifyListeners();
  }

  Future<void> _restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      final id = prefs.getString('auth_user_id');
      final name = prefs.getString('auth_user_name');
      final email = prefs.getString('auth_user_email');
      final avatarUrl = prefs.getString(_kAvatarUrlPref) ?? '';

      if (token != null &&
          token.isNotEmpty &&
          email != null &&
          email.isNotEmpty) {
        _token = token;
        _userId = id;
        _user = UserProfile(
          name: name ?? 'User',
          email: email,
          avatarUrl: avatarUrl,
        );
        _isLoggedIn = true;
        _currentScreen = AppScreen.home;
        _screenHistory
          ..clear()
          ..add(AppScreen.home);
        notifyListeners();
        Future.microtask(loadMyProfile);
        // Also request permissions if user restored into the app.
        Future.microtask(() async {
          final ok = await _requestRequiredPermissions();
          if (!ok) {
            _authError =
                'Please allow camera, storage, location, and contacts permissions.';
            notifyListeners();
          }
        });
      }
    } catch (_) {
      // ignore restore issues
    }
  }

  Future<bool> loadMyProfile() async {
    final t = _token;
    if (t == null || t.isEmpty) return false;

    _profileLoading = true;
    _profileError = null;
    notifyListeners();

    try {
      final me = await _userService.getMe(bearerToken: t);
      _userId = me.id;
      final prevAvatar = _user?.avatarUrl ?? '';
      final effectiveAvatar =
          me.avatarUrl.trim().isNotEmpty ? me.avatarUrl.trim() : prevAvatar;
      _user = UserProfile(
        name: me.fullName,
        email: me.email,
        phone: me.phone,
        location: me.location,
        status: me.status,
        avatarUrl: effectiveAvatar,
        joinedAt: me.joinedAt,
        avgSavings: me.avgSavings,
        carsAnalyzed: me.carsAnalyzed,
        analysesDone: me.analysesDone,
        totalSaved: me.totalSaved,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_user_id', me.id);
      await prefs.setString('auth_user_name', me.fullName);
      await prefs.setString('auth_user_email', me.email);
      await prefs.setString(_kAvatarUrlPref, effectiveAvatar);

      _profileLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _profileLoading = false;
      _profileError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateMyProfile({
    required String fullName,
    required String phone,
    required String location,
  }) async {
    final t = _token;
    if (t == null || t.isEmpty) return false;

    _profileLoading = true;
    _profileError = null;
    notifyListeners();

    try {
      final me = await _userService.updateMe(
        bearerToken: t,
        fullName: fullName,
        phone: phone,
        location: location,
      );

      _userId = me.id;
      final prev = _user;
      _user = UserProfile(
        name: me.fullName,
        email: me.email,
        phone: me.phone,
        location: me.location,
        status: me.status,
        joinedAt: me.joinedAt ?? prev?.joinedAt,
        avgSavings:
            me.avgSavings != 0 ? me.avgSavings : (prev?.avgSavings ?? 0),
        carsAnalyzed:
            me.carsAnalyzed != 0 ? me.carsAnalyzed : (prev?.carsAnalyzed ?? 0),
        analysesDone:
            me.analysesDone != 0 ? me.analysesDone : (prev?.analysesDone ?? 0),
        totalSaved:
            me.totalSaved != 0 ? me.totalSaved : (prev?.totalSaved ?? 0),
        avatarUrl: (prev?.avatarUrl ?? ''),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_user_id', me.id);
      await prefs.setString('auth_user_name', me.fullName);
      await prefs.setString('auth_user_email', me.email);
      // Keep whatever avatar is currently set.
      await prefs.setString(_kAvatarUrlPref, _user?.avatarUrl ?? '');

      _profileLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _profileLoading = false;
      _profileError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<String?> changeMyPassword({
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    final t = _token;
    if (t == null || t.isEmpty) return null;

    try {
      return await _userService.changePassword(
        bearerToken: t,
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmNewPassword: confirmNewPassword,
      );
    } catch (e) {
      _authError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<String?> uploadMyProfileImage({required String filePath}) async {
    final t = _token;
    if (t == null || t.isEmpty) {
      _authError = 'Please sign in again.';
      _profileError = _authError;
      notifyListeners();
      return null;
    }

    _profileLoading = true;
    _profileError = null;
    notifyListeners();

    try {
      final url = await _userService.uploadProfileImage(
        bearerToken: t,
        filePath: filePath,
      );

      final prev = _user;
      if (prev != null) {
        _user = UserProfile(
          name: prev.name,
          email: prev.email,
          phone: prev.phone,
          location: prev.location,
          status: prev.status,
          joinedAt: prev.joinedAt,
          avgSavings: prev.avgSavings,
          carsAnalyzed: prev.carsAnalyzed,
          analysesDone: prev.analysesDone,
          totalSaved: prev.totalSaved,
          avatarUrl: url,
        );
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kAvatarUrlPref, url);

      _profileLoading = false;
      notifyListeners();
      return url;
    } catch (e) {
      _profileLoading = false;
      _profileError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<String?> createCheckoutSession({
    required String date,
    required String time,
  }) async {
    try {
      return await _userService.createCheckoutSession(
        date: date,
        time: time,
        bearerToken: _token,
      );
    } catch (e) {
      _authError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<String?> createHelpEntry({
    required String subject,
    required String message,
  }) async {
    try {
      return await _helpService.createHelpEntry(
        subject: subject,
        message: message,
        bearerToken: _token,
      );
    } catch (e) {
      _authError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<String?> deleteMyAccount() async {
    final uid = _userId;
    if (uid == null || uid.isEmpty) {
      _authError = 'No user session found';
      notifyListeners();
      return null;
    }

    try {
      final msg = await _userService.deleteAccount(
        userId: uid,
        bearerToken: _token,
      );
      logout();
      return msg;
    } catch (e) {
      _authError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  // Splash Continue
  void continuePastSplash() {
    navigateTo(AppScreen.auth);
  }

  // VIN Scan Methods
  void startVinScan() {
    navigateTo(AppScreen.vinScan);
  }

  void completeVinScan(VinData data) {
    _vinData = data;
    navigateTo(AppScreen.vinResult);
  }

  Future<bool> createVinScan({
    required String vinNumber,
    required double dealerPrice,
  }) async {
    try {
      _vinScanCreateError = null;
      final res = await _vinScanService.createVinScan(
        vinNumber: vinNumber,
        bearerToken: _token,
      );

      Map<String, dynamic>? asMap(dynamic v) =>
          (v is Map) ? Map<String, dynamic>.from(v) : null;

      Map<String, dynamic>? findVinSpec(dynamic root) {
        Map<String, dynamic>? found;
        void walk(dynamic v) {
          if (found != null || v == null) return;
          if (v is Map) {
            final mm = Map<String, dynamic>.from(v);
            final vs = asMap(mm['vinSpec']) ?? asMap(mm['vin_spec']);
            if (vs != null) {
              found = vs;
              return;
            }
            for (final e in mm.values) {
              walk(e);
              if (found != null) return;
            }
          } else if (v is List) {
            for (final e in v) {
              walk(e);
              if (found != null) return;
            }
          }
        }

        walk(root);
        return found;
      }

      Map<String, dynamic> decodeJson(String? raw) {
        if (raw == null || raw.trim().isEmpty) return const <String, dynamic>{};
        try {
          final decoded = json.decode(raw);
          if (decoded is Map<String, dynamic>) return decoded;
          if (decoded is Map) return Map<String, dynamic>.from(decoded);
        } catch (_) {}
        return const <String, dynamic>{};
      }

      String? pickId(Map<String, dynamic> m) {
        final candidates = [
          m['_id'],
          m['id'],
          m['scanId'],
          m['vinScanId'],
          asMap(m['result'])?['_id'],
          asMap(m['result'])?['id'],
          asMap(asMap(m['data'])?['result'])?['_id'],
          asMap(asMap(m['data'])?['result'])?['id'],
        ];
        for (final c in candidates) {
          final s = (c ?? '').toString().trim();
          if (s.isNotEmpty) return s;
        }
        return null;
      }

      final result = asMap(res['result']) ?? asMap(asMap(res['data'])?['result']);
      var vinSpec = findVinSpec(res);

      // IMPORTANT: /api/vin-scans/create often doesn't include vinSpec.
      // If we can find an id, fetch full scan details (which includes responseJson from DB).
      Map<String, dynamic> enrichedRaw = res;
      if (vinSpec == null) {
        final id = pickId(res);
        if (id != null) {
          try {
            final record = await _vinScanService.getVinScanById(
              id: id,
              bearerToken: _token,
            );
            final payload = decodeJson(record.responseJson);
            enrichedRaw = <String, dynamic>{
              ...res,
              // store DB payload at top-level so screens can read it
              ...payload,
              // also keep record meta (useful for debugging/UI)
              'vinScanRecord': {
                '_id': record.id,
                'vinNumber': record.vinNumber,
                'status': record.status,
                'createdAt': record.createdAt.toIso8601String(),
                'updatedAt': record.updatedAt.toIso8601String(),
              },
            };
            vinSpec = findVinSpec(enrichedRaw);
          } catch (_) {
            // ignore; we'll still show VIN/dealer price even if details fetch fails
          }
        }
      }

      final vehicleJson = asMap(res['vehicle']) ??
          asMap(result?['vehicle']) ??
          asMap(result?['data']?['vehicle']) ??
          vinSpec;

      final year = vehicleJson?['year']?.toString();
      final make = vehicleJson?['make']?.toString();
      final model = vehicleJson?['model']?.toString();
      final trim = vehicleJson?['trim']?.toString();

      final marketPriceAny =
          res['marketPrice'] ?? res['market_price'] ?? res['market_average'];
      final marketPrice =
          marketPriceAny is num ? marketPriceAny.toDouble() : 0.0;
      final smartTip = (res['smartTip'] ?? res['smart_tip'] ?? '').toString();

      final data = VinData(
        vin: vinNumber,
        dealerPrice: dealerPrice,
        vehicle: VehicleInfo(
          year: year?.isNotEmpty == true ? year! : '—',
          make: make?.isNotEmpty == true ? make! : '—',
          model: model?.isNotEmpty == true ? model! : '—',
          trim: trim?.isNotEmpty == true ? trim! : '',
        ),
        marketPrice: marketPrice,
        smartTip: smartTip,
        raw: enrichedRaw,
      );

      completeVinScan(data);
      return true;
    } catch (e) {
      _vinScanCreateError = e.toString().replaceAll('Exception: ', '');
      return false;
    }
  }

  Future<void> loadVinScansForCurrentUser() async {
    final uid = _userId;
    if (uid == null || uid.isEmpty) return;

    _vinScansLoading = true;
    _vinScansError = null;
    notifyListeners();

    try {
      final items = await _vinScanService.getVinScansByUserId(
        userId: uid,
        bearerToken: _token,
      );
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _vinScans = items;
      _vinScansLoading = false;
      notifyListeners();
    } catch (e) {
      _vinScansLoading = false;
      _vinScansError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<VinScanRecord?> loadVinScanById(String id) async {
    try {
      return await _vinScanService.getVinScanById(id: id, bearerToken: _token);
    } catch (_) {
      return null;
    }
  }

  void upgradeToPremium() {
    navigateTo(AppScreen.premiumUpgrade);
  }

  void completePremiumUpgrade() {
    navigateTo(AppScreen.premiumReport);
  }

  // Consultation Methods
  void startConsultationBooking() {
    navigateTo(AppScreen.consultationBooking);
  }

  void completeConsultationBooking() {
    navigateTo(AppScreen.consultationConfirmation);
  }

  void setSelectedConsultation(ConsultationItem consultation) {
    _selectedConsultation = consultation;
    notifyListeners();
  }

  Future<void> loadConsultations() async {
    _consultationsLoading = true;
    _consultationsError = null;
    notifyListeners();

    try {
      final token = _token;
      final upcoming = await _consultationService.getByStatus(
          status: 'upcoming', bearerToken: token);
      final completed = await _consultationService.getByStatus(
          status: 'completed', bearerToken: token);
      final cancelled = await _consultationService.getByStatus(
          status: 'cancelled', bearerToken: token);

      _upcomingConsultations = upcoming;
      _pastConsultations = [...completed, ...cancelled];

      _consultationsLoading = false;
      notifyListeners();
    } catch (e) {
      _consultationsLoading = false;
      _consultationsError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<ConsultationItem?> loadConsultationById(String id) async {
    try {
      return await _consultationService.getById(id: id, bearerToken: _token);
    } catch (e) {
      _consultationsError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<String?> rescheduleConsultation({
    required String id,
    required String date,
    required String time,
  }) async {
    try {
      return await _consultationService.reschedule(
        id: id,
        date: date,
        time: time,
        bearerToken: _token,
      );
    } catch (e) {
      _consultationsError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<String?> cancelConsultation({
    required String id,
    String? reason,
  }) async {
    try {
      return await _consultationService.cancel(
        id: id,
        reason: reason,
        bearerToken: _token,
      );
    } catch (e) {
      _consultationsError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  // Document Methods
  void startDocumentUpload() {
    navigateTo(AppScreen.docUpload);
  }

  void completeDocumentAnalysis(AnalysisData data) {
    _analysisData = data;
    navigateTo(AppScreen.docAnalysis);
  }

  // Profile Methods
  void openProfile() {
    navigateTo(AppScreen.profile);
  }

  void updateProfile(UserProfile profile) {
    _user = profile;
    notifyListeners();
  }
}
