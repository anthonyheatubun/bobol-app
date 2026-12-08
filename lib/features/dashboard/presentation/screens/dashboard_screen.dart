import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/sync/pull_to_sync.dart';
import '../../../../core/utils/budget_variance.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/utils/user_facing_error.dart';
import '../../../../core/widgets/sync_status_badge.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/spending_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _onRefresh(WidgetRef ref) async {
    await pullToSync(ref);
    ref.invalidate(dashboardRemoteProvider);
    await ref.read(dashboardRemoteProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dash = ref.watch(dashboardRemoteProvider);
    final syncStatus = ref.watch(syncUiStatusProvider);
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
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
                            'Bobol',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                            ),
                          ),
                          Text(
                            dash.asData?.value.fromCache == true
                                ? 'Cache offline (tarik untuk refresh)'
                                : 'Ringkasan dari server',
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
                  child: dash.when(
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
                          hint: 'Tarik ke bawah untuk sync & muat ulang.',
                          onRetry: () => _onRefresh(ref),
                          onSecondary: isAuthRelatedError(e)
                              ? () => context.push('/login')
                              : null,
                          secondaryLabel:
                              isAuthRelatedError(e) ? 'Login' : null,
                        ),
                      ],
                    ),
                    data: (data) {
                      final capVar = BudgetVariance(
                        planned: data.monthlyCap,
                        realized: data.spent,
                      );
                      final statusColor =
                          budgetHealthColor(context, capVar.health);
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                        children: [
                          if (data.fromCache) const OfflineCacheBanner(),
                          StatHighlightCard(
                            label: data.month.isEmpty
                                ? 'Bulan ini'
                                : AppDates.month(data.month),
                            value: currency.format(data.spent),
                            icon: PhosphorIconsRegular.wallet,
                            accent: statusColor,
                            progress: capVar.progress,
                            caption:
                                'Sisa ${currency.format(data.remaining)} · '
                                '${data.percent.toStringAsFixed(1)}% dari '
                                '${currency.format(data.monthlyCap)} · '
                                '${data.statusLabel.isNotEmpty ? data.statusLabel : capVar.statusLabel}',
                          ),
                          if (data.paceLabel.isNotEmpty) ...[
                            const Gap(12),
                            SurfaceCard(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  IconBadge(
                                    icon: PhosphorIconsRegular.speedometer,
                                    color: statusColor,
                                  ),
                                  const Gap(12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          data.paceLabel,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (data.paceMessage.isNotEmpty) ...[
                                          const Gap(4),
                                          Text(
                                            data.paceMessage,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const Gap(18),
                          const SectionHeader(
                            title: '7 hari terakhir',
                            subtitle: 'Tarik ke bawah untuk sync',
                          ),
                          const Gap(10),
                          SurfaceCard(
                            padding:
                                const EdgeInsets.fromLTRB(12, 18, 12, 10),
                            child: SizedBox(
                              height: 210,
                              child: SpendingChart(
                                dailyTotals: data.dailyTotals,
                              ),
                            ),
                          ),
                          const Gap(18),
                          const SectionHeader(title: 'Breakdown grup'),
                          const Gap(8),
                          if (data.breakdown.isEmpty)
                            const SectionEmptyHint(
                              message: 'Belum ada breakdown untuk bulan ini.',
                            )
                          else
                            ...data.breakdown.map(
                              (b) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: SurfaceCard(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      IconBadge(
                                        icon: PhosphorIconsRegular.chartPieSlice,
                                        size: 40,
                                      ),
                                      const Gap(12),
                                      Expanded(
                                        child: Text(
                                          b.label,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            currency.format(b.total),
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Text(
                                            '${b.percent.toStringAsFixed(1)}%',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          const Gap(10),
                          const SectionHeader(title: 'Terbaru'),
                          const Gap(8),
                          if (data.recent.isEmpty)
                            const SectionEmptyHint(
                              message:
                                  'Belum ada transaksi terbaru bulan ini.',
                            )
                          else
                            ...data.recent.map(
                              (t) => Padding(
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
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              t.name,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              '${t.category} · ${AppDates.day(t.spentAt)}',
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        currency.format(t.amount),
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          const Gap(12),
                          const SectionHeader(title: 'Aksi cepat'),
                          const Gap(10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              QuickActionChip(
                                icon: PhosphorIconsRegular.plusCircle,
                                label: 'Tambah',
                                onTap: () =>
                                    context.push('/transactions/add'),
                              ),
                              QuickActionChip(
                                icon: PhosphorIconsRegular.arrowsClockwise,
                                label: 'Sync',
                                onTap: () => _onRefresh(ref),
                              ),
                              QuickActionChip(
                                icon: PhosphorIconsRegular.notepad,
                                label: 'Plan vs real',
                                onTap: () => context.push('/reports/plan'),
                              ),
                              QuickActionChip(
                                icon: PhosphorIconsRegular.chartPieSlice,
                                label: 'Laporan',
                                onTap: () => context.go('/reports'),
                              ),
                            ],
                          ),
                        ],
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
