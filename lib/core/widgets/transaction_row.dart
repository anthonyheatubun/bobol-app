import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../utils/category_icons.dart';
import '../utils/date_formatters.dart';
import 'ui_kit.dart';

class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.title,
    required this.amount,
    this.categoryName,
    this.groupKey,
    this.spentAt,
    this.subtitleExtra,
    this.pending = false,
    this.compact = false,
    this.onTap,
  });

  final String title;
  final num amount;
  final String? categoryName;
  final String? groupKey;
  final DateTime? spentAt;
  final String? subtitleExtra;
  final bool pending;
  final bool compact;
  final VoidCallback? onTap;

  static final _idr = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icon = CategoryIcons.iconFor(
      groupKey: groupKey,
      categoryName: categoryName,
      itemName: title,
    );
    final color = CategoryIcons.colorFor(
      context,
      groupKey ?? categoryName ?? title,
    );

    final meta = <String>[
      if ((categoryName ?? '').trim().isNotEmpty) categoryName!.trim(),
      if (spentAt != null) AppDates.day(spentAt),
      if ((subtitleExtra ?? '').trim().isNotEmpty) subtitleExtra!.trim(),
    ].join(' · ');

    return Semantics(
      button: onTap != null,
      label:
          '$title, ${_idr.format(amount)}${pending ? ', menunggu sync' : ''}',
      child: SurfaceCard(
        onTap: onTap,
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: compact ? 10 : 12,
        ),
        child: Row(
          children: [
            IconBadge(icon: icon, size: compact ? 40 : 44, color: color),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (meta.isNotEmpty) ...[
                    const Gap(2),
                    Text(
                      meta,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _idr.format(amount),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (pending) ...[
                  const Gap(4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          PhosphorIconsRegular.cloudArrowUp,
                          size: 11,
                          color: scheme.onTertiaryContainer,
                        ),
                        const Gap(4),
                        Text(
                          'Antrian',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onTertiaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
