import 'package:bobol_app/core/auth/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
