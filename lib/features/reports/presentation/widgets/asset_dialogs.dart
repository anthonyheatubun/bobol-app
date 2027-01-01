import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/idr_input_formatter.dart';
import '../../../../core/utils/user_facing_error.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../providers/reports_providers.dart';

/// Tipe aset yang dikenal spending-monitor (lihat ASSET_TYPE_LABELS di server).
const assetTypeOptions = <String, String>{
  'CASH': 'Cash',
  'RDPU': 'RDPU',
  'EMAS': 'Emas',
  'RDS': 'RDS',
  'RDPU_SAHAM': 'RDPU / Saham',
  'LAINNYA': 'Lainnya',
};

String assetApiError(Object e) {
  if (e is DioException) {
    final data = e.response?.data;
    if (data is Map && data['statusMessage'] != null) {
      return data['statusMessage'].toString();
    }
  }
  return friendlyErrorMessage(e);
}

void invalidateAssetViews(WidgetRef ref) {
  ref.invalidate(wealthProvider);
  ref.invalidate(assetsListProvider);
  ref.invalidate(dashboardRemoteProvider);
}

Future<bool> confirmDeactivateAsset(BuildContext context, String name) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Nonaktifkan aset?'),
      content: Text(
        '$name akan dinonaktifkan (riwayat bulanan tetap tersimpan). '
        'Bisa diaktifkan lagi dari Kelola aset.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Nonaktifkan'),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Tambah/edit master aset langsung ke server (/api/assets).
Future<bool> showAssetFormDialog(
  BuildContext context,
  WidgetRef ref, {
  String? assetId,
  String? initialName,
  String initialType = 'CASH',
  int? initialBalance,
  bool showBalance = true,
}) async {
  final nameCtrl = TextEditingController(text: initialName ?? '');
  final balanceCtrl = TextEditingController(
    text: (initialBalance ?? 0) > 0
        ? IdrInputFormatter.formatDigits(initialBalance!)
        : '',
  );
  var type = assetTypeOptions.containsKey(initialType) ? initialType : 'CASH';

  final action = await showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: Text(assetId == null ? 'Tambah aset' : 'Edit aset'),
        content: SingleChildScrollView(
          child: Column(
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
                value: type,
                decoration: const InputDecoration(labelText: 'Tipe'),
                items: assetTypeOptions.entries
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    )
                    .toList(),
                onChanged: (v) => setLocal(() => type = v ?? type),
              ),
              if (showBalance) ...[
                const Gap(12),
                TextField(
                  controller: balanceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [IdrInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Saldo (Rp)',
                    prefixText: 'Rp ',
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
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
  if (action != 'save') return false;
  final name = nameCtrl.text.trim();
  if (name.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nama aset wajib diisi')));
    }
    return false;
  }
  try {
    final api = ref.read(assetsApiProvider);
    final balance = showBalance
        ? (IdrInputFormatter.parseDigits(balanceCtrl.text) ?? 0)
        : null;
    if (assetId == null) {
      await api.create(name: name, type: type, balance: balance ?? 0);
    } else {
      await api.update(assetId, name: name, type: type, balance: balance);
    }
    invalidateAssetViews(ref);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(assetId == null ? 'Aset ditambah' : 'Aset disimpan'),
        ),
      );
    }
    return true;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(assetApiError(e))));
    }
    return false;
  }
}

/// Isi opening / penambah / closing aset untuk satu bulan.
Future<bool> showAssetMonthDialog(
  BuildContext context,
  WidgetRef ref, {
  required String month,
  required String assetId,
  required String assetName,
  required int openingAuto,
  int opening = 0,
  int penambah = 0,
  int? closing,
}) async {
  final openingCtrl = TextEditingController(
    text: opening > 0 ? IdrInputFormatter.formatDigits(opening) : '',
  );
  final penambahCtrl = TextEditingController(
    text: penambah > 0 ? IdrInputFormatter.formatDigits(penambah) : '',
  );
  final closingCtrl = TextEditingController(
    text: closing != null && closing > 0
        ? IdrInputFormatter.formatDigits(closing)
        : '',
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
                helperText: 'Kosongkan = ikut saldo akhir bulan lalu',
              ),
            ),
            const Gap(12),
            TextField(
              controller: penambahCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [IdrInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Penambah / setoran',
                prefixText: 'Rp ',
              ),
            ),
            const Gap(12),
            TextField(
              controller: closingCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [IdrInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Closing / saldo terkini',
                prefixText: 'Rp ',
                helperText: 'Kosongkan = belum diisi',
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
  if (ok != true) return false;
  try {
    final openingDigits = IdrInputFormatter.parseDigits(openingCtrl.text);
    final openingPayload =
        (openingDigits == null || openingDigits == openingAuto)
        ? null
        : openingDigits;
    final penambahValue = IdrInputFormatter.parseDigits(penambahCtrl.text) ?? 0;
    final closingPayload = IdrInputFormatter.parseDigits(closingCtrl.text);
    await ref
        .read(assetsApiProvider)
        .setMonthStat(
          assetId: assetId,
          month: month,
          openingBalance: openingPayload,
          penambah: penambahValue,
          closingBalance: closingPayload,
          syncAssetBalance: true,
        );
    invalidateAssetViews(ref);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Nilai aset $month disimpan')));
    }
    return true;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(assetApiError(e))));
    }
    return false;
  }
}
