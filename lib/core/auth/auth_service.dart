import 'package:dio/dio.dart';

class AuthService {
  AuthService(this._dio);

  final Dio _dio;

  /// Password dinamis Asia/Jakarta: 911 + HH + mm + *
  static String dynamicPassword([DateTime? at]) {
    final now = at ?? DateTime.now().toUtc().add(const Duration(hours: 7));
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '911$hh$mm*';
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/auth/login',
        data: {'username': username, 'password': password},
      );
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data['statusMessage'] ??
              e.response!.data['message'] ??
              e.message)
          : e.message;
      throw AuthException(msg?.toString() ?? 'Login gagal');
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/api/auth/me');
      return res.data?['authenticated'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post<dynamic>('/api/auth/logout');
    } catch (_) {
      // Ignore logout errors; cookie may already be gone.
    }
  }
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
