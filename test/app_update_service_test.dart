import 'dart:convert';
import 'dart:typed_data';

import 'package:bobol_app/core/update/app_update_config.dart';
import 'package:bobol_app/core/update/app_update_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

Map<String, dynamic> _releaseJson() => {
      'assets': [
        {'id': 11, 'name': 'version.json'},
        {'id': 22, 'name': 'bobol-app.apk'},
      ],
    };

String _versionJson() => jsonEncode({
      'version_name': '1.1.0',
      'build_number': 11,
      'apk_asset': 'bobol-app.apk',
      'changelog': '- rilis baru',
    });

class _Adapter implements HttpClientAdapter {
  _Adapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      onFetch(options);

  @override
  void close({bool force = false}) {}
}

Dio _dio(_Adapter adapter) {
  final dio = Dio(
    BaseOptions(
      validateStatus: (code) => code != null && code >= 200 && code < 400,
    ),
  );
  dio.httpClientAdapter = adapter;
  return dio;
}

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Bobol',
      packageName: 'com.anthonyheatubun.bobol_app',
      version: '1.0.9',
      buildNumber: '10',
      buildSignature: '',
    );
  });

  test('parseTokenList trims, dedupes, and drops empty entries', () {
    expect(
      AppUpdateConfig.parseTokenList(' a, b ,, a ,c '),
      ['a', 'b', 'c'],
    );
    expect(AppUpdateConfig.parseTokenList(''), isEmpty);
  });

  test('service hasToken reflects token list or proxy configuration', () {
    expect(AppUpdateService(releaseTokens: const []).hasToken, isFalse);
    expect(AppUpdateService(releaseTokens: const ['tok']).hasToken, isTrue);
    expect(
      AppUpdateService(
        releaseTokens: const [],
        proxyBaseUrl: 'https://proxy.test',
      ).hasToken,
      isTrue,
    );
  });

  test('retries next token on 401/403 during check', () async {
    final authSeen = <String?>[];
    final adapter = _Adapter((options) async {
      authSeen.add(options.headers['Authorization'] as String?);
      if (options.headers['Authorization'] == 'Bearer bad') {
        return ResponseBody.fromString('unauthorized', 401);
      }
      final path = options.uri.path;
      if (path.endsWith('/releases/latest')) {
        return ResponseBody.fromString(
          jsonEncode(_releaseJson()),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      }
      if (path.endsWith('/releases/assets/11')) {
        return ResponseBody.fromString(
          _versionJson(),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      }
      return ResponseBody.fromString('not found', 404);
    });

    final service = AppUpdateService(
      dio: _dio(adapter),
      releaseTokens: const ['bad', 'good'],
    );
    final result = await service.check();

    expect(result.hasUpdate, isTrue);
    expect(result.remote.versionName, '1.1.0');
    expect(result.remote.apkAssetId, 22);
    // Token 'bad' dicoba dulu (401), lalu fallback ke 'good' untuk request
    // berikutnya juga tanpa mengulang token yang sudah ditolak.
    expect(authSeen.first, 'Bearer bad');
    expect(authSeen, everyElement(isNotNull));
    expect(authSeen.skip(1), everyElement('Bearer good'));
    expect(authSeen.length, greaterThanOrEqualTo(3));
  });

  test('proxy mode uses proxy endpoints + key header without Bearer token',
      () async {
    final hosts = <String>[];
    final paths = <String>[];
    final keys = <String?>[];
    final authorizations = <String?>[];
    final adapter = _Adapter((options) async {
      hosts.add(options.uri.host);
      paths.add(options.uri.path);
      keys.add(options.headers[AppUpdateConfig.proxyKeyHeader] as String?);
      authorizations.add(options.headers['Authorization'] as String?);
      if (options.uri.path == '/releases/latest') {
        return ResponseBody.fromString(
          jsonEncode(_releaseJson()),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      }
      if (options.uri.path == '/releases/assets/11') {
        return ResponseBody.fromString(
          _versionJson(),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      }
      return ResponseBody.fromString('not found', 404);
    });

    final service = AppUpdateService(
      dio: _dio(adapter),
      releaseTokens: const [],
      proxyBaseUrl: 'https://proxy.test/',
      proxyKey: 'secret-proxy-key',
    );
    final result = await service.check();

    expect(result.hasUpdate, isTrue);
    expect(result.remote.apkAssetId, 22);
    expect(hosts, everyElement('proxy.test'));
    expect(paths.take(2), ['/releases/latest', '/releases/assets/11']);
    expect(keys, everyElement('secret-proxy-key'));
    expect(authorizations, everyElement(isNull));
  });
}
