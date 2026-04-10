import 'package:dio/dio.dart';
import '../models/consultation_item.dart';

class ConsultationService {
  ConsultationService({Dio? dio})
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

  Future<List<ConsultationItem>> getByStatus({
    required String status,
    String? bearerToken,
  }) async {
    try {
      final res = await _dio.get(
        '/api/consultations/status/$status',
        options: Options(
          headers: {
            if (bearerToken != null && bearerToken.isNotEmpty)
              'Authorization': 'Bearer $bearerToken',
          },
        ),
      );

      final data = res.data;
      if (data is List) {
        return data
            .whereType<dynamic>()
            .map((e) => e is Map<String, dynamic>
                ? ConsultationItem.fromJson(e)
                : e is Map
                    ? ConsultationItem.fromJson(Map<String, dynamic>.from(e))
                    : null)
            .whereType<ConsultationItem>()
            .toList(growable: false);
      }
      if (data is Map && data['data'] is List) {
        final list = data['data'] as List;
        return list
            .map((e) => e is Map<String, dynamic>
                ? ConsultationItem.fromJson(e)
                : e is Map
                    ? ConsultationItem.fromJson(Map<String, dynamic>.from(e))
                    : null)
            .whereType<ConsultationItem>()
            .toList(growable: false);
      }
      return const [];
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to load consultations';
      throw Exception(msg);
    }
  }

  Future<ConsultationItem> getById({
    required String id,
    String? bearerToken,
  }) async {
    try {
      final res = await _dio.get(
        '/api/consultations/$id',
        options: Options(
          headers: {
            if (bearerToken != null && bearerToken.isNotEmpty)
              'Authorization': 'Bearer $bearerToken',
          },
        ),
      );

      final data = res.data;
      if (data is Map<String, dynamic>) {
        // supports both { ...consultation } and { data: {...consultation} }
        final inner = (data['data'] is Map)
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data;
        return ConsultationItem.fromJson(inner);
      }
      if (data is Map) {
        final m = Map<String, dynamic>.from(data);
        final inner = (m['data'] is Map)
            ? Map<String, dynamic>.from(m['data'] as Map)
            : m;
        return ConsultationItem.fromJson(inner);
      }
      throw Exception('Invalid server response');
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to load consultation details';
      throw Exception(msg);
    }
  }

  Future<String> reschedule({
    required String id,
    required String date, // yyyy-MM-dd
    required String time, // e.g. "10:00 AM EST"
    String? bearerToken,
  }) async {
    try {
      final res = await _dio.put(
        '/api/consultations/reschedule/$id',
        data: {
          // send a couple common keys to match backend expectations
          'date': date,
          'time': time,
          'scheduledDate': date,
          'scheduledTime': time,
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
      return 'Your consultation has been rescheduled successfully!';
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to reschedule consultation';
      throw Exception(msg);
    }
  }

  Future<String> cancel({
    required String id,
    String? reason,
    String? bearerToken,
  }) async {
    try {
      final res = await _dio.put(
        '/api/consultations/cancel/$id',
        data: {
          if (reason != null && reason.trim().isNotEmpty)
            'reason': reason.trim(),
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
      return 'Your consultation has been cancelled.';
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to cancel consultation';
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
