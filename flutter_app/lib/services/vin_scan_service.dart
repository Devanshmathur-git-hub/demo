import 'package:dio/dio.dart';

class VinScanRecord {
  final String id;
  final String userId;
  final String vinNumber;
  final String? responseJson;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VinScanRecord({
    required this.id,
    required this.userId,
    required this.vinNumber,
    required this.responseJson,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VinScanRecord.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic v) {
      try {
        if (v is String) return DateTime.parse(v);
      } catch (_) {}
      return DateTime.fromMillisecondsSinceEpoch(0);
    }

    return VinScanRecord(
      id: (json['_id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      vinNumber: (json['vinNumber'] ?? '').toString(),
      responseJson: json['responseJson']?.toString(),
      status: (json['status'] ?? '').toString(),
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
    );
  }
}

class VinScanService {
  VinScanService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.dealynapp.com',
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 30),
                sendTimeout: const Duration(seconds: 20),
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            );

  final Dio _dio;

  Future<Map<String, dynamic>> createVinScan({
    required String vinNumber,
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken?.trim();
      if (token == null || token.isEmpty) {
        throw Exception('Unauthorized: please sign in again.');
      }

      final res = await _dio.post(
        '/api/vin-scans/create',
        // API spec says no body params; keep empty but include vinNumber for compatibility.
        data: <String, dynamic>{'vinNumber': vinNumber},
        options: Options(
          headers: {
            // API spec expects vinNumber in headers.
            'vinNumber': vinNumber,
            'Authorization': 'Bearer $token',
          },
        ),
      );

      final data = res.data;
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
      return <String, dynamic>{'data': data};
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'VIN scan failed';
      throw Exception(msg);
    }
  }

  Future<List<VinScanRecord>> getVinScansByUserId({
    required String userId,
    String? bearerToken,
  }) async {
    try {
      final res = await _dio.get(
        '/api/vin-scans/getVinScansByUserId/$userId',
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
                ? e
                : Map<String, dynamic>.from(e as Map))
            .map(VinScanRecord.fromJson)
            .toList();
      }

      throw Exception('Invalid server response');
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to load VIN scans';
      throw Exception(msg);
    }
  }

  Future<VinScanRecord> getVinScanById({
    required String id,
    String? bearerToken,
  }) async {
    try {
      final res = await _dio.get(
        '/api/vin-scans/getVinScanById/$id',
        options: Options(
          headers: {
            if (bearerToken != null && bearerToken.isNotEmpty)
              'Authorization': 'Bearer $bearerToken',
          },
        ),
      );

      final data = res.data;
      if (data is Map<String, dynamic>) return VinScanRecord.fromJson(data);
      if (data is Map)
        return VinScanRecord.fromJson(Map<String, dynamic>.from(data));
      throw Exception('Invalid server response');
    } on DioException catch (e) {
      final msg = _extractMessage(e) ?? 'Failed to load VIN scan';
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
