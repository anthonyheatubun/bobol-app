import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/utils/budget_variance.dart';
import '../../../../core/widgets/ui_kit.dart';

class CategoryPlanPoint {
  const CategoryPlanPoint({
    required this.label,
    required this.planned,
    required this.realized,
  });

  final String label;
  final double planned;
  final double realized;
}

/// Visual plan vs realisasi per kategori: batang ganda + status aman/mepet/bobol.
class CategoryPlanChart extends StatelessWidget {
  const CategoryPlanChart({super.key, required this.points});

  final List<CategoryPlanPoint> points;

  static final _idr = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (points.isEmpty) {
      return const SectionEmptyHint(
        message: 'Belum ada kategori spending untuk divisualkan.',
      );
    }

    final sorted = [...points]..sort((a, b) {
        final va = BudgetVariance(planned: a.planned, realized: a.realized);
        final vb = BudgetVariance(planned: b.planned, realized: b.realized);
        final rank = _healthRank(vb.health).compareTo(_healthRank(va.health));
        if (rank != 0) return rank;
        return vb.ratio.compareTo(va.ratio);
      });

    final maxValue = sorted.fold<double>(0, (m, p) {
      final local = p.planned > p.realized ? p.planned : p.realized;
      return local > m ? local : m;
    });

    var bobol = 0;
    var mepet = 0;
    var aman = 0;
    for (final p in sorted) {
      switch (BudgetVariance(planned: p.planned, realized: p.realized).health) {
        case BudgetHealth.bobol:
          bobol++;
        case BudgetHealth.mepet:
          mepet++;
        case BudgetHealth.aman:
          aman++;
        case BudgetHealth.empty:
          break;
      }
    }

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Plan vs realisasi per kategori',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(PhosphorIconsRegular.chartBar, size: 18),
            ],
          ),
          const Gap(6),
          Text(
            'Urut dari paling berisiko. Batang pudar = plan, batang penuh = realisasi.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const Gap(12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatusChip(
                label: 'Bobol $bobol',
                color: budgetHealthColor(context, BudgetHealth.bobol),
              ),
              _StatusChip(
                label: 'Mepet $mepet',
                color: budgetHealthColor(context, BudgetHealth.mepet),
              ),
              _StatusChip(
                label: 'Aman $aman',
                color: budgetHealthColor(context, BudgetHealth.aman),
              ),
            ],
          ),
          const Gap(10),
          Row(
            children: [
              _LegendDot(color: scheme.outlineVariant, label: 'Plan'),
              const Gap(14),
              _LegendDot(color: scheme.primary, label: 'Realisasi'),
            ],
          ),
          const Gap(14),
          for (final point in sorted) ...[
            _CategoryBars(
              point: point,
              maxValue: maxValue <= 0 ? 1 : maxValue,
            ),
            const Gap(14),
          ],
        ],
      ),
    );
  }

  static int _healthRank(BudgetHealth health) => switch (health) {
        BudgetHealth.bobol => 3,
        BudgetHealth.mepet => 2,
        BudgetHealth.aman => 1,
        BudgetHealth.empty => 0,
      };
}

class _CategoryBars extends StatelessWidget {
  const _CategoryBars({
    required this.point,
    required this.maxValue,
  });

  final CategoryPlanPoint point;
  final double maxValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final variance = BudgetVariance(
      planned: point.planned,
      realized: point.realized,
    );
    final color = budgetHealthColor(context, variance.health);
    final remaining = point.planned - point.realized;
    final remainingLabel = remaining >= 0
        ? 'Sisa ${CategoryPlanChart._idr.format(remaining)}'
        : 'Lewat ${CategoryPlanChart._idr.format(-remaining)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                point.label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                variance.statusLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const Gap(4),
        Text(
          '${CategoryPlanChart._idr.format(point.realized)} / '
          '${CategoryPlanChart._idr.format(point.planned)} · '
          '${variance.percentOfPlan.toStringAsFixed(0)}% · $remainingLabel',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const Gap(8),
        _TrackBar(
          value: point.planned,
          maxValue: maxValue,
          color: scheme.outlineVariant,
          height: 10,
        ),
        const Gap(5),
        _TrackBar(
          value: point.realized,
          maxValue: maxValue,
          color: color,
          height: 12,
        ),
      ],
    );
  }
}

class _TrackBar extends StatelessWidget {
  const _TrackBar({
    required this.value,
    required this.maxValue,
    required this.color,
    required this.height,
  });

  final double value;
  final double maxValue;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = (value / maxValue).clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: scheme.surfaceContainerHighest),
            FractionallySizedBox(
              widthFactor: ratio,
              alignment: Alignment.centerLeft,
              child: ColoredBox(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const Gap(6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
