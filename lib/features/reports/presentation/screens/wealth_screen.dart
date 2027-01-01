import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../providers/reports_providers.dart';
import '../widgets/asset_dialogs.dart';
import '../widgets/month_selector.dart';
import '../widgets/offline_finance_dialogs.dart';

class WealthScreen extends ConsumerWidget {
  const WealthScreen({super.key});

  Color _statusColor(BuildContext context, String? status) {
    final scheme = Theme.of(context).colorScheme;
    return switch (status) {
      'BERHASIL' => scheme.primary,
      'KEBOCORAN' => scheme.error,
      _ => scheme.tertiary,
    };
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(wealthProvider);
    await ref.read(wealthProvider.future);
  }

  Future<void> _addAsset(BuildContext context, WidgetRef ref) async {
    final offline = ref.read(isOfflineSessionProvider);
    if (offline) {
      await showOfflineAssetDialog(context, ref);
      return;
    }
    await showAssetFormDialog(context, ref);
  }

  Future<void> _onlineAssetMenu(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> a,
    String month,
  ) async {
    final id = '${a['id']}';
    final name = '${a['name']}';
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(PhosphorIconsRegular.currencyCircleDollar),
              title: const Text('Isi nilai bulan ini'),
              onTap: () => Navigator.pop(ctx, 'month'),
            ),
            ListTile(
              leading: const Icon(PhosphorIconsRegular.pencilSimple),
              title: const Text('Edit aset'),
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
            ListTile(
              leading: const Icon(PhosphorIconsRegular.trash),
              title: Text(
                'Nonaktifkan aset',
                style: TextStyle(color: Theme.of(ctx).colorScheme.error),
              ),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
            const Gap(8),
          ],
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'month') {
      final opening = (a['opening'] as num?)?.toInt() ?? 0;
      await showAssetMonthDialog(
        context,
        ref,
        month: month,
        assetId: id,
        assetName: name,
        openingAuto: (a['openingAuto'] as num?)?.toInt() ?? opening,
        opening: opening,
        penambah: (a['penambah'] as num?)?.toInt() ?? 0,
        closing: (a['closing'] as num?)?.toInt(),
      );
      return;
    }
    if (choice == 'edit') {
      await showAssetFormDialog(
        context,
        ref,
        assetId: id,
        initialName: name,
        initialType: '${a['type'] ?? 'CASH'}',
        showBalance: false,
      );
      return;
    }
    if (choice == 'delete') {
      final ok = await confirmDeactivateAsset(context, name);
      if (!ok || !context.mounted) return;
      try {
        await ref.read(assetsApiProvider).delete(id);
        invalidateAssetViews(ref);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Aset dinonaktifkan')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(assetApiError(e))),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(wealthProvider);
    final offline = ref.watch(isOfflineSessionProvider);
    final month = ref.watch(selectedReportMonthProvider);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-wealth-asset',
        onPressed: () => _addAsset(context, ref),
        icon: const Icon(PhosphorIconsRegular.plus),
        label: const Text('Tambah aset'),
      ),
      appBar: AppBar(
        title: const Text('Data kekayaan'),
        actions: [
          if (!offline)
            IconButton(
              tooltip: 'Kelola aset',
              onPressed: () => context.push('/reports/assets'),
              icon: const Icon(PhosphorIconsRegular.vault),
            ),
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => _refresh(ref),
            icon: const Icon(PhosphorIconsRegular.arrowsClockwise),
          ),
        ],
      ),
      body: AppScaffoldBackground(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: async.when(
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
                  onRetry: () => _refresh(ref),
                ),
              ],
            ),
            data: (bundle) {
              final data = bundle.data;
              final totals = data['totals'] as Map<String, dynamic>? ?? {};
              final assets = data['assets'] as List<dynamic>? ?? const [];
              final statusColor =
                  _statusColor(context, totals['status']?.toString());
              final closing = (totals['closing'] as num?) ?? 0;
              final opening = (totals['opening'] as num?) ?? 0;
              final expected = opening + ((totals['penambah'] as num?) ?? 0);
              final selisih =
                  (totals['selisih'] as num?) ?? (closing - expected);

              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                children: [
                  if (bundle.fromCache) const OfflineCacheBanner(),
                  const MonthSelector(),
                  const Gap(14),
                  StatHighlightCard(
                    label: 'Closing ${AppDates.month(data['month'])}',
                    value: idrFormat.format(closing),
                    icon: PhosphorIconsRegular.vault,
                    accent: statusColor,
                    caption:
                        '${totals['statusLabel'] ?? '-'} · '
                        'selisih ${selisih >= 0 ? '+' : ''}${idrFormat.format(selisih)}',
                  ),
                  const Gap(12),
                  SummaryPanel(
                    title: 'Ringkasan ${AppDates.month(data['month'])}',
                    subtitle: '${totals['statusLabel'] ?? '-'}',
                    metrics: [
                      SummaryMetric(
                        label: 'Opening',
                        value: idrFormat.format(opening),
                        icon: PhosphorIconsRegular.doorOpen,
                        accent: scheme.primary,
                      ),
                      SummaryMetric(
                        label: 'Penambah',
                        value:
                            idrFormat.format((totals['penambah'] as num?) ?? 0),
                        icon: PhosphorIconsRegular.plusCircle,
                        accent: scheme.secondary,
                      ),
                      SummaryMetric(
                        label: 'Untung/Rugi',
                        value: idrFormat
                            .format((totals['untungRugi'] as num?) ?? 0),
                        icon: PhosphorIconsRegular.chartLineUp,
                        accent: scheme.tertiary,
                      ),
                      SummaryMetric(
                        label: 'Closing',
                        value: idrFormat.format(closing),
                        icon: PhosphorIconsRegular.vault,
                        accent: statusColor,
                      ),
                      SummaryMetric(
                        label: 'Selisih',
                        value: idrFormat.format(selisih),
                        icon: PhosphorIconsRegular.scales,
                        accent: statusColor,
                        caption: '${totals['statusLabel'] ?? ''}',
                      ),
                    ],
                  ),
                  const Gap(16),
                  const SectionHeader(title: 'Aset'),
                  const Gap(8),
                      if (assets.isEmpty)
                        SectionEmptyHint(
                          message: 'Belum ada aset. Tambah lewat tombol +.',
                        )
                      else
                        ...assets.map((raw) {
                          final a = Map<String, dynamic>.from(raw as Map);
                          final color =
                              _statusColor(context, a['status']?.toString());
                          final card = SurfaceCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                IconBadge(
                                  icon: PhosphorIconsRegular.vault,
                                  size: 40,
                                  color: color,
                                ),
                                const Gap(12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${a['name']}',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                      Text(
                                        '${a['typeLabel']} · buka ${idrFormat.format((a['opening'] as num?) ?? 0)}'
                                        ' · +${idrFormat.format((a['penambah'] as num?) ?? 0)}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      idrFormat.format(
                                        (a['actual'] as num?) ?? 0,
                                      ),
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                    Text(
                                      '${a['statusLabel']}',
                                      style: TextStyle(
                                        color: color,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () async {
                                if (!offline) {
                                  await _onlineAssetMenu(
                                    context,
                                    ref,
                                    a,
                                    month,
                                  );
                                  return;
                                }
                                final choice =
                                    await showModalBottomSheet<String>(
                                  context: context,
                                  showDragHandle: true,
                                  builder: (ctx) => SafeArea(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ListTile(
                                          leading: const Icon(
                                            PhosphorIconsRegular
                                                .currencyCircleDollar,
                                          ),
                                          title: const Text(
                                            'Isi nilai bulan ini',
                                          ),
                                          onTap: () =>
                                              Navigator.pop(ctx, 'month'),
                                        ),
                                        ListTile(
                                          leading: const Icon(
                                            PhosphorIconsRegular.pencilSimple,
                                          ),
                                          title: const Text('Edit aset'),
                                          onTap: () =>
                                              Navigator.pop(ctx, 'edit'),
                                        ),
                                        const Gap(8),
                                      ],
                                    ),
                                  ),
                                );
                                if (!context.mounted || choice == null) return;
                                if (choice == 'edit') {
                                  await showOfflineAssetDialog(
                                    context,
                                    ref,
                                    assetId: '${a['id']}',
                                    initialName: '${a['name']}',
                                    initialTypeKey:
                                        '${a['typeKey'] ?? 'BANK'}',
                                  );
                                  return;
                                }
                                await showOfflineAssetMonthDialog(
                                  context,
                                  ref,
                                  month: month,
                                  assetId: '${a['id']}',
                                  assetName: '${a['name']}',
                                  entryId: a['entryId']?.toString(),
                                  opening:
                                      (a['opening'] as num?)?.toInt() ?? 0,
                                  penambah:
                                      (a['penambah'] as num?)?.toInt() ?? 0,
                                  actual: (a['actual'] as num?)?.toInt() ?? 0,
                                );
                              },
                              child: card,
                            ),
                          );
                        }),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
