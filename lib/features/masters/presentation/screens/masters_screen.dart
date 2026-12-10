import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/sync/pull_to_sync.dart';
import '../../../../core/utils/idr_input_formatter.dart';
import '../../../../core/utils/user_facing_error.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../reports/presentation/providers/reports_providers.dart';
import '../../data/masters_repository.dart';

class MastersScreen extends ConsumerStatefulWidget {
  const MastersScreen({super.key});

  @override
  ConsumerState<MastersScreen> createState() => _MastersScreenState();
}

class _MastersScreenState extends ConsumerState<MastersScreen> {
  bool _busy = false;

  Future<void> _pull() async {
    setState(() => _busy = true);
    try {
      await ref.read(mastersRepositoryProvider).pullFromServer();
      ref.read(mastersLastPulledProvider.notifier).state = DateTime.now();
      ref.invalidate(categoriesProvider);
      ref.invalidate(spendingItemsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Master berhasil ditarik dari server')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_err(e))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _err(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['statusMessage'] != null) {
        return data['statusMessage'].toString();
      }
    }
    return friendlyErrorMessage(e);
  }

  Map<String, String> _groupOptions({
    required bool offline,
    required List<SpendingGroup> custom,
    String? ensureKey,
    String? ensureLabel,
  }) {
    final map = offline
        ? <String, String>{for (final g in custom) g.key: g.label}
        : Map<String, String>.from(defaultCategoryGroupLabels);
    if (ensureKey != null &&
        ensureKey.isNotEmpty &&
        !map.containsKey(ensureKey)) {
      map[ensureKey] = (ensureLabel != null && ensureLabel.isNotEmpty)
          ? ensureLabel
          : ensureKey;
    }
    return map;
  }

  Future<void> _addGroup() async {
    final nameCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah group spending'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Nama group',
            hintText: 'Contoh: Kebutuhan rutin',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty) return;

    setState(() => _busy = true);
    try {
      await ref.read(mastersRepositoryProvider).createSpendingGroup(
            label: nameCtrl.text,
          );
      ref.invalidate(spendingGroupsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Group ditambahkan')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_err(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editGroup(SpendingGroup group) async {
    final nameCtrl = TextEditingController(text: group.label);
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit group spending'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: 'Nama group'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'delete'),
            child: Text(
              'Hapus',
              style: TextStyle(color: Theme.of(ctx).colorScheme.error),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'cancel'),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'save'),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (action == null || action == 'cancel') return;

    setState(() => _busy = true);
    try {
      final repo = ref.read(mastersRepositoryProvider);
      if (action == 'delete') {
        await repo.deleteSpendingGroup(group.id);
      } else {
        await repo.updateSpendingGroup(id: group.id, label: nameCtrl.text);
      }
      ref.invalidate(spendingGroupsProvider);
      ref.invalidate(categoriesProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_err(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addCategory() async {
    final offline = ref.read(isOfflineSessionProvider);
    final custom =
        ref.read(spendingGroupsProvider).asData?.value ?? const <SpendingGroup>[];
    final groups = _groupOptions(offline: offline, custom: custom);
    if (groups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Buat group spending dulu, baru tambah kategori'),
        ),
      );
      await _addGroup();
      return;
    }

    final nameCtrl = TextEditingController();
    var group = groups.keys.first;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Tambah kategori'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama'),
                autofocus: true,
              ),
              const Gap(12),
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: group,
                decoration: const InputDecoration(labelText: 'Group'),
                items: groups.entries
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setLocal(() => group = v ?? group),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty) return;

