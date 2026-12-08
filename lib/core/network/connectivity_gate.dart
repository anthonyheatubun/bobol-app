import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

/// Decides whether sync is allowed based on network + /api/health.
class ConnectivityGate {
  ConnectivityGate({
    Connectivity? connectivity,
    required Dio Function() dio,
  })  : _connectivity = connectivity ?? Connectivity(),
        _dio = dio;

  final Connectivity _connectivity;
  final Dio Function() _dio;

  Future<bool> hasNetwork() async {
    final results = await _connectivity.checkConnectivity();
    if (results.isEmpty) return false;
    return results.any((r) => r != ConnectivityResult.none);
  }

  Future<bool> isServerReachable() async {
    try {
      final res = await _dio().get<Map<String, dynamic>>('/api/health');
      final status = res.data?['status'];
      return status == 'ok' || status == 'degraded';
    } catch (_) {
      return false;
    }
  }

  Future<bool> canSync({bool forceMockOnline = false}) async {
    if (forceMockOnline) return true;
    final online = await hasNetwork();
    if (!online) return false;
    return isServerReachable();
  }
}
