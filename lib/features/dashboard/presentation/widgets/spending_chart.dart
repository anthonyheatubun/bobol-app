import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SpendingChart extends StatelessWidget {
  const SpendingChart({super.key, required this.dailyTotals});

  /// Map of day-index (0 = oldest in window) → total amount.
  final List<double> dailyTotals;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    if (dailyTotals.every((v) => v == 0)) {
      return Center(
        child: Text(
          'Belum ada pengeluaran 7 hari terakhir',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
        ),
      );
    }

    final maxY = dailyTotals.reduce((a, b) => a > b ? a : b) * 1.2;
    final total = dailyTotals.fold<double>(0, (a, b) => a + b);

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
              return BarTooltipItem(
                currency.format(rod.toY),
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
                const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
                final i = value.toInt();
                if (i < 0 || i >= labels.length || i >= dailyTotals.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    labels[i],
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < dailyTotals.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: dailyTotals[i],
                  width: 14,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(6)),
                  color: scheme.primary,
                ),
              ],
            ),
        ],
      ),
    ),
    );
  }
}
