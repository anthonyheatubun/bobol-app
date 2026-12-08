import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/utils/date_formatters.dart';
import '../providers/reports_providers.dart';

final idrFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

String monthKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}';

/// Alias kept for existing call sites.
String formatMonthLabel(String yyyyMm) => AppDates.month(yyyyMm);

/// Last [past] months + current + [future] months.
List<String> nearbyMonthKeys([
  DateTime? at,
  int past = 11,
  int future = 1,
]) {
  final now = at ?? DateTime.now();
  return [
    for (var i = past; i >= 1; i--)
      monthKey(DateTime(now.year, now.month - i, 1)),
    monthKey(DateTime(now.year, now.month, 1)),
    for (var i = 1; i <= future; i++)
      monthKey(DateTime(now.year, now.month + i, 1)),
  ];
}

class MonthSelector extends ConsumerWidget {
  const MonthSelector({super.key, this.months});

  /// Optional server-provided month keys; merged with nearby months.
  final List<String>? months;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedReportMonthProvider);
    final local = nearbyMonthKeys();
    final fromApi = (months ?? const [])
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final options = <String>{...local, ...fromApi}.toList()
      ..sort((a, b) => b.compareTo(a));

    final value = options.contains(selected)
        ? selected
        : (options.isNotEmpty ? options.first : selected);

    if (value != selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(selectedReportMonthProvider.notifier).state = value;
      });
    }

    return DropdownButtonFormField<String>(
      // ignore: deprecated_member_use
      value: value,
      decoration: const InputDecoration(
        labelText: 'Bulan',
        prefixIcon: Icon(PhosphorIconsRegular.calendarBlank),
        isDense: true,
      ),
      items: options
          .map(
            (m) => DropdownMenuItem(
              value: m,
              child: Text(AppDates.month(m)),
            ),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) {
          ref.read(selectedReportMonthProvider.notifier).state = v;
        }
      },
    );
  }
}
