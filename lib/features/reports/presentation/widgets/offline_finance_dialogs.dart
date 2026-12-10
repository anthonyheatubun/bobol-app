import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/idr_input_formatter.dart';
import '../../../../core/utils/user_facing_error.dart';
import '../../data/offline_finance_repository.dart';
import '../providers/reports_providers.dart';

Future<void> showOfflinePlanLineDialog(
  BuildContext context,
  WidgetRef ref, {
  required String month,
  required String kind, // income | saving
  String? id,
  String? initialName,
  int? initialPlanned,
  int? initialRealized,
}) async {
  final nameCtrl = TextEditingController(text: initialName ?? '');
  final plannedCtrl = TextEditingController(
    text: (initialPlanned ?? 0) > 0
        ? IdrInputFormatter.formatDigits(initialPlanned!)
        : '',
  );
  final realizedCtrl = TextEditingController(
    text: (initialRealized ?? 0) > 0
        ? IdrInputFormatter.formatDigits(initialRealized!)
        : '',
  );
  final title = kind == 'income' ? 'Income' : 'Saving';
  final action = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(id == null ? 'Tambah $title' : 'Edit $title'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama'),
              autofocus: true,
            ),
            const Gap(12),
            TextField(
              controller: plannedCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [IdrInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Planned',
                prefixText: 'Rp ',
              ),
            ),
            const Gap(12),
            TextField(
              controller: realizedCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [IdrInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Realized',
                prefixText: 'Rp ',
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (id != null)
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
  final repo = ref.read(offlineFinanceRepositoryProvider);
  try {
    if (action == 'delete' && id != null) {
      await repo.deletePlanLine(id);
    } else {
      final planned = IdrInputFormatter.parseDigits(plannedCtrl.text) ?? 0;
      final realized = IdrInputFormatter.parseDigits(realizedCtrl.text) ?? 0;
      if (nameCtrl.text.trim().isEmpty) {
        throw StateError('Nama wajib diisi');
      }
      await repo.ensureMonthlyPlan(month);
      await repo.upsertPlanLine(
        id: id,
        month: month,
        kind: kind,
        name: nameCtrl.text,
        planned: planned,
        realized: realized,
      );
    }
    ref.invalidate(planProvider);
    ref.invalidate(evaluasiProvider);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(e))),
      );
    }
  }
}

Future<void> showOfflineBufferDialog(
  BuildContext context,
  WidgetRef ref, {
  required String month,
  int initialBuffer = 0,
}) async {
  final ctrl = TextEditingController(
    text: initialBuffer > 0
        ? IdrInputFormatter.formatDigits(initialBuffer)
        : '',
  );
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Buffer bulan ini'),
      content: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        inputFormatters: [IdrInputFormatter()],
        decoration: const InputDecoration(
          labelText: 'Buffer',
          prefixText: 'Rp ',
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
  if (ok != true) return;
  try {
    await ref.read(offlineFinanceRepositoryProvider).setBuffer(
          month,
          IdrInputFormatter.parseDigits(ctrl.text) ?? 0,
        );
    ref.invalidate(planProvider);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(e))),
      );
    }
  }
}

Future<void> showOfflineAssetDialog(
  BuildContext context,
  WidgetRef ref, {
  String? assetId,
  String? initialName,
  String initialTypeKey = 'BANK',
}) async {
  final nameCtrl = TextEditingController(text: initialName ?? '');
  var typeKey = initialTypeKey;
  final action = await showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: Text(assetId == null ? 'Tambah aset' : 'Edit aset'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama aset'),
              autofocus: true,
            ),
            const Gap(12),
            DropdownButtonFormField<String>(
              // ignore: deprecated_member_use
              value: typeKey,
              decoration: const InputDecoration(labelText: 'Tipe'),
              items: assetTypeLabels.entries
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setLocal(() => typeKey = v ?? typeKey),
            ),
          ],
        ),
        actions: [
          if (assetId != null)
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
  final repo = ref.read(offlineFinanceRepositoryProvider);
  try {
    if (action == 'delete' && assetId != null) {
      await repo.deleteAsset(assetId);
    } else {
      if (nameCtrl.text.trim().isEmpty) {
        throw StateError('Nama aset wajib diisi');
      }
      await repo.upsertAsset(
        id: assetId,
        name: nameCtrl.text,
        typeKey: typeKey,
      );
    }
    ref.invalidate(wealthProvider);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(e))),
      );
    }
  }
}

Future<void> showOfflineAssetMonthDialog(
  BuildContext context,
  WidgetRef ref, {
  required String month,
  required String assetId,
  required String assetName,
  String? entryId,
  int opening = 0,
  int penambah = 0,
  int actual = 0,
}) async {
  final openingCtrl = TextEditingController(
    text: opening > 0 ? IdrInputFormatter.formatDigits(opening) : '',
  );
  final penambahCtrl = TextEditingController(
    text: penambah > 0 ? IdrInputFormatter.formatDigits(penambah) : '',
  );
  final actualCtrl = TextEditingController(
    text: actual > 0 ? IdrInputFormatter.formatDigits(actual) : '',
  );
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Nilai · $assetName'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: openingCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [IdrInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Opening',
                prefixText: 'Rp ',
              ),
            ),
            const Gap(12),
            TextField(
              controller: penambahCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [IdrInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Penambah',
                prefixText: 'Rp ',
              ),
            ),
            const Gap(12),
            TextField(
              controller: actualCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [IdrInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Closing / actual',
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
  );
  if (ok != true) return;
  try {
    await ref.read(offlineFinanceRepositoryProvider).upsertAssetMonth(
          entryId: entryId,
          assetId: assetId,
          month: month,
          opening: IdrInputFormatter.parseDigits(openingCtrl.text) ?? 0,
          penambah: IdrInputFormatter.parseDigits(penambahCtrl.text) ?? 0,
          actual: IdrInputFormatter.parseDigits(actualCtrl.text) ?? 0,
        );
    ref.invalidate(wealthProvider);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(e))),
      );
    }
  }
}
