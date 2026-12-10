import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../providers/reports_providers.dart';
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

  Future<void> _offlineMenu(BuildContext context, WidgetRef ref) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(PhosphorIconsRegular.vault),
              title: const Text('Tambah aset'),
              onTap: () => Navigator.pop(ctx, 'add'),
            ),
            const Gap(8),
          ],
        ),
      ),
    );
    if (!context.mounted || choice != 'add') return;
    await showOfflineAssetDialog(context, ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(wealthProvider);
    final offline = ref.watch(isOfflineSessionProvider);
    final month = ref.watch(selectedReportMonthProvider);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: offline
          ? FloatingActionButton.extended(
              heroTag: 'fab-wealth-offline',
              onPressed: () => _offlineMenu(context, ref),
              icon: const Icon(PhosphorIconsRegular.plus),
              label: const Text('Tambah aset'),
            )
          : null,
      appBar: AppBar(
        title: const Text('Data kekayaan'),
        actions: [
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
                  if (offline)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Mode offline — ketuk aset untuk isi nilai bulan ini.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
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
                      message: offline
                          ? 'Belum ada aset. Tambah lewat tombol +.'
                          : 'Belum ada data aset untuk bulan ini.',
                    )
                  else
                    ...assets.map((raw) {
                      final a = raw as Map<String, dynamic>;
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
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                  idrFormat.format((a['actual'] as num?) ?? 0),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                Text(
                                  '${a['statusLabel']}',
                                  style: TextStyle(color: color, fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                      if (!offline) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: card,
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () async {
                            final choice = await showModalBottomSheet<String>(
                              context: context,
                              showDragHandle: true,
                              builder: (ctx) => SafeArea(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ListTile(
                                      leading: const Icon(
                                        PhosphorIconsRegular.currencyCircleDollar,
                                      ),
                                      title: const Text('Isi nilai bulan ini'),
                                      onTap: () => Navigator.pop(ctx, 'month'),
                                    ),
                                    ListTile(
                                      leading: const Icon(
                                        PhosphorIconsRegular.pencilSimple,
                                      ),
                                      title: const Text('Edit aset'),
                                      onTap: () => Navigator.pop(ctx, 'edit'),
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
