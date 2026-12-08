import 'dart:io';

import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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

/// Cek & unduh APK dari GitHub Releases (Dio terpisah dari API spending).
class AppUpdateService {
  AppUpdateService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(minutes: 5),
                followRedirects: true,
                validateStatus: (code) =>
                    code != null && code >= 200 && code < 400,
              ),
            );

  final Dio _dio;

  Future<AppUpdateCheckResult> check({
    String versionJsonUrl = AppUpdateConfig.versionJsonUrl,
  }) async {
    final local = await PackageInfo.fromPlatform();
    final response = await _dio.get<dynamic>(
      versionJsonUrl,
      options: Options(
        responseType: ResponseType.json,
        headers: const {'Accept': 'application/json'},
      ),
    );

    final raw = response.data;
    if (raw is! Map) {
      throw const FormatException('version.json bukan objek JSON');
    }
    final remote = AppReleaseInfo.fromJson(Map<String, dynamic>.from(raw));
    return AppUpdateCheckResult(local: local, remote: remote);
  }

  Future<String> downloadApk(
    AppReleaseInfo remote, {
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final dir = await getTemporaryDirectory();
    final filePath = p.join(dir.path, 'bobol-update.apk');
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }

    await _dio.download(
      remote.apkUrl,
      filePath,
      cancelToken: cancelToken,
      onReceiveProgress: onProgress,
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: true,
        receiveTimeout: const Duration(minutes: 5),
      ),
    );

    if (!await file.exists() || await file.length() == 0) {
      throw StateError('Unduhan APK gagal atau file kosong');
    }
    return filePath;
  }
}
