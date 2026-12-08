import 'package:bobol_app/core/providers/core_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ThemeModeController persists selection', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = ThemeModeController(prefs);

    expect(controller.state, ThemeMode.system);

    await controller.setMode(ThemeMode.dark);
    expect(controller.state, ThemeMode.dark);
    expect(prefs.getString(SettingsKeys.themeMode), 'dark');

    final restored = ThemeModeController(prefs);
    expect(restored.state, ThemeMode.dark);
  });
}
