import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/settings_keys.dart';
import 'auth_service.dart';

/// Penyimpanan rahasia abstrak agar bisa diuji tanpa plugin platform.
abstract class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Implementasi default: Android Keystore / iOS Keychain via
/// `flutter_secure_storage`.
class SecureSecretStore implements SecretStore {
  SecureSecretStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Auth lokal untuk mode offline (tanpa server).
///
/// Default pertama kali: username `admin`, password `admin`.
/// Hash password memakai PBKDF2-HMAC-SHA256 dan disimpan di secure storage,
/// bukan plain text / SharedPreferences.
class LocalAuthService {
  LocalAuthService(
    this._prefs,
    this._secrets, {
    int iterations = defaultIterations,
  }) : _iterations = iterations;

  static const defaultUsername = 'admin';
  static const defaultPassword = 'admin';
  static const defaultIterations = 60000;

  static const _keyHash = 'bobol.local_password_hash';
  static const _keySalt = 'bobol.local_password_salt';
  static const _keyIterations = 'bobol.local_password_iterations';

  final SharedPreferences _prefs;
  final SecretStore _secrets;
  final int _iterations;

  String get username =>
      _prefs.getString(SettingsKeys.localUsername) ?? defaultUsername;

  bool get hasLocalSession =>
      _prefs.getBool(SettingsKeys.localSessionActive) ?? false;

  /// Seed akun default hanya jika belum ada kredensial (aman maupun legacy).
  /// Legacy: build lama menyimpan hash SHA-256 sederhana di SharedPreferences —
  /// akan dimigrasikan ke PBKDF2 saat login berhasil berikutnya.
  Future<void> ensureSeeded() async {
    final existingHash = await _secrets.read(_keyHash);
    final existingSalt = await _secrets.read(_keySalt);
    if (existingHash != null &&
        existingHash.isNotEmpty &&
        existingSalt != null &&
        existingSalt.isNotEmpty) {
      return;
    }
    final legacyHash = _prefs.getString(SettingsKeys.localPasswordHash);
    final legacySalt = _prefs.getString(SettingsKeys.localPasswordSalt);
    if (legacyHash != null &&
        legacyHash.isNotEmpty &&
        legacySalt != null &&
        legacySalt.isNotEmpty) {
      // Biarkan login memverifikasi & memigrasikan format lama.
      return;
    }
    final user = _prefs.getString(SettingsKeys.localUsername);
    if (user == null || user.isEmpty) {
      await _prefs.setString(SettingsKeys.localUsername, defaultUsername);
    }
    await _storeNewPassword(defaultPassword);
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    await ensureSeeded();
    final expectedUser =
        _prefs.getString(SettingsKeys.localUsername) ?? defaultUsername;
    final given = username.trim();
    if (given != expectedUser || !await _verifyPassword(password)) {
      throw AuthException('Username atau password salah');
    }
    await _prefs.setBool(SettingsKeys.localSessionActive, true);
  }

  /// Simpan turunan kredensial login server (hybrid) yang sudah terverifikasi
  /// agar saat server down user bisa fallback offline dengan akun yang sama.
  Future<void> provision({
    required String username,
    required String password,
  }) async {
    final user = username.trim();
    if (user.isEmpty || password.isEmpty) return;
    await _prefs.setString(SettingsKeys.localUsername, user);
    await _storeNewPassword(password);
  }

  Future<void> logout() async {
    await _prefs.setBool(SettingsKeys.localSessionActive, false);
  }

  Future<void> changeCredentials({
    required String currentPassword,
    required String newUsername,
    required String newPassword,
  }) async {
    await ensureSeeded();
    if (!await _verifyPassword(currentPassword)) {
      throw AuthException('Password saat ini salah');
    }
    final user = newUsername.trim();
    if (user.isEmpty) {
      throw AuthException('Username wajib diisi');
    }
    if (newPassword.trim().isEmpty) {
      throw AuthException('Password baru wajib diisi');
    }
    await _prefs.setString(SettingsKeys.localUsername, user);
    await _storeNewPassword(newPassword);
  }

  Future<bool> _verifyPassword(String password) async {
    final storedHash = await _secrets.read(_keyHash);
    final storedSalt = await _secrets.read(_keySalt);
    if (storedHash != null &&
        storedHash.isNotEmpty &&
        storedSalt != null &&
        storedSalt.isNotEmpty) {
      final iterations =
          int.tryParse(await _secrets.read(_keyIterations) ?? '') ??
              defaultIterations;
      final salt = base64Decode(storedSalt);
      final computed = _pbkdf2(password, salt, iterations);
      return _constantTimeEquals(computed, storedHash);
    }

    // Migrasi dari build lama (SHA-256 di SharedPreferences).
    final legacyHash = _prefs.getString(SettingsKeys.localPasswordHash);
    final legacySalt = _prefs.getString(SettingsKeys.localPasswordSalt);
    if (legacyHash == null ||
        legacyHash.isEmpty ||
        legacySalt == null ||
        legacySalt.isEmpty) {
      return false;
    }
    final legacyComputed = sha256.convert(utf8.encode('$legacySalt::$password')).toString();
    if (!_constantTimeEquals(legacyComputed, legacyHash)) return false;
    // Kredensial benar → naikkan ke PBKDF2 + secure storage.
    await _storeNewPassword(password);
    await _prefs.remove(SettingsKeys.localPasswordHash);
    await _prefs.remove(SettingsKeys.localPasswordSalt);
    return true;
  }

  Future<void> _storeNewPassword(String password) async {
    final random = Random.secure();
    final saltBytes = Uint8List.fromList(
      List<int>.generate(16, (_) => random.nextInt(256)),
    );
    final hash = _pbkdf2(password, saltBytes, _iterations);
    await _secrets.write(_keySalt, base64Encode(saltBytes));
    await _secrets.write(_keyHash, hash);
    await _secrets.write(_keyIterations, _iterations.toString());
  }

  /// PBKDF2-HMAC-SHA256 (RFC 2898), output 32 byte hex.
  static String _pbkdf2(String password, List<int> salt, int iterations) {
    final hmac = Hmac(sha256, utf8.encode(password));
    final dk = BytesBuilder();
    var blockIndex = 1;
    while (dk.length < 32) {
      final blockSalt = <int>[
        ...salt,
        (blockIndex >> 24) & 0xff,
        (blockIndex >> 16) & 0xff,
        (blockIndex >> 8) & 0xff,
        blockIndex & 0xff,
      ];
      var u = hmac.convert(blockSalt).bytes;
      final t = List<int>.from(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      dk.add(t);
      blockIndex++;
    }
    return dk.toBytes().sublist(0, 32).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
