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
      final status = e.response?.statusCode;
      // Hanya penolakan kredensial yang jadi AuthException. Gangguan jaringan
      // / server down (5xx/timeout) diteruskan sebagai DioException agar
      // pemanggil bisa fallback ke login offline.
      if (status == 400 || status == 401 || status == 403) {
        final data = e.response?.data;
        final msg = data is Map
            ? (data['statusMessage'] ?? data['message'] ?? e.message)
            : e.message;
        throw AuthException(msg?.toString() ?? 'Login gagal');
      }
      rethrow;
    }
  }

  /// Status sesi server:
  /// - [AuthSessionState.loggedIn]: cookie masih valid.
  /// - [AuthSessionState.unauthorized]: server menolak (401/403).
  /// - [AuthSessionState.unreachable]: jaringan/server bermasalah.
  Future<AuthSessionState> checkSessionState() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/api/auth/me');
      return res.data?['authenticated'] == true
          ? AuthSessionState.loggedIn
          : AuthSessionState.unauthorized;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) {
        return AuthSessionState.unauthorized;
      }
      return AuthSessionState.unreachable;
    } catch (_) {
      return AuthSessionState.unreachable;
    }
  }

  Future<bool> isLoggedIn() async =>
      await checkSessionState() == AuthSessionState.loggedIn;

  Future<void> logout() async {
    try {
      await _dio.post<dynamic>('/api/auth/logout');
    } catch (_) {
      // Ignore logout errors; cookie may already be gone.
    }
  }
}

enum AuthSessionState { loggedIn, unauthorized, unreachable }

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
