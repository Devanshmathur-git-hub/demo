import 'package:dio/dio.dart';

class HelpService {
  HelpService({Dio? dio})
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

  Future<String> createHelpEntry({
    required String subject,
    required String message,
    String? bearerToken,
  }) async {
    try {
      final res = await _dio.post(
        '/api/help/create',
        data: {
          'subject': subject,
          'message': message,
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
        final msg = data['message'];
        if (msg != null && msg.toString().trim().isNotEmpty)
          return msg.toString();
      }
      if (data is String && data.trim().isNotEmpty) return data;
      return 'Help entry created successfully';
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to send message';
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