    setState(() => _busy = true);
    try {
      await ref.read(mastersRepositoryProvider).createCategory(
            name: nameCtrl.text,
            group: group,
            groupLabel: groups[group],
          );
      ref.read(mastersLastPulledProvider.notifier).state = DateTime.now();
      ref.invalidate(categoriesProvider);
      ref.invalidate(spendingItemsProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_err(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addItem(List<Category> cats) async {
    if (cats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pull/tambah kategori dulu')),
      );
      return;
    }
    final nameCtrl = TextEditingController();
    final budgetCtrl = TextEditingController();
    var categoryId = cats.first.id;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Tambah spending item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama item'),
                  autofocus: true,
                ),
                const Gap(12),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: categoryId,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: cats
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setLocal(() => categoryId = v ?? categoryId),
                ),
                const Gap(12),
                TextField(
                  controller: budgetCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [IdrInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Budget / bulan (opsional)',
                    prefixText: 'Rp ',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty) return;

    setState(() => _busy = true);
    try {
      await ref.read(mastersRepositoryProvider).createSpendingItem(
            name: nameCtrl.text,
            categoryId: categoryId,
            budgetAmount: IdrInputFormatter.parseDigits(budgetCtrl.text) ?? 0,
          );
      ref.read(mastersLastPulledProvider.notifier).state = DateTime.now();
      ref.invalidate(categoriesProvider);
      ref.invalidate(spendingItemsProvider);
      ref.invalidate(planProvider);
      ref.invalidate(dashboardRemoteProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_err(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editItem(SpendingItem item, List<Category> cats) async {
    final nameCtrl = TextEditingController(text: item.name);
    final budgetCtrl = TextEditingController(
      text: item.budgetAmount > 0
          ? IdrInputFormatter.formatDigits(item.budgetAmount)
          : '',
    );
    var categoryId = item.categoryId;
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Edit spending item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama item'),
                ),
                const Gap(12),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: cats.any((c) => c.id == categoryId)
                      ? categoryId
                      : cats.first.id,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: cats
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setLocal(() => categoryId = v ?? categoryId),
                ),
                const Gap(12),
                TextField(
                  controller: budgetCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [IdrInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Budget / bulan',
                    prefixText: 'Rp ',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'delete'),
              child: Text(
                'Hapus',
                style: TextStyle(color: Theme.of(ctx).colorScheme.error),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'cancel'),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'save'),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (action == null || action == 'cancel') return;
    setState(() => _busy = true);
    try {
      final api = ref.read(mastersRepositoryProvider);
      if (action == 'delete') {
        await api.deleteSpendingItem(item.id);
      } else {
        await api.updateSpendingItem(
          id: item.id,
          name: nameCtrl.text,
          categoryId: categoryId,
          budgetAmount: IdrInputFormatter.parseDigits(budgetCtrl.text) ?? 0,
        );
      }
      ref.read(mastersLastPulledProvider.notifier).state = DateTime.now();
      ref.invalidate(categoriesProvider);
      ref.invalidate(spendingItemsProvider);
      ref.invalidate(planProvider);
      ref.invalidate(dashboardRemoteProvider);
      ref.invalidate(evaluasiProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_err(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editCategory(Category cat) async {
    final offline = ref.read(isOfflineSessionProvider);
    final custom =
        ref.read(spendingGroupsProvider).asData?.value ?? const <SpendingGroup>[];
    final groups = _groupOptions(
      offline: offline,
      custom: custom,
      ensureKey: cat.groupKey,
      ensureLabel: cat.groupLabel,
    );
    final nameCtrl = TextEditingController(text: cat.name);
    var group = groups.containsKey(cat.groupKey)
        ? cat.groupKey
        : groups.keys.first;
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Edit kategori'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              const Gap(12),
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: group,
                decoration: const InputDecoration(labelText: 'Group'),
                items: groups.entries
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setLocal(() => group = v ?? group),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'delete'),
              child: Text(
                'Hapus',
                style: TextStyle(color: Theme.of(ctx).colorScheme.error),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'cancel'),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'save'),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (action == null || action == 'cancel') return;
    setState(() => _busy = true);
    try {
      final api = ref.read(mastersRepositoryProvider);
      if (action == 'delete') {
        await api.deleteCategory(cat.id);
      } else {
        await api.updateCategory(
          id: cat.id,
          name: nameCtrl.text,
          group: group,
          groupLabel: groups[group],
        );
      }
      ref.read(mastersLastPulledProvider.notifier).state = DateTime.now();
      ref.invalidate(categoriesProvider);
      ref.invalidate(spendingItemsProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_err(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catsAsync = ref.watch(categoriesProvider);
    final itemsAsync = ref.watch(spendingItemsProvider);
    final groupsAsync = ref.watch(spendingGroupsProvider);
    final lastPulled = ref.watch(mastersLastPulledProvider);
    final offline = ref.watch(isOfflineSessionProvider);
    final scheme = Theme.of(context).colorScheme;
    final customGroups =
        groupsAsync.asData?.value ?? const <SpendingGroup>[];

    return Scaffold(
      floatingActionButton: catsAsync.maybeWhen(
        data: (cats) => FloatingActionButton.extended(
          heroTag: 'fab-masters',
          onPressed: _busy
              ? null
              : () async {
                  final choice = await showModalBottomSheet<String>(
                    context: context,
                    showDragHandle: true,
                    builder: (ctx) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (offline)
                            ListTile(
                              leading: IconBadge(
                                icon: PhosphorIconsRegular.stack,
                                size: 40,
                                color: scheme.secondary,
                              ),
                              title: const Text('Tambah group spending'),
                              subtitle: const Text(
                                'Buat group sendiri (beda tiap orang)',
                              ),
                              onTap: () => Navigator.pop(ctx, 'group'),
                            ),
                          ListTile(
                            leading: IconBadge(
                              icon: PhosphorIconsRegular.folderPlus,
                              size: 40,
                            ),
                            title: const Text('Tambah kategori'),
                            onTap: () => Navigator.pop(ctx, 'cat'),
                          ),
                          ListTile(
                            leading: IconBadge(
                              icon: PhosphorIconsRegular.plusCircle,
                              size: 40,
                              color: scheme.tertiary,
                            ),
                            title: const Text('Tambah spending item'),
                            onTap: () => Navigator.pop(ctx, 'item'),
                          ),
                          const Gap(8),
                        ],
                      ),
                    ),
                  );
                  if (choice == 'group') await _addGroup();
                  if (choice == 'cat') await _addCategory();
                  if (choice == 'item') await _addItem(cats);
                },
          icon: const Icon(PhosphorIconsRegular.plus),
          label: const Text('Tambah'),
        ),
        orElse: () => null,
      ),
      body: AppScaffoldBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Master',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Kategori & item pengeluaran',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    if (!offline)
                      IconButton(
                        tooltip: 'Tarik dari server',
                        onPressed: _busy ? null : _pull,
                        icon: _busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(PhosphorIconsRegular.arrowsClockwise),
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
                  onRefresh: () async {
                    if (offline) return;
                    await pullToSync(ref);
                    ref.read(mastersLastPulledProvider.notifier).state =
                        DateTime.now();
                  },
                  child: catsAsync.when(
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
                        onRetry: _busy ? null : _pull,
                        retryLabel: 'Tarik dari server',
                      ),
                    ],
                  ),
                  data: (cats) {
                    return itemsAsync.when(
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
                            onRetry: _busy ? null : _pull,
                            retryLabel: 'Tarik dari server',
                          ),
                        ],
                      ),
                      data: (items) {
                        final byCat = <String, List<SpendingItem>>{};
                        for (final item in items) {
                          byCat.putIfAbsent(item.categoryId, () => []).add(item);
                        }

                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                          children: [
                            SurfaceCard(
                              child: Row(
                                children: [
                                  IconBadge(
                                    icon: items.isEmpty && cats.isEmpty
                                        ? PhosphorIconsRegular.cloudSlash
                                        : PhosphorIconsRegular.cloudCheck,
                                  ),
                                  const Gap(14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          offline
                                              ? '${customGroups.length} group · ${cats.length} kategori · ${items.length} item'
                                              : '${cats.length} kategori · ${items.length} item',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const Gap(2),
                                        Text(
                                          offline
                                              ? 'Mode offline — group/kategori/item lokal'
                                              : (lastPulled == null
                                                  ? 'Belum pernah pull di sesi ini'
                                                  : 'Terakhir pull: ${DateFormat.Hm().format(lastPulled)}'),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (offline) ...[
                              const Gap(16),
                              const SectionHeader(
                                title: 'Group spending',
                                subtitle: 'Buat group sesuai kebutuhan Anda',
                              ),
                              const Gap(8),
                              if (customGroups.isEmpty)
                                const SectionEmptyHint(
                                  message:
                                      'Belum ada group. Tambah lewat tombol +.',
                                )
                              else
                                ...customGroups.map(
                                  (g) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: SurfaceCard(
                                      child: ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: IconBadge(
                                          icon: PhosphorIconsRegular.stack,
                                          size: 40,
                                          color: scheme.secondary,
                                        ),
                                        title: Text(
                                          g.label,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        trailing: IconButton(
                                          tooltip: 'Edit group',
                                          onPressed: _busy
                                              ? null
                                              : () => _editGroup(g),
                                          icon: const Icon(
                                            PhosphorIconsRegular.pencilSimple,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                            if (cats.isEmpty) ...[
                              const Gap(40),
                              Center(
                                child: Column(
                                  children: [
                                    IconBadge(
                                      icon: PhosphorIconsRegular.squaresFour,
                                      size: 72,
                                    ),
                                    const Gap(16),
                                    Text(
                                      'Belum ada kategori',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const Gap(10),
                                    if (offline)
                                      Text(
                                        customGroups.isEmpty
                                            ? 'Urutan: buat group → kategori → item'
                                            : 'Tambah kategori lewat tombol +',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      )
                                    else
                                      FilledButton.tonalIcon(
                                        onPressed: _busy ? null : _pull,
                                        icon: const Icon(
                                          PhosphorIconsRegular.downloadSimple,
                                        ),
                                        label: const Text('Tarik dari server'),
                                      ),
                                  ],
                                ),
                              ),
                            ] else
                              ...cats.map((cat) {
                                final catItems =
                                    byCat[cat.id] ?? const <SpendingItem>[];
                                final groupTitle = cat.groupLabel.isNotEmpty
                                    ? cat.groupLabel
                                    : (defaultCategoryGroupLabels[
                                            cat.groupKey] ??
                                        cat.groupKey);
                                return Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: SurfaceCard(
                                    padding: EdgeInsets.zero,
                                    child: ExpansionTile(
                                      shape: const Border(),
                                      collapsedShape: const Border(),
                                      initiallyExpanded: cats.length <= 4,
                                      leading: IconBadge(
                                        icon: PhosphorIconsRegular.folder,
                                        size: 40,
                                        color: scheme.secondary,
                                      ),
                                      title: Text(
                                        cat.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '$groupTitle · ${catItems.length} item',
                                      ),
                                      trailing: IconButton(
                                        tooltip: 'Edit kategori',
                                        onPressed: _busy
                                            ? null
                                            : () => _editCategory(cat),
                                        icon: const Icon(
                                          PhosphorIconsRegular.pencilSimple,
                                        ),
                                      ),
                                      children: [
                                        if (catItems.isEmpty)
                                          const ListTile(
                                            dense: true,
                                            title: Text(
                                              'Belum ada spending item',
                                            ),
                                          )
                                        else
                                          ...catItems.map(
                                            (item) => ListTile(
                                              dense: true,
                                              leading: Icon(
                                                PhosphorIconsRegular.tag,
                                                size: 18,
                                                color: scheme.onSurfaceVariant,
                                              ),
                                              title: Text(item.name),
                                              subtitle: item.budgetAmount > 0
                                                  ? Text(
                                                      'Budget Rp ${NumberFormat.decimalPattern('id').format(item.budgetAmount)}',
                                                    )
                                                  : null,
                                              trailing: const Icon(
                                                PhosphorIconsRegular.caretRight,
                                                size: 16,
                                              ),
                                              onTap: _busy
                                                  ? null
                                                  : () => _editItem(item, cats),
                                            ),
                                          ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                              12,
                                              0,
                                              12,
                                              8,
                                            ),
                                            child: TextButton.icon(
                                              onPressed: _busy
                                                  ? null
                                                  : () => _addItem([cat]),
                                              icon: const Icon(
                                                PhosphorIconsRegular.plus,
                                              ),
                                              label: const Text(
                                                'Item di kategori ini',
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                          ],
                        );
                      },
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
