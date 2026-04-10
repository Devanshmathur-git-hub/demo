import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

class MeResponse {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String location;
  final String status;
  final String avatarUrl;
  final DateTime? joinedAt;
  final int avgSavings;
  final int carsAnalyzed;
  final int analysesDone;
  final int totalSaved;

  const MeResponse({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.location,
    required this.status,
    required this.avatarUrl,
    required this.joinedAt,
    required this.avgSavings,
    required this.carsAnalyzed,
    required this.analysesDone,
    required this.totalSaved,
  });

  factory MeResponse.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      try {
        if (v is String && v.trim().isNotEmpty) return DateTime.parse(v);
      } catch (_) {}
      return null;
    }

    int parseInt(dynamic v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    }

    String pickAvatarUrl(Map<String, dynamic> m) {
      final v = m['avatarUrl'] ??
          m['avatar_url'] ??
          m['profileImage'] ??
          m['profile_image'] ??
          m['profileImageUrl'] ??
          m['profile_image_url'] ??
          m['profileImageURL'] ??
          m['imageUrl'] ??
          m['imageURL'] ??
          m['photoUrl'] ??
          m['photoURL'] ??
          m['photo'];
      final s = (v ?? '').toString().trim();
      return s;
    }

    return MeResponse(
      id: (json['_id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      avatarUrl: pickAvatarUrl(json),
      joinedAt: parseDate(json['joinedAt']),
      avgSavings: parseInt(json['avgSavings']),
      carsAnalyzed: parseInt(json['carsAnalyzed']),
      analysesDone: parseInt(json['analysesDone']),
      totalSaved: parseInt(json['totalSaved']),
    );
  }
}

class UserService {
  UserService({Dio? dio})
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

  Future<MeResponse> getMe({required String bearerToken}) async {
    try {
      final res = await _dio.get(
        '/api/users/me',
        options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
      );

      final data = res.data;
      if (data is Map<String, dynamic>) return MeResponse.fromJson(data);
      if (data is Map)
        return MeResponse.fromJson(Map<String, dynamic>.from(data));
      throw Exception('Invalid server response');
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to load profile';
      throw Exception(msg);
    }
  }

  Future<MeResponse> updateMe({
    required String bearerToken,
    required String fullName,
    required String phone,
    required String location,
  }) async {
    try {
      final res = await _dio.put(
        '/api/users/me',
        data: {
          'fullName': fullName,
          'phone': phone,
          'location': location,
        },
        options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
      );

      final data = res.data;
      if (data is Map<String, dynamic>) {
        // PUT response omits status in your docs; keep empty if missing.
        return MeResponse.fromJson({
          ...data,
          if (!data.containsKey('status')) 'status': '',
        });
      }
      if (data is Map) {
        final m = Map<String, dynamic>.from(data);
        m.putIfAbsent('status', () => '');
        return MeResponse.fromJson(m);
      }
      throw Exception('Invalid server response');
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to update profile';
      throw Exception(msg);
    }
  }

  Future<String> changePassword({
    required String bearerToken,
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    try {
      final res = await _dio.put(
        '/api/users/me/change-password',
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
          'confirmNewPassword': confirmNewPassword,
        },
        options: Options(headers: {'Authorization': 'Bearer $bearerToken'}),
      );

      final data = res.data;
      if (data is Map) {
        final msg = data['message'];
        if (msg != null) return msg.toString();
      }
      if (data is String && data.trim().isNotEmpty) return data;
      return 'Password changed successfully';
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to change password';
      throw Exception(msg);
    }
  }

