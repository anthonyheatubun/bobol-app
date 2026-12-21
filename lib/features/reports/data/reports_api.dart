import 'package:dio/dio.dart';

class ReportsApi {
  ReportsApi(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> history({
    String? month,
    String grain = 'week',
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/history',
      queryParameters: {
        'month': ?month,
        'grain': grain,
      },
    );
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> plan({String? month}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/plans',
      queryParameters: {
        'month': ?month,
      },
    );
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> wealth({String? month}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/wealth',
      queryParameters: {
        'month': ?month,
      },
    );
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> evaluasi({
    String? month,
    int range = 6,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/evaluasi',
      queryParameters: {
        'month': ?month,
        'range': range,
      },
    );
    return res.data ?? {};
  }
}
