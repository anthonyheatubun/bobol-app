import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/database/tables/transactions_table.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/sync/pull_to_sync.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/sync_status_badge.dart';
import '../../../../core/widgets/transaction_row.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../domain/transaction.dart';
import '../providers/transactions_providers.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  Future<void> _onRefresh(WidgetRef ref) => pullToSync(ref);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txs = ref.watch(transactionsProvider);
    final cats = ref.watch(categoriesProvider).asData?.value ?? const [];
    final syncStatus = ref.watch(syncUiStatusProvider);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final groupByCatId = {
      for (final c in cats) c.id: c.groupKey,
    };

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-transactions',
        onPressed: () => context.push('/transactions/add'),
        icon: const Icon(PhosphorIconsRegular.plus),
        label: const Text('Tambah'),
      ),
      body: AppScaffoldBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Transaksi',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Ketuk badge sync untuk detail',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    syncStatus.when(
                      data: (s) => SyncStatusBadge(status: s),
                      loading: () => const SyncStatusBadge.loading(),
                      error: (_, _) => const SyncStatusBadge.loading(),
                    ),
                    IconButton(
                      tooltip: 'Pengaturan',
                      onPressed: () => context.push('/settings'),
                      icon: const Icon(PhosphorIconsRegular.gearSix),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _onRefresh(ref),
                  child: txs.when(
                    loading: () => const ListSkeleton(),
                    error: (e, _) => ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        AppErrorState(
                          error: e,
                          hint: 'Tarik ke bawah untuk coba lagi.',
                          onRetry: () => ref.invalidate(transactionsProvider),
                        ),
                      ],
                    ),
                    data: (items) {
                      if (items.isEmpty) {
                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            AppEmptyState(
                              icon: PhosphorIconsRegular.receipt,
                              title: 'Belum ada transaksi',
                              subtitle: ref.watch(isOfflineSessionProvider)
                                  ? 'Tambah transaksi di perangkat ini.'
                                  : 'Tarik ke bawah untuk sync, atau tambah offline.',
                              action: FilledButton.tonalIcon(
                                onPressed: () =>
                                    context.push('/transactions/add'),
                                icon: const Icon(PhosphorIconsRegular.plus),
                                label: const Text('Tambah transaksi'),
                              ),
                            ),
                          ],
                        );
                      }

                      final sections =
                          <({String label, List<SpendingTransaction> items})>[];
                      String? currentKey;
                      for (final tx in items) {
                        final key = AppDates.day(tx.spentAt);
                        if (currentKey != key) {
                          currentKey = key;
                          sections.add(
                            (label: key, items: <SpendingTransaction>[]),
                          );
                        }
                        sections.last.items.add(tx);
                      }

                      return ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                        itemCount: sections.length,
                        itemBuilder: (context, sectionIndex) {
                          final section = sections[sectionIndex];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (sectionIndex > 0) const Gap(8),
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 4,
                                  bottom: 8,
                                ),
                                child: Text(
                                  section.label,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              ...section.items.map((tx) {
                                final pending =
                                    tx.syncStatus != SyncStatus.synced;
                                final groupKey = tx.categoryId == null
                                    ? null
                                    : groupByCatId[tx.categoryId!];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () => context.push(
                                        '/transactions/add',
                                        extra: tx,
                                      ),
                                      child: TransactionRow(
                                        title: tx.spendingItemName,
                                        amount: tx.amount,
                                        categoryName: tx.categoryName,
                                        groupKey: groupKey,
                                        spentAt: null,
                                        pending: pending,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
