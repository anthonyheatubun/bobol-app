import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/utils/user_facing_error.dart';
import '../../../../core/widgets/sync_status_badge.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../widgets/check_update_button.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _baseUrlCtrl;
  bool _syncing = false;
  bool _pulling = false;

  @override
  void initState() {
    super.initState();
    _baseUrlCtrl = TextEditingController(text: ref.read(baseUrlProvider));
  }

  @override
  void dispose() {
    _baseUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveBaseUrl(String value) async {
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(baseUrlProvider.notifier).setBaseUrl(value);
    ref.invalidate(dioProvider);
    messenger.showSnackBar(
      const SnackBar(content: Text('Base URL disimpan')),
    );
  }

  Future<void> _syncNow() async {
    setState(() => _syncing = true);
    try {
      final synced = await ref.read(syncServiceProvider).trySync();
      ref.invalidate(syncUiStatusProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            synced > 0
                ? 'Berhasil sync $synced item'
                : 'Tidak ada yang disync — cek login / antrian / server',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _pullMasters() async {
    setState(() => _pulling = true);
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
      if (mounted) setState(() => _pulling = false);
    }
  }

  Future<void> _logout() async {
    final session = ref.read(sessionTypeProvider);
    if (session?.isHybrid ?? false) {
      await ref.read(authServiceProvider).logout();
    }
    await ref.read(localAuthServiceProvider).logout();
    await ref.read(sessionTypeProvider.notifier).clear();
    ref.invalidate(authLoggedInProvider);
    ref.invalidate(syncUiStatusProvider);
    if (mounted) context.go('/login');
  }

  Future<void> _changeLocalCredentials() async {
    final currentCtrl = TextEditingController();
    final userCtrl = TextEditingController(
      text: ref.read(localAuthServiceProvider).username,
    );
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah akun offline'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password saat ini',
                ),
              ),
              const Gap(12),
              TextField(
                controller: userCtrl,
                decoration: const InputDecoration(labelText: 'Username baru'),
              ),
              const Gap(12),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password baru'),
              ),
              const Gap(12),
              TextField(
                controller: confirmCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Ulangi password baru',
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
    if (passCtrl.text != confirmCtrl.text) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfirmasi password tidak cocok')),
      );
      return;
    }
    try {
      await ref.read(localAuthServiceProvider).changeCredentials(
            currentPassword: currentCtrl.text,
            newUsername: userCtrl.text,
            newPassword: passCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Akun offline diperbarui')),
      );
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mockOnline = ref.watch(mockServerOnlineProvider);
    final syncStatus = ref.watch(syncUiStatusProvider);
    final loggedIn = ref.watch(authLoggedInProvider);
    final themeMode = ref.watch(themeModeProvider);
    final session = ref.watch(sessionTypeProvider);
    final offline = session?.isOffline ?? false;
    final hybrid = session?.isHybrid ?? false;
    final localUser = ref.watch(localAuthServiceProvider).username;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: AppScaffoldBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            const SectionHeader(
              title: 'Akun',
              subtitle: 'Sesi aplikasi',
            ),
            const Gap(10),
            SurfaceCard(
              child: loggedIn.when(
                data: (ok) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconBadge(
                          icon: ok
                              ? (offline
                                  ? PhosphorIconsRegular.house
                                  : PhosphorIconsRegular.userCircleCheck)
                              : PhosphorIconsRegular.userCircle,
                          color: ok
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.tertiary,
                        ),
                        const Gap(14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ok
                                    ? (offline
                                        ? 'Offline · $localUser'
                                        : 'Hybrid · server')
                                    : 'Belum masuk',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                ok
                                    ? (offline
                                        ? 'Data hanya di perangkat ini'
                                        : 'Siap sync & laporan server')
                                    : 'Login untuk memakai app',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        FilledButton.tonal(
                          onPressed: () async {
                            if (ok) {
                              await _logout();
                            } else {
                              context.push('/login');
                            }
                          },
                          child: Text(ok ? 'Keluar' : 'Masuk'),
                        ),
                      ],
                    ),
                    if (ok && offline) ...[
                      const Gap(12),
                      OutlinedButton.icon(
                        onPressed: _changeLocalCredentials,
                        icon: const Icon(PhosphorIconsRegular.password),
                        label: const Text('Ubah username / password'),
                      ),
                    ],
                  ],
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text(friendlyErrorMessage(e)),
              ),
            ),
            const Gap(22),
            const SectionHeader(
              title: 'Tampilan',
              subtitle: 'Mode terang / gelap',
            ),
            const Gap(10),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(PhosphorIconsRegular.deviceMobile),
                        label: Text('Otomatis'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(PhosphorIconsRegular.sun),
                        label: Text('Terang'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(PhosphorIconsRegular.moon),
                        label: Text('Gelap'),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (s) {
                      ref.read(themeModeProvider.notifier).setMode(s.first);
                    },
                  ),
                  const Gap(10),
                  Text(
                    'Otomatis mengikuti pengaturan sistem perangkat.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            if (hybrid) ...[
              const Gap(22),
              const SectionHeader(
                title: 'Sinkronisasi',
                subtitle: 'Status & aksi manual',
              ),
              const Gap(10),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    syncStatus.when(
                      data: (s) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SyncStatusBadge(status: s),
                          if (s.lastSyncAt != null) ...[
                            const Gap(10),
                            Text(
                              'Sync terakhir: ${AppDates.day(s.lastSyncAt)} · ${DateFormat.Hm().format(s.lastSyncAt!)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                          if (s.lastError != null) ...[
                            const Gap(6),
                            Text(
                              friendlyErrorMessage(s.lastError!),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                            ),
                          ],
                        ],
                      ),
                      loading: () => const SyncStatusBadge.loading(),
                      error: (e, _) => Text(friendlyErrorMessage(e)),
                    ),
                    const Gap(14),
                    if (kDebugMode) ...[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(PhosphorIconsRegular.cloud),
                        title: const Text('Paksa sync tanpa health'),
                        subtitle: const Text(
                          'Lewati cek /api/health (debug)',
                        ),
                        value: mockOnline,
                        onChanged: (v) async {
                          await ref
                              .read(mockServerOnlineProvider.notifier)
                              .setOnline(v);
                          ref.invalidate(syncUiStatusProvider);
                        },
                      ),
                      const Gap(8),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _syncing ? null : _syncNow,
                            icon: _syncing
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    PhosphorIconsRegular.arrowsClockwise,
                                  ),
                            label: Text(_syncing ? 'Sync…' : 'Sync sekarang'),
                          ),
                        ),
                        const Gap(8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pulling ? null : _pullMasters,
                            icon: const Icon(
                              PhosphorIconsRegular.downloadSimple,
                            ),
                            label: Text(
                              _pulling ? 'Menarik…' : 'Tarik master',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(22),
              const SectionHeader(
                title: 'Server',
                subtitle: 'URL API dasar',
              ),
              const Gap(10),
              SurfaceCard(
                child: Column(
                  children: [
                    TextField(
                      controller: _baseUrlCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Base URL API',
                        hintText: 'https://spending.anthonyheatubun.com',
                        prefixIcon: Icon(PhosphorIconsRegular.link),
                      ),
                      onSubmitted: _saveBaseUrl,
                    ),
                    const Gap(10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonal(
                        onPressed: () => _saveBaseUrl(_baseUrlCtrl.text),
                        child: const Text('Simpan URL'),
                      ),
                    ),
                    const Gap(8),
                    Text(
                      'Device ID: ${ref.watch(deviceIdProvider)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
            if (offline) ...[
              const Gap(22),
              const SectionHeader(
                title: 'Mode offline',
                subtitle: 'Tanpa sinkronisasi server',
              ),
              const Gap(10),
              SurfaceCard(
                child: Row(
                  children: [
                    IconBadge(
                      icon: PhosphorIconsRegular.house,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const Gap(14),
                    Expanded(
                      child: Text(
                        'Semua CRUD disimpan di perangkat. Login Server '
                        'hanya untuk pemilik (hybrid sync).',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const Gap(22),
            const SectionHeader(
              title: 'Aplikasi',
              subtitle: 'Versi & pembaruan APK',
            ),
            const Gap(10),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Periksa GitHub Releases dan unduh APK baru jika tersedia.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const Gap(12),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: CheckUpdateButton(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
