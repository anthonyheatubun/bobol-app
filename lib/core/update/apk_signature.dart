import 'package:flutter/services.dart';

/// Bridge native untuk cek signing certificate APK vs app terpasang.
class ApkSignature {
  static const _channel = MethodChannel('bobol/apk_security');

  /// SHA-256 hex signing cert app yang sedang berjalan (kosong di non-Android).
  static Future<String?> currentAppSha256() async {
    try {
      final value = await _channel.invokeMethod<String>('getAppSigningSha256');
      return value;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// True jika [apkPath] ditandatangani dengan cert yang sama dengan app ini.
  static Future<bool> verifyMatchesInstalledApp(String apkPath) async {
    try {
      final ok = await _channel.invokeMethod<bool>(
        'verifyApkSigningSha256',
        {'path': apkPath},
      );
      return ok ?? false;
    } on MissingPluginException {
      // Platform tanpa plugin: jangan blokir (mis. test), Android wajib ada.
      return true;
    } on PlatformException catch (e) {
      throw StateError(e.message ?? 'Verifikasi tanda tangan APK gagal');
    }
  }
}
