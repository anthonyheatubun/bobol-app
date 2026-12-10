import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/category_icons.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/utils/idr_input_formatter.dart';
import '../../../../core/utils/user_facing_error.dart';
import '../../../../core/widgets/spending_item_picker.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../reports/presentation/providers/reports_providers.dart';
import '../../domain/transaction.dart';
import '../providers/transactions_providers.dart';

final _idr = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key, this.existing});

  final SpendingTransaction? existing;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  SpendingItem? _selectedItem;
  DateTime _spentAt = DateTime.now();
  bool _saving = false;
  bool _pullingMasters = false;
  bool _hydrated = false;

  bool get _isEdit => widget.existing != null;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final tx = widget.existing;
    if (tx != null) {
      _amountCtrl.text = IdrInputFormatter.formatDigits(tx.amount);
      _noteCtrl.text = tx.note ?? '';
      _spentAt = tx.spentAt;
    }
  }

  void _ensureItemSelected(List<SpendingItem> items) {
    if (_hydrated || widget.existing == null) return;
    final tx = widget.existing!;
    final match = items.where((i) => i.id == tx.spendingItemId).firstOrNull;
    _hydrated = true;
    if (match != null && _selectedItem?.id != match.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _selectedItem = match);
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _spentAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _spentAt = picked);
  }

  Future<void> _pullMasters() async {
    setState(() => _pullingMasters = true);
    try {
      await ref.read(syncServiceProvider).pullMasters();
      ref.invalidate(spendingItemsProvider);
      ref.invalidate(categoriesProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Master berhasil ditarik')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(e))),
      );
    } finally {
      if (mounted) setState(() => _pullingMasters = false);
    }
  }

  Future<void> _pickItem(List<SpendingItem> items) async {
    final categories = ref.read(categoriesProvider).asData?.value ?? const [];
    final picked = await showSpendingItemPicker(
      context: context,
      items: items,
      categories: categories,
      selected: _selectedItem,
    );
    if (picked != null) setState(() => _selectedItem = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final item = _selectedItem;
    final existing = widget.existing;
    if (item == null && existing == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih item pengeluaran')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final amount = IdrInputFormatter.parseDigits(_amountCtrl.text);
      if (amount == null || amount <= 0) {
        throw StateError('Jumlah tidak valid');
      }
      final categories = ref.read(categoriesProvider).asData?.value ?? const [];
      final spendingItemId = item?.id ?? existing!.spendingItemId;
      final spendingItemName = item?.name ?? existing!.spendingItemName;
      final categoryId = item?.categoryId ?? existing!.categoryId;
      final categoryName = item == null
          ? existing!.categoryName
          : categories
              .where((c) => c.id == item.categoryId)
              .map((c) => c.name)
              .firstOrNull;
      await ref.read(addTransactionProvider).submit(
            amount: amount,
            spendingItemId: spendingItemId,
            spendingItemName: spendingItemName,
            categoryId: categoryId,
            categoryName: categoryName,
            spentAt: _spentAt,
            note: _noteCtrl.text,
            editId: existing?.id,
          );
      ref.invalidate(dashboardRemoteProvider);
      ref.invalidate(historyProvider);
      ref.invalidate(planProvider);
      ref.invalidate(evaluasiProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: ${friendlyErrorMessage(e)}')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final id = widget.existing?.id;
    if (id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: const Text('Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _saving = true);
    try {
      await ref.read(addTransactionProvider).delete(id);
      ref.invalidate(dashboardRemoteProvider);
      ref.invalidate(historyProvider);
      ref.invalidate(planProvider);
      ref.invalidate(evaluasiProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(e))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(spendingItemsProvider);
    final categories = ref.watch(categoriesProvider).asData?.value ?? const [];
    final offline = ref.watch(isOfflineSessionProvider);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final selectedCat = _selectedItem == null
        ? null
        : categories.where((c) => c.id == _selectedItem!.categoryId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit transaksi' : 'Tambah transaksi'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Hapus',
              onPressed: _saving ? null : _delete,
              icon: Icon(PhosphorIconsRegular.trash, color: scheme.error),
            ),
        ],
      ),
      body: AppScaffoldBackground(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconBadge(icon: PhosphorIconsRegular.receipt),
                        const Gap(12),
                        Expanded(
                          child: Text(
                            offline ? 'Simpan di perangkat' : 'Simpan offline dulu',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(6),
                    Text(
                      offline
                          ? 'Mode offline — tidak ada sync ke server.'
                          : 'Transaksi masuk antrian sync saat server online.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(16),
              itemsAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => AppErrorState(
                  error: e,
                  title: 'Gagal memuat item',
                  onRetry: () => ref.invalidate(spendingItemsProvider),
                ),
                data: (items) {
                  _ensureItemSelected(items);
                  if (items.isEmpty && !_isEdit) {
                    return SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Belum ada item pengeluaran',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Gap(6),
                          Text(
                            offline
                                ? 'Tambah kategori & item di halaman Master dulu.'
                                : 'Tarik master dari server, atau buka halaman Master.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const Gap(14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (!offline)
                                FilledButton.tonalIcon(
                                  onPressed:
                                      _pullingMasters ? null : _pullMasters,
                                  icon: _pullingMasters
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          PhosphorIconsRegular.downloadSimple,
                                        ),
                                  label: Text(
                                    _pullingMasters
                                        ? 'Menarik…'
                                        : 'Tarik master',
                                  ),
                                ),
                              OutlinedButton.icon(
                                onPressed: () => context.push('/masters'),
                                icon: const Icon(
                                  PhosphorIconsRegular.squaresFour,
                                ),
                                label: const Text('Buka Master'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }

                  return FormField<SpendingItem>(
                    validator: (_) =>
                        _selectedItem == null ? 'Wajib dipilih' : null,
                    builder: (field) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SurfaceCard(
                            onTap: () async {
                              await _pickItem(items);
                              field.didChange(_selectedItem);
                            },
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                IconBadge(
                                  icon: CategoryIcons.iconFor(
                                    groupKey: selectedCat?.groupKey,
                                    categoryName: selectedCat?.name,
                                    itemName: _selectedItem?.name,
                                  ),
                                  size: 40,
                                  color: CategoryIcons.colorFor(
                                    context,
                                    selectedCat?.groupKey ??
                                        selectedCat?.name,
                                  ),
                                ),
                                const Gap(12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Item pengeluaran',
                                        style: theme.textTheme.labelLarge,
                                      ),
                                      Text(
                                        _selectedItem?.name ??
                                            'Cari & pilih item…',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: _selectedItem == null
                                              ? scheme.onSurfaceVariant
                                              : scheme.onSurface,
                                        ),
                                      ),
                                      if (selectedCat != null)
                                        Text(
                                          '${CategoryIcons.groupLabel(selectedCat.groupKey, fallbackLabel: selectedCat.groupLabel)} · ${selectedCat.name}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  PhosphorIconsRegular.magnifyingGlass,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                          if (field.hasError) ...[
                            const Gap(6),
                            Text(
                              field.errorText!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.error,
                              ),
                            ),
                          ],
                          if (_selectedItem != null &&
                              _selectedItem!.budgetAmount > 0) ...[
                            const Gap(10),
                            SurfaceCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    PhosphorIconsRegular.piggyBank,
                                    size: 18,
                                    color: scheme.secondary,
                                  ),
                                  const Gap(10),
                                  Expanded(
                                    child: Text(
                                      'Budget item ${_idr.format(_selectedItem!.budgetAmount)} / bulan',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  );
                },
              ),
              const Gap(14),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  IdrInputFormatter(),
                ],
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  prefixText: 'Rp ',
                  prefixIcon: Icon(PhosphorIconsRegular.currencyCircleDollar),
                  helperText: 'Contoh: 25.000',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                  final parsed = IdrInputFormatter.parseDigits(v);
                  if (parsed == null || parsed <= 0) {
                    return 'Masukkan jumlah valid';
                  }
                  return null;
                },
              ),
              const Gap(14),
              SurfaceCard(
                onTap: _pickDate,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    IconBadge(
                      icon: PhosphorIconsRegular.calendarBlank,
                      size: 40,
                    ),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tanggal',
                            style: theme.textTheme.labelLarge,
                          ),
                          Text(
                            AppDates.day(_spentAt),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      PhosphorIconsRegular.caretRight,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              const Gap(14),
              TextFormField(
                controller: _noteCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(PhosphorIconsRegular.notePencil),
                ),
              ),
              const Gap(24),
              FilledButton.icon(
                onPressed: _saving ? null : _submit,
                icon: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(PhosphorIconsRegular.floppyDisk),
                label: Text(
                  _saving
                      ? 'Menyimpan…'
                      : (offline ? 'Simpan' : 'Simpan offline'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
