import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bobol_app/core/providers/core_providers.dart';
import 'package:bobol_app/features/reports/presentation/providers/reports_providers.dart';
import 'package:bobol_app/features/reports/presentation/screens/assets_screen.dart';

void main() {
  testWidgets('AssetsScreen lists active and inactive assets', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOfflineSessionProvider.overrideWithValue(false),
          assetsListProvider.overrideWith(
            (ref) async => [
              {
                'id': 'a1',
                'name': 'Cash',
                'type': 'CASH',
                'typeLabel': 'Cash',
                'balance': 11500000,
                'active': true,
              },
              {
                'id': 'a0',
                'name': 'Cash BCA',
                'type': 'CASH',
                'typeLabel': 'Cash',
                'balance': 0,
                'active': false,
              },
            ],
          ),
        ],
        child: const MaterialApp(home: AssetsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aktif'), findsOneWidget);
    expect(find.text('Nonaktif'), findsOneWidget);
    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('Cash BCA'), findsOneWidget);
    expect(find.text('Aktifkan'), findsOneWidget);
  });

  testWidgets('tapping an active asset opens the management sheet',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOfflineSessionProvider.overrideWithValue(false),
          assetsListProvider.overrideWith(
            (ref) async => [
              {
                'id': 'a1',
                'name': 'Cash',
                'type': 'CASH',
                'typeLabel': 'Cash',
                'balance': 11500000,
                'active': true,
              },
            ],
          ),
        ],
        child: const MaterialApp(home: AssetsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();

    expect(find.text('Edit aset'), findsOneWidget);
    expect(find.text('Nonaktifkan aset'), findsOneWidget);
  });
}
