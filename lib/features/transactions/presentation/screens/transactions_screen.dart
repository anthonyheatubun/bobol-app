import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/database/tables/transactions_table.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/sync/pull_to_sync.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/sync_status_badge.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../providers/transactions_providers.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  Future<void> _onRefresh(WidgetRef ref) => pullToSync(ref);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txs = ref.watch(transactionsProvider);
    final syncStatus = ref.watch(syncUiStatusProvider);
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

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
                            'Tarik untuk sync dari server',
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
                    loading: () => ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 160),
                        Center(child: CircularProgressIndicator()),
                      ],
                    ),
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
                              subtitle:
                                  'Tarik ke bawah untuk pull dari server, atau tambah offline.',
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

                      return ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const Gap(10),
                        itemBuilder: (context, index) {
                          final tx = items[index];
                          final pending = tx.syncStatus != SyncStatus.synced;
                          return Semantics(
                            label:
                                '${tx.spendingItemName}, ${currency.format(tx.amount)}'
                                '${pending ? ', menunggu sync' : ', tersinkron'}',
                            child: SurfaceCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  IconBadge(
                                    icon: pending
                                        ? PhosphorIconsRegular.cloudArrowUp
                                        : PhosphorIconsRegular.checkCircle,
                                    color: pending
                                        ? scheme.tertiary
                                        : scheme.primary,
                                  ),
                                  const Gap(14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tx.spendingItemName,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const Gap(2),
                                        Text(
                                          '${tx.categoryName.isEmpty ? 'Item' : tx.categoryName}'
                                          ' · ${AppDates.day(tx.spentAt)}'
                                          '${pending ? ' · menunggu sync' : ''}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    currency.format(tx.amount),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
