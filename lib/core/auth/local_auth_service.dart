import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../settings/settings_keys.dart';
import 'auth_service.dart';

/// Auth lokal untuk mode offline (tanpa server).
///
/// Default pertama kali: username `admin`, password `admin`.
/// Password disimpan sebagai SHA-256(salt + password), bukan plain text.
class LocalAuthService {
  LocalAuthService(this._prefs) {
    _ensureSeeded();
  }

  static const defaultUsername = 'admin';
  static const defaultPassword = 'admin';

  final SharedPreferences _prefs;

  String get username =>
      _prefs.getString(SettingsKeys.localUsername) ?? defaultUsername;

  bool get hasLocalSession =>
      _prefs.getBool(SettingsKeys.localSessionActive) ?? false;

  void _ensureSeeded() {
    final user = _prefs.getString(SettingsKeys.localUsername);
    final hash = _prefs.getString(SettingsKeys.localPasswordHash);
    final salt = _prefs.getString(SettingsKeys.localPasswordSalt);
    if (user != null &&
        user.isNotEmpty &&
        hash != null &&
        hash.isNotEmpty &&
        salt != null &&
        salt.isNotEmpty) {
      return;
    }
    final newSalt = const Uuid().v4();
    _prefs.setString(SettingsKeys.localUsername, defaultUsername);
    _prefs.setString(SettingsKeys.localPasswordSalt, newSalt);
    _prefs.setString(
      SettingsKeys.localPasswordHash,
      _hash(defaultPassword, newSalt),
    );
  }

  static String _hash(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    _ensureSeeded();
    final expectedUser =
        _prefs.getString(SettingsKeys.localUsername) ?? defaultUsername;
    final salt = _prefs.getString(SettingsKeys.localPasswordSalt) ?? '';
    final expectedHash = _prefs.getString(SettingsKeys.localPasswordHash) ?? '';
    final given = username.trim();
    if (given != expectedUser || _hash(password, salt) != expectedHash) {
      throw AuthException('Username atau password salah');
    }
    await _prefs.setBool(SettingsKeys.localSessionActive, true);
  }

  Future<void> logout() async {
    await _prefs.setBool(SettingsKeys.localSessionActive, false);
  }

  Future<void> changeCredentials({
    required String currentPassword,
    required String newUsername,
    required String newPassword,
  }) async {
    _ensureSeeded();
    final salt = _prefs.getString(SettingsKeys.localPasswordSalt) ?? '';
    final expectedHash = _prefs.getString(SettingsKeys.localPasswordHash) ?? '';
    if (_hash(currentPassword, salt) != expectedHash) {
      throw AuthException('Password saat ini salah');
    }
    final user = newUsername.trim();
    if (user.isEmpty) {
      throw AuthException('Username wajib diisi');
    }
    if (newPassword.trim().isEmpty) {
      throw AuthException('Password baru wajib diisi');
    }
    final newSalt = const Uuid().v4();
    await _prefs.setString(SettingsKeys.localUsername, user);
    await _prefs.setString(SettingsKeys.localPasswordSalt, newSalt);
    await _prefs.setString(
      SettingsKeys.localPasswordHash,
      _hash(newPassword, newSalt),
    );
  }
}
