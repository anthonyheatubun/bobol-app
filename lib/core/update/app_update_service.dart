import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'apk_signature.dart';
import 'app_release_info.dart';
import 'app_update_config.dart';

class AppUpdateCheckResult {
  const AppUpdateCheckResult({
    required this.local,
    required this.remote,
  });

  final PackageInfo local;
  final AppReleaseInfo remote;

  int get localBuildNumber => int.tryParse(local.buildNumber) ?? 0;

  bool get hasUpdate => remote.buildNumber > localBuildNumber;
}

/// Cek & unduh APK dari **private** GitHub Releases via API + token.
class AppUpdateService {
  AppUpdateService({Dio? dio, String? releaseToken})
      : _releaseToken = (releaseToken ?? AppUpdateConfig.releaseToken).trim(),
        _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(minutes: 5),
                followRedirects: true,
                maxRedirects: 5,
                validateStatus: (code) =>
                    code != null && code >= 200 && code < 400,
              ),
            );

  final Dio _dio;
  final String _releaseToken;

  bool get hasToken => _releaseToken.isNotEmpty;

  Options get _apiJsonOptions => Options(
        responseType: ResponseType.json,
        headers: _authHeaders(accept: 'application/vnd.github+json'),
      );

  Map<String, String> _authHeaders({required String accept}) {
    if (!hasToken) {
      throw StateError(
        'Token rilis belum dikonfigurasi. Build dengan '
        '--dart-define=BOBOL_GH_RELEASE_TOKEN=...',
      );
    }
    return {
      'Accept': accept,
      'Authorization': 'Bearer $_releaseToken',
      'X-GitHub-Api-Version': '2022-11-28',
    };
  }

  Future<AppUpdateCheckResult> check() async {
    final local = await PackageInfo.fromPlatform();
    final release = await _latestRelease();
    final assets = _assetsOf(release);

    final versionAsset = _findAsset(assets, AppUpdateConfig.versionAssetName);
    final versionBytes = await _downloadAssetBytes(versionAsset['id'] as int);
    final decoded = utf8.decode(versionBytes);
    final raw = jsonDecode(decoded);
    if (raw is! Map) {
      throw const FormatException('version.json bukan objek JSON');
    }

    var remote = AppReleaseInfo.fromJson(Map<String, dynamic>.from(raw));
    final apkMeta = _findAsset(assets, remote.apkAsset);
    remote = remote.copyWith(apkAssetId: apkMeta['id'] as int);

    return AppUpdateCheckResult(local: local, remote: remote);
  }

  Future<String> downloadApk(
    AppReleaseInfo remote, {
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final assetId = remote.apkAssetId;
    if (assetId == null) {
      throw StateError('Asset APK belum di-resolve dari GitHub Releases');
    }

    final dir = await getTemporaryDirectory();
    final filePath = p.join(dir.path, 'bobol-update.apk');
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }

    final downloadUrl = await _resolveAssetDownloadUrl(assetId);
    await _dio.download(
      downloadUrl,
      filePath,
      cancelToken: cancelToken,
      onReceiveProgress: onProgress,
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: true,
        // Jangan kirim Bearer ke host CDN setelah redirect GitHub.
        headers: const {'Accept': 'application/octet-stream'},
      ),
    );

    if (!await file.exists() || await file.length() == 0) {
      throw StateError('Unduhan APK gagal atau file kosong');
    }

    final matches = await ApkSignature.verifyMatchesInstalledApp(filePath);
    if (!matches) {
      await file.delete();
      throw StateError(
        'APK ditolak: tanda tangan tidak cocok dengan aplikasi terpasang',
      );
    }

    return filePath;
  }

  /// GitHub asset API → 302 ke CDN. Ambil Location tanpa meneruskan Bearer.
  Future<String> _resolveAssetDownloadUrl(int assetId) async {
    final response = await _dio.get<dynamic>(
      AppUpdateConfig.assetDownloadApiUrl(assetId),
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: false,
        validateStatus: (code) =>
            code != null &&
            ((code >= 200 && code < 300) || code == 302),
        headers: _authHeaders(accept: 'application/octet-stream'),
      ),
    );
    if (response.statusCode == 302) {
      final location = response.headers.value('location');
      if (location == null || location.isEmpty) {
        throw StateError('Redirect asset GitHub tanpa Location');
      }
      return location;
    }
    // Beberapa kasus mengembalikan body langsung.
    return AppUpdateConfig.assetDownloadApiUrl(assetId);
  }

  Future<Map<String, dynamic>> _latestRelease() async {
    final response = await _dio.get<dynamic>(
      AppUpdateConfig.latestReleaseApiUrl,
      options: _apiJsonOptions,
    );
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('Respons release GitHub tidak valid');
    }
    return Map<String, dynamic>.from(data);
  }

  List<Map<String, dynamic>> _assetsOf(Map<String, dynamic> release) {
    final raw = release['assets'];
    if (raw is! List || raw.isEmpty) {
      throw StateError('Release private tidak punya asset');
    }
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Map<String, dynamic> _findAsset(
    List<Map<String, dynamic>> assets,
    String name,
  ) {
    for (final asset in assets) {
      if (asset['name'] == name) return asset;
    }
    throw StateError('Asset "$name" tidak ditemukan di release private');
  }

  Future<List<int>> _downloadAssetBytes(int assetId) async {
    final url = await _resolveAssetDownloadUrl(assetId);
    final response = await _dio.get<List<int>>(
      url,
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: true,
        headers: const {'Accept': 'application/octet-stream'},
      ),
    );
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw StateError('Gagal mengunduh asset #$assetId');
    }
    return data;
  }
}

