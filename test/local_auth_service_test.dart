import 'dart:convert';

import 'package:bobol_app/core/auth/auth_service.dart';
import 'package:bobol_app/core/auth/local_auth_service.dart';
import 'package:bobol_app/core/settings/settings_keys.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemorySecretStore implements SecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

void main() {
  late SharedPreferences prefs;
  late _MemorySecretStore secrets;
  late LocalAuthService auth;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    secrets = _MemorySecretStore();
    auth = LocalAuthService(prefs, secrets, iterations: 500);
  });

  test('seeds default admin and stores only PBKDF2 hash in secure storage',
      () async {
    await auth.ensureSeeded();

    expect(auth.username, 'admin');
    expect(secrets.values.values, isNotEmpty);
    // Tidak ada hash/salt legacy di SharedPreferences.
    expect(prefs.getString(SettingsKeys.localPasswordHash), isNull);
    expect(prefs.getString(SettingsKeys.localPasswordSalt), isNull);

    await auth.login(username: 'admin', password: 'admin');
    expect(auth.hasLocalSession, isTrue);

    expect(
      () => auth.login(username: 'admin', password: 'salah'),
      throwsA(isA<AuthException>()),
    );
  });

  test('changeCredentials verifies current password and updates hash',
      () async {
    await auth.login(username: 'admin', password: 'admin');
    final oldHash = Map<String, String>.from(secrets.values);

    expect(
      () => auth.changeCredentials(
        currentPassword: 'salah',
        newUsername: 'budi',
        newPassword: 'rahasia',
      ),
      throwsA(isA<AuthException>()),
    );

    await auth.changeCredentials(
      currentPassword: 'admin',
      newUsername: 'budi',
      newPassword: 'rahasia',
    );
    expect(auth.username, 'budi');
    expect(secrets.values['bobol.local_password_hash'],
        isNot(oldHash['bobol.local_password_hash']));

    await auth.logout();
    expect(auth.hasLocalSession, isFalse);

    expect(
      () => auth.login(username: 'admin', password: 'admin'),
      throwsA(isA<AuthException>()),
    );
    await auth.login(username: 'budi', password: 'rahasia');
    expect(auth.hasLocalSession, isTrue);
  });

  test('provision stores server credentials for offline fallback', () async {
    await auth.ensureSeeded();

    await auth.provision(username: 'owner', password: 'rahasia-server');
    expect(auth.username, 'owner');

    await auth.logout();
    expect(auth.hasLocalSession, isFalse);

    await auth.login(username: 'owner', password: 'rahasia-server');
    expect(auth.hasLocalSession, isTrue);

    await auth.logout();
    expect(
      () => auth.login(username: 'admin', password: 'admin'),
      throwsA(isA<AuthException>()),
    );
  });

  test('migrates legacy SHA-256 credentials to PBKDF2 on successful login',
      () async {
    final legacySalt = 'legacy-salt';
    final legacyHash =
        sha256.convert(utf8.encode('$legacySalt::lama')).toString();
    SharedPreferences.setMockInitialValues({
      SettingsKeys.localUsername: 'lama',
      SettingsKeys.localPasswordHash: legacyHash,
      SettingsKeys.localPasswordSalt: legacySalt,
    });
    prefs = await SharedPreferences.getInstance();
    auth = LocalAuthService(prefs, secrets, iterations: 500);

    await auth.login(username: 'lama', password: 'lama');

    expect(prefs.getString(SettingsKeys.localPasswordHash), isNull);
    expect(prefs.getString(SettingsKeys.localPasswordSalt), isNull);
    expect(secrets.values['bobol.local_password_hash'], isNotNull);
    expect(
      secrets.values['bobol.local_password_hash'],
      isNot(legacyHash),
    );

    await auth.logout();
    await auth.login(username: 'lama', password: 'lama');
    expect(auth.hasLocalSession, isTrue);
  });
}
