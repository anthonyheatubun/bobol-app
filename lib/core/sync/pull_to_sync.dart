import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/core_providers.dart';

/// Push pending + pull masters/expenses from server, then refresh UI providers.
Future<void> pullToSync(WidgetRef ref) async {
  await ref.read(syncServiceProvider).trySync();
  ref.invalidate(syncUiStatusProvider);
  ref.invalidate(categoriesProvider);
  ref.invalidate(spendingItemsProvider);
  // StreamProviders for local txs update automatically after DB writes.
}
