import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../providers/dashboard_provider.dart';

class SpendingChart extends StatelessWidget {
  const SpendingChart({super.key, required this.days});

  /// Oldest → newest (hari ini di paling kanan).
  final List<DashboardDayTotal> days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');
    final totals = days.map((d) => d.total).toList();

    if (days.isEmpty || totals.every((v) => v == 0)) {
      return Center(
        child: Text(
          'Belum ada pengeluaran 7 hari terakhir',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
        ),
      );
    }

    final maxY = totals.reduce((a, b) => a > b ? a : b) * 1.2;
    final total = totals.fold<double>(0, (a, b) => a + b);

    return Semantics(
      label: 'Grafik pengeluaran 7 hari. Total ${currency.format(total)}',
      child: BarChart(
        BarChartData(
          maxY: maxY == 0 ? 1 : maxY,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => scheme.inverseSurface,
              tooltipPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              tooltipBorderRadius: BorderRadius.circular(10),
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final i = group.x;
                final label = (i >= 0 && i < days.length)
                    ? days[i].weekdayLabel
                    : '';
                return BarTooltipItem(
                  '$label\n${currency.format(rod.toY)}',
                  TextStyle(
                    color: scheme.onInverseSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= days.length) {
                    return const SizedBox.shrink();
                  }
                  final isToday = i == days.length - 1;
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      days[i].weekdayLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                isToday ? FontWeight.w800 : FontWeight.w600,
                          ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < days.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: days[i].total,
                    width: 14,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(6)),
                    color: i == days.length - 1
                        ? scheme.primary
                        : scheme.primary.withValues(alpha: 0.75),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
