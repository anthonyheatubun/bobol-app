import 'package:dio/dio.dart';

/// Klien manajemen aset (master + nilai bulanan) ke spending-monitor.
class AssetsApi {
  AssetsApi(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> list({
    bool includeInactive = false,
    String? month,
  }) async {
    final res = await _dio.get<List<dynamic>>(
      '/api/assets',
      queryParameters: {'active': includeInactive ? '0' : '1', 'month': ?month},
    );
    return (res.data ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<Map<String, dynamic>> create({
    required String name,
    required String type,
    int balance = 0,
    int sort = 0,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/api/assets',
      data: {
        'name': name.trim(),
        'type': type,
        'balance': balance,
        'sort': sort,
      },
    );
    return res.data ?? {};
  }

  Future<Map<String, dynamic>> update(
    String id, {
    String? name,
    String? type,
    int? balance,
    int? sort,
    bool? active,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/api/assets/$id',
      data: {
        'name': ?name?.trim(),
        'type': ?type,
        'balance': ?balance,
        'sort': ?sort,
        'active': ?active,
      },
    );
    return res.data ?? {};
  }

  /// Soft delete di server (active=false).
  Future<void> delete(String id) async {
    await _dio.delete<void>('/api/assets/$id');
  }

  /// Simpan opening/penambah/closing bulan [month].
  /// openingBalance & closingBalance null = ikut otomatis / belum diisi.
  Future<Map<String, dynamic>> setMonthStat({
    required String assetId,
    required String month,
    int? openingBalance,
    required int penambah,
    int? closingBalance,
    bool syncAssetBalance = true,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/api/assets/$assetId/month-stat',
      data: {
        'month': month,
        'openingBalance': openingBalance,
        'penambah': penambah,
        'closingBalance': closingBalance,
        'syncAssetBalance': syncAssetBalance,
      },
    );
    return res.data ?? {};
  }
}
