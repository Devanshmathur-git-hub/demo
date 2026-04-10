import 'package:dio/dio.dart';

class RegisterResponse {
  final String id;
  final String fullName;
  final String email;
  final String token;

  const RegisterResponse({
    required this.id,
    required this.fullName,
    required this.email,
    required this.token,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      id: (json['_id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      token: (json['token'] ?? '').toString(),
    );
  }
}

class LoginResponse {
  final String id;
  final String email;
  final String token;

  const LoginResponse({
    required this.id,
    required this.email,
    required this.token,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      id: (json['_id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      token: (json['token'] ?? '').toString(),
    );
  }
}

class ForgotPasswordResponse {
  final String status;
  final String message;
  final String? developmentUrl;

  const ForgotPasswordResponse({
    required this.status,
    required this.message,
    this.developmentUrl,
  });

  factory ForgotPasswordResponse.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordResponse(
      status: (json['status'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      developmentUrl: json['developmentUrl']?.toString(),
    );
  }
}

class AuthService {
  AuthService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.dealynapp.com',
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 20),
                sendTimeout: const Duration(seconds: 20),
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

  final Dio _dio;

  Future<RegisterResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final res = await _dio.post(
        '/api/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );

      final data = res.data;
      if (data is Map<String, dynamic>) {
        final parsed = RegisterResponse.fromJson(data);
        if (parsed.id.isEmpty || parsed.token.isEmpty) {
          throw Exception('Invalid server response');
        }
        return parsed;
      }

      throw Exception('Invalid server response');
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Registration failed';
      throw Exception(msg);
    }
  }

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _dio.post(
        '/api/auth/user-login',
        data: {
          'email': email,
          'password': password,
        },
      );

      final data = res.data;
      if (data is Map<String, dynamic>) {
        final parsed = LoginResponse.fromJson(data);
        if (parsed.id.isEmpty || parsed.token.isEmpty) {
          throw Exception('Invalid server response');
        }
        return parsed;
      }

      throw Exception('Invalid server response');
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Login failed';
      throw Exception(msg);
    }
  }

  Future<ForgotPasswordResponse> forgotPassword({required String email}) async {
    try {
      final res = await _dio.post(
        '/api/auth/forgot-password',
        data: {'email': email},
      );

      final data = res.data;
      if (data is Map<String, dynamic>) {
        final parsed = ForgotPasswordResponse.fromJson(data);
        if (parsed.status.isEmpty) {
          throw Exception('Invalid server response');
        }
        return parsed;
      }

      throw Exception('Invalid server response');
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Request failed';
      throw Exception(msg);
    }
  }

  String? _extractMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final m = data['message'] ?? data['error'] ?? data['msg'];
      if (m != null) return m.toString();
    }
    if (data is String && data.trim().isNotEmpty) return data;
    return e.message;
  }
}