  Future<String> uploadProfileImage({
    required String bearerToken,
    required String filePath,
  }) async {
    try {
      final filename = p.basename(filePath);
      final file = await MultipartFile.fromFile(
        filePath,
        filename: filename.isNotEmpty ? filename : 'profile.jpg',
      );

      // IMPORTANT:
      // Most backends (e.g. multer.single('profileImage')) will REJECT requests
      // that contain multiple file fields / unexpected field names.
      // So send ONE canonical field name only.
      // Backend (confirmed via Postman) expects the field name: `image`
      final formData = FormData.fromMap({
        'image': file,
      });

      final res = await _dio.post(
        '/api/users/upload-profile',
        data: formData,
        options: Options(
          headers: {'Authorization': 'Bearer $bearerToken'},
          // Override default JSON content-type; let Dio set correct boundary.
          contentType: 'multipart/form-data',
        ),
      );

      final data = res.data;
      if (data is String && data.trim().isNotEmpty) return data;

      // Some deployments return: [{ success: true, url: "https://..." }]
      if (data is List && data.isNotEmpty) {
        final first = data.first;
        if (first is Map) {
          final m = Map<String, dynamic>.from(first);
          final url = m['url'] ?? m['imageUrl'] ?? m['imageURL'];
          if (url != null && url.toString().trim().isNotEmpty) {
            return url.toString();
          }
        }
      }

      if (data is Map) {
        final m = Map<String, dynamic>.from(data);
        dynamic pick(Map<String, dynamic> mm) =>
            mm['url'] ??
            mm['imageUrl'] ??
            mm['imageURL'] ??
            mm['profileImage'] ??
            mm['profileImageUrl'] ??
            mm['profileImageURL'];

        final direct = pick(m);
        if (direct != null && direct.toString().trim().isNotEmpty)
          return direct.toString();

        final nested = m['data'];
        if (nested is Map) {
          final v = pick(Map<String, dynamic>.from(nested));
          if (v != null && v.toString().trim().isNotEmpty) return v.toString();
        }

        final msg = m['message'] ?? m['status'];
        if (msg != null && msg.toString().trim().isNotEmpty)
          return msg.toString();
      }

      throw Exception('Invalid server response');
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to upload profile image';
      throw Exception(msg);
    }
  }

  Future<String> createCheckoutSession({
    required String date, // yyyy-MM-dd
    required String time, // e.g. "05:00 PM"
    String? bearerToken,
  }) async {
    try {
      final res = await _dio.post(
        '/api/users/create-checkout-session',
        data: {
          'date': date,
          'time': time,
        },
        options: Options(
          headers: {
            if (bearerToken != null && bearerToken.isNotEmpty)
              'Authorization': 'Bearer $bearerToken',
          },
        ),
      );

      final data = res.data;
      if (data is Map) {
        final url = data['url'];
        if (url != null && url.toString().trim().isNotEmpty)
          return url.toString();
      }
      throw Exception('Invalid server response');
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to create checkout session';
      throw Exception(msg);
    }
  }

  Future<String> deleteAccount({
    required String userId,
    String? bearerToken,
  }) async {
    try {
      final res = await _dio.get(
        'https://www.dealynapp.com/delete-account',
        queryParameters: {'id': userId},
        options: Options(
          responseType: ResponseType.plain,
          headers: {
            if (bearerToken != null && bearerToken.isNotEmpty)
              'Authorization': 'Bearer $bearerToken',
          },
        ),
      );

      if (res.statusCode != null &&
          res.statusCode! >= 200 &&
          res.statusCode! < 300) {
        final data = res.data;
        if (data is Map) {
          final msg = data['message'] ?? data['msg'] ?? data['status'];
          if (msg != null) return msg.toString();
        }
        if (data is String && data.trim().isNotEmpty) {
          // Endpoint may return an HTML page; treat 2xx as success.
          return 'Account deleted';
        }
        return 'Account deleted';
      }

      throw Exception('Failed to delete account');
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to delete account';
      throw Exception(msg);
    }
  }

  String? _extractMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final m = data['message'] ?? data['error'] ?? data['msg'];
      if (m != null) return m.toString();
    }
    if (data is String && data.trim().isNotEmpty) return data;
    return e.message;
  }
}
