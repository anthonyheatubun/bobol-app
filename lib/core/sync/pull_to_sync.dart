import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/core_providers.dart';

/// Push pending + pull masters/expenses from server, then refresh UI providers.
/// No-op di sesi offline (kecuali invalidate ringan untuk UI lokal).
Future<void> pullToSync(WidgetRef ref) async {
  final offline = ref.read(sessionTypeProvider)?.isOffline ?? false;
  if (offline) {
    ref.invalidate(syncUiStatusProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(spendingItemsProvider);
    return;
  }
  await ref.read(syncServiceProvider).trySync();
  ref.invalidate(syncUiStatusProvider);
  ref.invalidate(categoriesProvider);
  ref.invalidate(spendingItemsProvider);
  // StreamProviders for local txs update automatically after DB writes.
}
