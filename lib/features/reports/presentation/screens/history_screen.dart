import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/utils/date_formatters.dart';
import '../../../../core/utils/user_facing_error.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../providers/reports_providers.dart';
import '../widgets/month_selector.dart';
import '../widgets/series_bar_chart.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(historyProvider);
    await ref.read(historyProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(historyProvider);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat transaksi'),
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
                  onSecondary: isAuthRelatedError(e)
                      ? () => Navigator.of(context).maybePop()
                      : null,
                  secondaryLabel: isAuthRelatedError(e) ? 'Kembali' : null,
                ),
              ],
            ),
            data: (bundle) {
              final data = bundle.data;
              final months = (data['months'] as List<dynamic>? ?? const [])
                  .map((e) => e.toString())
                  .toList();
              final series = data['series'] as List<dynamic>? ?? const [];
              final breakdown = data['breakdown'] as List<dynamic>? ?? const [];
              final txs = (data['transactions'] as List<dynamic>? ?? const [])
                  .toList()
                ..sort(
                  (a, b) => AppDates.compareNewestFirst(
                    (a as Map)['spentAt'],
                    (b as Map)['spentAt'],
                  ),
                );
              final delta = (data['delta'] as num?) ?? 0;
              final deltaPct = (data['deltaPercent'] as num?) ?? 0;
              final seriesValues = series
                  .map(
                    (raw) =>
                        ((raw as Map)['total'] as num?)?.toDouble() ?? 0.0,
                  )
                  .toList();
              final seriesLabels = series
                  .map((raw) => '${(raw as Map)['label'] ?? ''}')
                  .toList();

              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  if (bundle.fromCache) const OfflineCacheBanner(),
                  MonthSelector(months: months.isEmpty ? null : months),
                  const Gap(14),
                  StatHighlightCard(
                    label: 'Total ${AppDates.month(data['month'])}',
                    value: idrFormat.format((data['total'] as num?) ?? 0),
                    icon: PhosphorIconsRegular.clockCounterClockwise,
                    caption:
                        'vs ${AppDates.month(data['prevMonth'])}: ${delta >= 0 ? '+' : ''}${idrFormat.format(delta)} (${deltaPct.toString()}%)',
                    accent: delta > 0 ? scheme.error : scheme.primary,
                  ),
                  const Gap(18),
                  const SectionHeader(
                    title: 'Per minggu',
                    subtitle: 'Tren pengeluaran',
                  ),
                  const Gap(8),
                  SurfaceCard(
                    padding: const EdgeInsets.fromLTRB(12, 18, 12, 10),
                    child: SizedBox(
                      height: 200,
                      child: SeriesBarChart(
                        values: seriesValues,
                        labels: seriesLabels,
                      ),
                    ),
                  ),
                  if (series.isNotEmpty) ...[
                    const Gap(8),
                    SurfaceCard(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: series.map((raw) {
                          final s = raw as Map<String, dynamic>;
                          return ListTile(
                            dense: true,
                            leading: Icon(
                              PhosphorIconsRegular.calendarBlank,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                            title: Text('${s['label']}'),
                            trailing: Text(
                              idrFormat.format((s['total'] as num?) ?? 0),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                  const Gap(18),
                  const SectionHeader(title: 'Breakdown'),
                  const Gap(8),
                  if (breakdown.isEmpty)
                    const SectionEmptyHint(
                      message: 'Belum ada breakdown untuk bulan ini.',
                    )
                  else
                    ...breakdown.take(12).map((raw) {
                      final b = raw as Map<String, dynamic>;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SurfaceCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              IconBadge(
                                icon: PhosphorIconsRegular.chartPieSlice,
                                size: 40,
                              ),
                              const Gap(12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${b['label']}',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (b['sub'] != null)
                                      Text(
                                        '${b['sub']}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Text(
                                idrFormat.format((b['total'] as num?) ?? 0),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const Gap(10),
                  const SectionHeader(title: 'Transaksi (max 50)'),
                  const Gap(8),
                  if (txs.isEmpty)
                    const SectionEmptyHint(
                      message: 'Belum ada transaksi di bulan ini.',
                    )
                  else
                    ...txs.map((raw) {
                      final t = raw as Map<String, dynamic>;
                      final item = t['spendingItem'] as Map<String, dynamic>?;
                      final cat = t['category'] as Map<String, dynamic>?;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SurfaceCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              IconBadge(
                                icon: PhosphorIconsRegular.receipt,
                                size: 40,
                                color: scheme.tertiary,
                              ),
                              const Gap(12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${item?['name'] ?? '-'}',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                    Text(
                                      '${cat?['name'] ?? ''} · ${AppDates.day(t['spentAt'])}'
                                      '${t['note'] != null ? ' · ${t['note']}' : ''}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                idrFormat.format((t['amount'] as num?) ?? 0),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ],
                          ),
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
