import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../domain/transaction.dart';

final transactionsProvider = StreamProvider<List<SpendingTransaction>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchAll();
});

final addTransactionProvider = Provider<AddTransactionController>((ref) {
  return AddTransactionController(ref);
});

class AddTransactionController {
  AddTransactionController(this._ref);

  final Ref _ref;

  Future<void> submit({
    required int amount,
    required String spendingItemId,
    required String spendingItemName,
    String? categoryId,
    String? categoryName,
    required DateTime spentAt,
    String? note,
  }) {
    return _ref.read(transactionRepositoryProvider).add(
          amount: amount,
          spendingItemId: spendingItemId,
          spendingItemName: spendingItemName,
          categoryId: categoryId,
          categoryName: categoryName,
          spentAt: spentAt,
          note: note,
        );
  }
}
