import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/sync/pull_to_sync.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/sync_status_badge.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../providers/reports_providers.dart';
import '../widgets/month_selector.dart';

class ReportsHubScreen extends ConsumerWidget {
  const ReportsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncStatus = ref.watch(syncUiStatusProvider);
    final scheme = Theme.of(context).colorScheme;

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
                            'Laporan',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            AppDates.month(
                              ref.watch(selectedReportMonthProvider),
                            ),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant),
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
                  onRefresh: () => pullToSync(ref),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                    children: [
                      const MonthSelector(),
                      const Gap(16),
                      MenuTileCard(
                        icon: PhosphorIconsRegular.clockCounterClockwise,
                        title: 'Riwayat',
                        onTap: () => context.push('/reports/history'),
                      ),
                      const Gap(10),
                      MenuTileCard(
                        icon: PhosphorIconsRegular.notepad,
                        title: 'Budget plan',
                        color: scheme.tertiary,
                        onTap: () => context.push('/reports/plan'),
                      ),
                      const Gap(10),
                      MenuTileCard(
                        icon: PhosphorIconsRegular.piggyBank,
                        title: 'Kekayaan',
                        color: scheme.secondary,
                        onTap: () => context.push('/reports/wealth'),
                      ),
                      const Gap(10),
                      MenuTileCard(
                        icon: PhosphorIconsRegular.chartLineUp,
                        title: 'Evaluasi',
                        onTap: () => context.push('/reports/evaluasi'),
                      ),
                    ],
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
