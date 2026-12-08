import 'package:dio/dio.dart';

class DashboardApi {
  DashboardApi(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> fetch({String? month}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/dashboard',
      queryParameters: {
        if (month != null) 'month': month,
      },
    );
    return res.data ?? {};
  }
}
