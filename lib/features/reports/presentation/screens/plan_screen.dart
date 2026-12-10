import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/budget_variance.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../providers/reports_providers.dart';
import '../widgets/category_plan_chart.dart';
import '../widgets/month_selector.dart';
import '../widgets/offline_finance_dialogs.dart';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(planProvider);
    await ref.read(planProvider.future);
  }

  Future<void> _offlineActions(BuildContext context, WidgetRef ref) async {
    final month = ref.read(selectedReportMonthProvider);
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(PhosphorIconsRegular.shoppingCart),
              title: const Text('Tambah spend'),
              onTap: () => Navigator.pop(ctx, 'spend'),
            ),
            ListTile(
              leading: const Icon(PhosphorIconsRegular.trendUp),
              title: const Text('Tambah income'),
              onTap: () => Navigator.pop(ctx, 'income'),
            ),
            ListTile(
              leading: const Icon(PhosphorIconsRegular.piggyBank),
              title: const Text('Tambah saving'),
              onTap: () => Navigator.pop(ctx, 'saving'),
            ),
            ListTile(
              leading: const Icon(PhosphorIconsRegular.shieldCheck),
              title: const Text('Buffer'),
              onTap: () => Navigator.pop(ctx, 'buffer'),
            ),
            ListTile(
              leading: const Icon(PhosphorIconsRegular.copy),
              title: const Text('Salin dari bulan lain'),
              onTap: () => Navigator.pop(ctx, 'clone'),
            ),
            const Gap(8),
          ],
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'buffer') {
      final plan = ref.read(planProvider).asData?.value.data['plan'];
      final buffer = plan is Map
          ? ((plan['buffer'] as num?)?.toInt() ?? 0)
          : 0;
      await showOfflineBufferDialog(
        context,
        ref,
        month: month,
        initialBuffer: buffer,
      );
      return;
    }
    if (choice == 'clone') {
      await showOfflineClonePlanDialog(context, ref, toMonth: month);
      return;
    }
    if (choice == 'spend') {
      await showOfflinePlanSpendDialog(context, ref, month: month);
      return;
    }
    await showOfflinePlanLineDialog(
      context,
      ref,
      month: month,
      kind: choice,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(planProvider);
    final offline = ref.watch(isOfflineSessionProvider);
    final scheme = Theme.of(context).colorScheme;
    final month = ref.watch(selectedReportMonthProvider);

    return Scaffold(
      floatingActionButton: offline
          ? FloatingActionButton.extended(
              heroTag: 'fab-plan-offline',
              onPressed: () => _offlineActions(context, ref),
              icon: const Icon(PhosphorIconsRegular.plus),
              label: const Text('Plan'),
            )
          : null,
      appBar: AppBar(
        title: const Text('Budget plan'),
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
            final exists = data['exists'] == true;
            final plan = data['plan'] as Map<String, dynamic>?;
            if (!exists || plan == null) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  if (bundle.fromCache) const OfflineCacheBanner(),
                  const MonthSelector(),
                  AppEmptyState(
                    icon: PhosphorIconsRegular.notepad,
                    title: 'Belum ada plan',
                    subtitle: offline ? null : 'Belum ada budget plan untuk bulan ini.',
                    action: offline
                        ? FilledButton.tonalIcon(
                            onPressed: () => _offlineActions(context, ref),
                            icon: const Icon(PhosphorIconsRegular.plus),
                            label: const Text('Buat plan'),
                          )
                        : null,
                  ),
                ],
              );
            }

            final summary = plan['summary'] as Map<String, dynamic>? ?? {};
            final incomes = plan['incomes'] as List<dynamic>? ?? const [];
            final savings = plan['savings'] as List<dynamic>? ?? const [];
            final spends = plan['spends'] as List<dynamic>? ?? const [];
            final byGroup = plan['spendByGroup'] as List<dynamic>? ?? const [];
            final monthLabel = AppDates.month(plan['month']);

            final spendPlan = (summary['spendPlanned'] as num?) ?? 0;
            final spendReal = (summary['spendRealized'] as num?) ?? 0;
            final savePlan = (summary['savingPlanned'] as num?) ?? 0;
            final saveReal = (summary['savingRealized'] as num?) ?? 0;
            final incomePlan = (summary['incomePlanned'] as num?) ?? 0;
            final incomeReal = (summary['incomeRealized'] as num?) ?? 0;

            final spendVar = BudgetVariance(
              planned: spendPlan,
              realized: spendReal,
            );
            final saveVar = BudgetVariance(
              planned: savePlan,
              realized: saveReal,
              kind: BudgetCompareKind.earn,
            );
            final incomeVar = BudgetVariance(
              planned: incomePlan,
              realized: incomeReal,
              kind: BudgetCompareKind.earn,
            );

            final groupedSpends = <String, List<Map<String, dynamic>>>{};
            for (final raw in spends) {
              final s = Map<String, dynamic>.from(raw as Map);
              final cat = (s['categoryName'] as String?)?.trim();
              final key = (cat == null || cat.isEmpty) ? 'Lainnya' : cat;
              groupedSpends.putIfAbsent(key, () => []).add(s);
            }
            final categoryKeys = groupedSpends.keys.toList()
              ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                if (bundle.fromCache) const OfflineCacheBanner(),
                const MonthSelector(),
                const Gap(14),
                StatHighlightCard(
                  label: 'Spend vs plan · $monthLabel',
                  value: idrFormat.format(spendReal),
                  icon: PhosphorIconsRegular.scales,
                  accent: budgetHealthColor(context, spendVar.health),
                  progress: spendVar.progress,
                  caption:
                      'Plan ${idrFormat.format(spendPlan)} · '
                      '${spendVar.deltaLabel(format: idrFormat.format)} · '
                      '${spendVar.percentOfPlan.toStringAsFixed(0)}% · '
                      '${spendVar.statusLabel}',
                ),
                const Gap(12),
                SummaryPanel(
                  title: 'Ringkasan $monthLabel',
                  metrics: [
                    SummaryMetric(
                      label: 'Income',
                      value: idrFormat.format(incomeReal),
                      icon: PhosphorIconsRegular.trendUp,
                      accent: budgetHealthColor(context, incomeVar.health),
                      caption:
                          '${incomeVar.percentOfPlan.toStringAsFixed(0)}% plan',
                    ),
                    SummaryMetric(
                      label: 'Spend',
                      value: idrFormat.format(spendReal),
                      icon: PhosphorIconsRegular.shoppingCart,
                      accent: budgetHealthColor(context, spendVar.health),
                      caption:
                          '${spendVar.percentOfPlan.toStringAsFixed(0)}% plan',
                    ),
                    SummaryMetric(
                      label: 'Saving',
                      value: idrFormat.format(saveReal),
                      icon: PhosphorIconsRegular.piggyBank,
                      accent: budgetHealthColor(context, saveVar.health),
                      caption:
                          '${saveVar.percentOfPlan.toStringAsFixed(0)}% plan',
                    ),
                    SummaryMetric(
                      label: 'Buffer',
                      value: idrFormat.format(
                        (summary['buffer'] as num?) ??
                            (plan['buffer'] as num?) ??
                            0,
                      ),
                      icon: PhosphorIconsRegular.shieldCheck,
                    ),
                  ],
                ),
                const Gap(18),
                const SectionHeader(title: 'Per kategori'),
                const Gap(10),
                CategoryPlanChart(
                  points: [
                    for (final cat in categoryKeys)
                      CategoryPlanPoint(
                        label: cat,
                        planned: groupedSpends[cat]!.fold<double>(
                          0,
                          (sum, e) =>
                              sum + ((e['planned'] as num?)?.toDouble() ?? 0),
                        ),
                        realized: groupedSpends[cat]!.fold<double>(
                          0,
                          (sum, e) =>
                              sum + ((e['realized'] as num?)?.toDouble() ?? 0),
                        ),
                      ),
                  ],
                ),
                const Gap(18),
                const SectionHeader(title: 'Spend per grup'),
                const Gap(8),
                if (byGroup.isEmpty)
                  const SectionEmptyHint(message: 'Belum ada data grup spend.')
                else
                  ...byGroup.map((raw) {
                    final g = raw as Map<String, dynamic>;
                    return PlanVsRealRow(
                      title: '${g['label']}',
                      planned: (g['planned'] as num?) ?? 0,
                      realized: (g['realized'] as num?) ?? 0,
                      icon: PhosphorIconsRegular.squaresFour,
                    );
                  }),
                const Gap(8),
                const SectionHeader(title: 'Baris income'),
                const Gap(8),
                if (incomes.isEmpty)
                  const SectionEmptyHint(message: 'Belum ada baris income.')
                else
                  ...incomes.map((raw) {
                    final i = raw as Map<String, dynamic>;
                    final row = PlanVsRealRow(
                      title: '${i['name']}',
                      planned: (i['planned'] as num?) ?? 0,
                      realized: (i['realized'] as num?) ?? 0,
                      kind: BudgetCompareKind.earn,
                      icon: PhosphorIconsRegular.trendUp,
                    );
                    if (!offline || i['id'] == null) return row;
                    return InkWell(
                      onTap: () => showOfflinePlanLineDialog(
                        context,
                        ref,
                        month: month,
                        kind: 'income',
                        id: '${i['id']}',
                        initialName: '${i['name']}',
                        initialPlanned: (i['planned'] as num?)?.toInt(),
                        initialRealized: (i['realized'] as num?)?.toInt(),
                      ),
                      child: row,
                    );
                  }),
                const Gap(8),
                const SectionHeader(title: 'Baris saving'),
                const Gap(8),
                if (savings.isEmpty)
                  const SectionEmptyHint(message: 'Belum ada baris saving.')
                else
                  ...savings.map((raw) {
                    final s = raw as Map<String, dynamic>;
                    final row = PlanVsRealRow(
                      title: '${s['name']}',
                      planned: (s['planned'] as num?) ?? 0,
                      realized: (s['realized'] as num?) ?? 0,
                      kind: BudgetCompareKind.earn,
                      icon: PhosphorIconsRegular.piggyBank,
                    );
                    if (!offline || s['id'] == null) return row;
                    return InkWell(
                      onTap: () => showOfflinePlanLineDialog(
                        context,
                        ref,
                        month: month,
                        kind: 'saving',
                        id: '${s['id']}',
                        initialName: '${s['name']}',
                        initialPlanned: (s['planned'] as num?)?.toInt(),
                        initialRealized: (s['realized'] as num?)?.toInt(),
                      ),
                      child: row,
                    );
                  }),
                const Gap(8),
                const SectionHeader(title: 'Spend'),
                const Gap(8),
                if (categoryKeys.isEmpty)
                  const SectionEmptyHint(
                    message: 'Belum ada spend plan.',
                  )
                else
                  ...categoryKeys.expand((cat) {
                    final items = groupedSpends[cat]!;
                    items.sort((a, b) {
                      final ra = (a['realized'] as num?) ?? 0;
                      final rb = (b['realized'] as num?) ?? 0;
                      return rb.compareTo(ra);
                    });
                    final plannedSum = items.fold<num>(
                      0,
                      (sum, e) => sum + ((e['planned'] as num?) ?? 0),
                    );
                    final realizedSum = items.fold<num>(
                      0,
                      (sum, e) => sum + ((e['realized'] as num?) ?? 0),
                    );
                    final catVar = BudgetVariance(
                      planned: plannedSum,
                      realized: realizedSum,
                    );
                    // Expand only categories that are already "bobol".
                    final expand = catVar.health == BudgetHealth.bobol;

                    return [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8, top: 4),
                        child: SurfaceCard(
                          padding: EdgeInsets.zero,
                          child: Theme(
                            data: Theme.of(context).copyWith(
                              dividerColor: Colors.transparent,
                            ),
                            child: ExpansionTile(
                              initiallyExpanded: expand,
                              shape: const Border(),
                              collapsedShape: const Border(),
                              leading: IconBadge(
                                icon: PhosphorIconsRegular.folder,
                                size: 40,
                                color:
                                    budgetHealthColor(context, catVar.health),
                              ),
                              title: Text(
                                cat,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              subtitle: Text(
                                '${items.length} item · '
                                '${catVar.deltaLabel(format: idrFormat.format)} · '
                                '${catVar.statusLabel}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                              trailing: Text(
                                idrFormat.format(realizedSum),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 8),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: catVar.progress,
                                      minHeight: 6,
                                      backgroundColor: budgetHealthColor(
                                        context,
                                        catVar.health,
                                      ).withValues(alpha: 0.14),
                                      color: budgetHealthColor(
                                        context,
                                        catVar.health,
                                      ),
                                    ),
                                  ),
                                ),
                                for (final s in items) ...[
                                  Builder(
                                    builder: (context) {
                                      final line = BudgetVariance(
                                        planned: (s['planned'] as num?) ?? 0,
                                        realized: (s['realized'] as num?) ?? 0,
                                      );
                                      return ListTile(
                                        dense: true,
                                        onTap: !offline || s['id'] == null
                                            ? null
                                            : () => showOfflinePlanSpendDialog(
                                                  context,
                                                  ref,
                                                  month: month,
                                                  id: '${s['id']}',
                                                  spendingItemId:
                                                      '${s['spendingItemId']}',
                                                  initialPlanned:
                                                      (s['planned'] as num?)
                                                          ?.toInt(),
                                                ),
                                        leading: Icon(
                                          PhosphorIconsRegular.tag,
                                          size: 18,
                                          color: budgetHealthColor(
                                            context,
                                            line.health,
                                          ),
                                        ),
                                        title: Text(
                                          '${s['name']}',
                                          style: TextStyle(
                                            color: scheme.onSurface,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        subtitle: Text(
                                          'Plan ${idrFormat.format((s['planned'] as num?) ?? 0)}'
                                          ' · ${line.statusLabel}',
                                          style: TextStyle(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                        trailing: Text(
                                          idrFormat.format(
                                            (s['realized'] as num?) ?? 0,
                                          ),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                                const Gap(4),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ];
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
