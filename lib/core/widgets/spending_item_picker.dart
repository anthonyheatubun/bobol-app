import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../database/app_database.dart';
import '../utils/category_icons.dart';
import 'ui_kit.dart';

final _idr = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

Future<SpendingItem?> showSpendingItemPicker({
  required BuildContext context,
  required List<SpendingItem> items,
  required List<Category> categories,
  SpendingItem? selected,
}) {
  return showModalBottomSheet<SpendingItem>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) {
      return _SpendingItemPickerSheet(
        items: items,
        categories: categories,
        selected: selected,
      );
    },
  );
}

class _SpendingItemPickerSheet extends StatefulWidget {
  const _SpendingItemPickerSheet({
    required this.items,
    required this.categories,
    this.selected,
  });

  final List<SpendingItem> items;
  final List<Category> categories;
  final SpendingItem? selected;

  @override
  State<_SpendingItemPickerSheet> createState() =>
      _SpendingItemPickerSheetState();
}

class _SpendingItemPickerSheetState extends State<_SpendingItemPickerSheet> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Map<String, Category> get _catById => {
        for (final c in widget.categories) c.id: c,
      };

  List<({String groupKey, String label, List<SpendingItem> items})>
      get _grouped {
    final q = _query.trim().toLowerCase();
    final filtered = widget.items.where((item) {
      if (q.isEmpty) return true;
      final cat = _catById[item.categoryId];
      final hay = [
        item.name,
        cat?.name ?? '',
        cat?.groupLabel ?? '',
        CategoryIcons.groupLabel(cat?.groupKey),
      ].join(' ').toLowerCase();
      return hay.contains(q);
    }).toList();

    final buckets = <String, List<SpendingItem>>{};
    for (final item in filtered) {
      final cat = _catById[item.categoryId];
      final key = CategoryIcons.normalizeGroupKey(cat?.groupKey ?? cat?.name);
      buckets.putIfAbsent(key, () => []).add(item);
    }
    for (final list in buckets.values) {
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }

    final keys = [
      ...CategoryIcons.groupOrder.where(buckets.containsKey),
      ...buckets.keys.where((k) => !CategoryIcons.groupOrder.contains(k)),
    ];

    return [
      for (final key in keys)
        (
          groupKey: key,
          label: CategoryIcons.groupLabel(key),
          items: buckets[key]!,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final groups = _grouped;
    final height = MediaQuery.sizeOf(context).height * 0.82;

    return SizedBox(
      height: height,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Pilih item pengeluaran',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(PhosphorIconsRegular.x),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Cari item atau kategori…',
                prefixIcon: const Icon(PhosphorIconsRegular.magnifyingGlass),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(PhosphorIconsRegular.xCircle),
                      ),
              ),
            ),
          ),
          Expanded(
            child: groups.isEmpty
                ? AppEmptyState(
                    icon: PhosphorIconsRegular.magnifyingGlass,
                    title: 'Tidak ditemukan',
                    subtitle: 'Coba kata kunci lain.',
                    compact: true,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                    itemCount: groups.length,
                    itemBuilder: (context, index) {
                      final group = groups[index];
                      final color =
                          CategoryIcons.colorFor(context, group.groupKey);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
                            child: Row(
                              children: [
                                Icon(
                                  CategoryIcons.iconForGroup(group.groupKey),
                                  size: 16,
                                  color: color,
                                ),
                                const Gap(8),
                                Text(
                                  group.label,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                  ),
                                ),
                                const Gap(8),
                                Text(
                                  '${group.items.length}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...group.items.map((item) {
                            final cat = _catById[item.categoryId];
                            final selected = widget.selected?.id == item.id;
                            return ListTile(
                              selected: selected,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              leading: IconBadge(
                                icon: CategoryIcons.iconFor(
                                  groupKey: cat?.groupKey,
                                  categoryName: cat?.name,
                                  itemName: item.name,
                                ),
                                size: 40,
                                color: color,
                              ),
                              title: Text(
                                item.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                [
                                  cat?.name ?? 'Tanpa kategori',
                                  if (item.budgetAmount > 0)
                                    'budget ${_idr.format(item.budgetAmount)}',
                                ].join(' · '),
                              ),
                              trailing: selected
                                  ? Icon(
                                      PhosphorIconsFill.checkCircle,
                                      color: scheme.primary,
                                    )
                                  : null,
                              onTap: () => Navigator.pop(context, item),
                            );
                          }),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
