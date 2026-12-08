import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<Dio> createDioClient({
  required String baseUrl,
  void Function()? onUnauthorized,
}) async {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      validateStatus: (code) => code != null && code >= 200 && code < 400,
    ),
  );

  final dir = await getApplicationSupportDirectory();
  final jar = PersistCookieJar(
    storage: FileStorage(p.join(dir.path, 'cookies')),
  );
  dio.interceptors.add(CookieManager(jar));
  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          onUnauthorized?.call();
        }
        handler.next(error);
      },
    ),
  );
  return dio;
}
