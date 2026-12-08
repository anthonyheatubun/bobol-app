import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../providers/reports_providers.dart';
import '../widgets/month_selector.dart';

class EvaluasiScreen extends ConsumerWidget {
  const EvaluasiScreen({super.key});

  Color _statusColor(BuildContext context, Object? status) {
    final scheme = Theme.of(context).colorScheme;
    final key = (status ?? '').toString().toUpperCase();
    if (key.contains('BOBOL') || key.contains('BURUK')) return scheme.error;
    if (key.contains('MEPET') || key.contains('WASPADA')) return scheme.tertiary;
    if (key.contains('AMAN') || key.contains('STABIL')) return scheme.primary;
    return scheme.secondary;
  }

  IconData _statusIcon(Object? status) {
    final key = (status ?? '').toString().toUpperCase();
    if (key.contains('BOBOL') || key.contains('BURUK')) {
      return PhosphorIconsRegular.warning;
    }
    if (key.contains('MEPET') || key.contains('WASPADA')) {
      return PhosphorIconsRegular.warningCircle;
    }
    return PhosphorIconsRegular.shieldCheck;
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(evaluasiProvider);
    await ref.read(evaluasiProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(evaluasiProvider);
    final range = ref.watch(evaluasiRangeProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evaluasi'),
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
            final summary = data['summary'] as Map<String, dynamic>? ?? {};
            final trend = (data['spendingTrend'] as List<dynamic>? ?? const [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList()
              ..sort(
                (a, b) => AppDates.compareNewestFirst(a['month'], b['month']),
              );
            final leaks = (data['leaks'] as List<dynamic>? ?? const [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
            final worst = (data['worstMonths'] as List<dynamic>? ?? const [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList()
              ..sort(
                (a, b) => AppDates.compareNewestFirst(a['month'], b['month']),
              );

            final verdict = '${summary['verdictLabel'] ?? '-'}';
            final verdictColor = _statusColor(context, verdict);
            final aman = (summary['monthsAman'] as num?)?.toInt() ?? 0;
            final mepet = (summary['monthsMepet'] as num?)?.toInt() ?? 0;
            final bobol = (summary['monthsBobol'] as num?)?.toInt() ?? 0;
            final savingAchieve =
                (summary['savingAchievePct'] as num?)?.toDouble() ?? 0;

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                if (bundle.fromCache) const OfflineCacheBanner(),
                const MonthSelector(),
                const Gap(14),
                StatHighlightCard(
                  label: 'Saving achieve',
                  value: '${savingAchieve.toStringAsFixed(0)}%',
                  icon: PhosphorIconsRegular.piggyBank,
                  accent: verdictColor,
                  progress: (savingAchieve / 100).clamp(0, 1),
                  caption: verdict,
                ),
                const Gap(12),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 3, label: Text('3 bln')),
                    ButtonSegment(value: 6, label: Text('6 bln')),
                    ButtonSegment(value: 12, label: Text('12 bln')),
                  ],
                  selected: {range},
                  onSelectionChanged: (s) {
                    ref.read(evaluasiRangeProvider.notifier).state = s.first;
                  },
                ),
                const Gap(16),
                SurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBadge(
                            icon: _statusIcon(verdict),
                            color: verdictColor,
                            size: 52,
                          ),
                          const Gap(14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Verdict',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  verdict,
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.onSurface,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Gap(14),
                      Row(
                        children: [
                          Expanded(
                            child: _StatusChip(
                              label: 'Aman',
                              value: '$aman',
                              color: scheme.primary,
                            ),
                          ),
                          const Gap(8),
                          Expanded(
                            child: _StatusChip(
                              label: 'Mepet',
                              value: '$mepet',
                              color: scheme.tertiary,
                            ),
                          ),
                          const Gap(8),
                          Expanded(
                            child: _StatusChip(
                              label: 'Bobol',
                              value: '$bobol',
                              color: scheme.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Gap(12),
                SummaryPanel(
                  title: 'Metrik $range bulan',
                  subtitle: 'Rata-rata & saving',
                  metrics: [
                    SummaryMetric(
                      label: 'Avg spent',
                      value: idrFormat.format(
                        (summary['avgSpent'] as num?) ?? 0,
                      ),
                      icon: PhosphorIconsRegular.wallet,
                      accent: scheme.primary,
                    ),
                    SummaryMetric(
                      label: 'Saving rate',
                      value: '${summary['savingRate'] ?? '-'}%',
                      icon: PhosphorIconsRegular.percent,
                      accent: scheme.secondary,
                    ),
                    SummaryMetric(
                      label: 'Saving achieve',
                      value: '${summary['savingAchievePct'] ?? '-'}%',
                      icon: PhosphorIconsRegular.target,
                      accent: scheme.tertiary,
                    ),
                  ],
                ),
                const Gap(18),
                SectionHeader(
                  title: 'Tren pengeluaran',
                  subtitle: 'Terbaru di atas · ${trend.length} bulan',
                ),
                const Gap(8),
                if (trend.isEmpty)
                  const SectionEmptyHint(
                    message: 'Belum ada tren pengeluaran di rentang ini.',
                  )
                else
                  ...trend.map((t) {
                  final color = _statusColor(
                    context,
                    t['status'] ?? t['statusLabel'],
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          IconBadge(
                            icon: _statusIcon(t['status'] ?? t['statusLabel']),
                            size: 40,
                            color: color,
                          ),
                          const Gap(12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppDates.month(t['month']),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const Gap(2),
                                Text(
                                  '${t['statusLabel'] ?? '-'} · ${t['percent'] ?? 0}% cap',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            idrFormat.format((t['spent'] as num?) ?? 0),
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
                const Gap(10),
                const SectionHeader(title: 'Bulan terburuk'),
                const Gap(8),
                if (worst.isEmpty)
                  SurfaceCard(
                    child: Text(
                      'Belum ada bulan buruk di rentang ini',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  ...worst.map((w) {
                    final color = _statusColor(
                      context,
                      w['status'] ?? w['statusLabel'],
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SurfaceCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            IconBadge(
                              icon: PhosphorIconsRegular.warning,
                              size: 40,
                              color: color,
                            ),
                            const Gap(12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppDates.month(w['month']),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  Text(
                                    '${w['statusLabel'] ?? '-'}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: color,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              idrFormat.format((w['spent'] as num?) ?? 0),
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
                const Gap(10),
                const SectionHeader(title: 'Kebocoran item'),
                const Gap(8),
                if (leaks.isEmpty)
                  SurfaceCard(
                    child: Row(
                      children: [
                        IconBadge(
                          icon: PhosphorIconsRegular.checkCircle,
                          color: scheme.primary,
                        ),
                        const Gap(12),
                        Expanded(
                          child: Text(
                            'Tidak ada item over-budget di rentang ini',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...leaks.map((l) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SurfaceCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            IconBadge(
                              icon: PhosphorIconsRegular.drop,
                              size: 40,
                              color: scheme.error,
                            ),
                            const Gap(12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${l['name']}',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  Text(
                                    '${l['groupLabel']} · over ${l['monthsOver']}/${l['monthsPresent']} bln',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              idrFormat.format((l['totalOver'] as num?) ?? 0),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.error,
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

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const Gap(2),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
