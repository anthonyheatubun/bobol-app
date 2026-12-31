import 'dart:io';
import 'dart:typed_data';

import 'package:bobol_app/core/auth/auth_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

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
  test('dynamicPassword formats hour and minute', () {
    // When an explicit DateTime is passed, its wall-clock HH/mm are used.
    final at = DateTime(2026, 5, 1, 17, 5);
    expect(AuthService.dynamicPassword(at), '9111705*');
  });

  test('dynamicPassword zero-pads hour and minute', () {
    final at = DateTime(2026, 5, 1, 0, 2);
    expect(AuthService.dynamicPassword(at), '9110002*');
  });

  test('checkSessionState distinguishes unreachable from unauthorized',
      () async {
    final loggedIn = AuthService(_dio(_Adapter((_) async {
      return ResponseBody.fromString(
        '{"authenticated":true}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    })));
    expect(await loggedIn.checkSessionState(), AuthSessionState.loggedIn);

    final unauthorized = AuthService(_dio(_Adapter((_) async {
      return ResponseBody.fromString('{"authenticated":false}', 401);
    })));
    expect(
      await unauthorized.checkSessionState(),
      AuthSessionState.unauthorized,
    );

    final unreachable = AuthService(_dio(_Adapter((_) async {
      throw const SocketException('server down');
    })));
    expect(
      await unreachable.checkSessionState(),
      AuthSessionState.unreachable,
    );
    expect(await unreachable.isLoggedIn(), isFalse);
  });

  test('login maps rejected credentials to AuthException only', () async {
    final rejected = AuthService(_dio(_Adapter((_) async {
      return ResponseBody.fromString(
        '{"statusMessage":"Password dinamis salah"}',
        401,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    })));
    expect(
      () => rejected.login(username: 'owner', password: 'x'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          'Password dinamis salah',
        ),
      ),
    );

    final down = AuthService(_dio(_Adapter((_) async {
      return ResponseBody.fromString('Bad Gateway', 502);
    })));
    expect(
      () => down.login(username: 'owner', password: 'x'),
      throwsA(isA<DioException>()),
    );

    final offline = AuthService(_dio(_Adapter((_) async {
      throw const SocketException('server down');
    })));
    expect(
      () => offline.login(username: 'owner', password: 'x'),
      throwsA(isA<DioException>()),
    );
  });
}
