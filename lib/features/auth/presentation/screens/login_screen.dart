import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/auth/auth_service.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/user_facing_error.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../../settings/presentation/widgets/check_update_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late final TextEditingController _userCtrl;
  late final TextEditingController _passCtrl;
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Jangan prefill kredensial — user ketik sendiri.
    _userCtrl = TextEditingController();
    _passCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _prepareOfflineWorkspace() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final workspaceReady =
        prefs.getBool(SettingsKeys.offlineWorkspaceInitialized) ?? false;
    if (workspaceReady) return;

    await ref.read(databaseProvider).clearAllBusinessData();
    await prefs.remove(SettingsKeys.dashboardCache);
    await prefs.remove(SettingsKeys.mastersLastPulled);
    await prefs.remove(SettingsKeys.expensesUpdatedSince);
    await prefs.remove(SettingsKeys.lastSyncAt);
    final keys = prefs
        .getKeys()
        .where((k) => k.startsWith('report_cache_'))
        .toList();
    for (final k in keys) {
      await prefs.remove(k);
    }
    await prefs.setBool(SettingsKeys.offlineWorkspaceInitialized, true);
  }

  Future<void> _enterOffline({
    required String username,
    required String password,
  }) async {
    await ref.read(localAuthServiceProvider).login(
          username: username,
          password: password,
        );
    await _prepareOfflineWorkspace();
    await ref.read(sessionTypeProvider.notifier).setSession(SessionType.offline);
    ref.invalidate(authLoggedInProvider);
    ref.invalidate(syncUiStatusProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(spendingItemsProvider);
    ref.invalidate(mastersLastPulledProvider);
  }

  Future<void> _enterHybrid({
    required String username,
    required String password,
  }) async {
    await ref.read(dioProvider.future);
    await ref.read(authUsernameProvider.notifier).setUsername(username);
    await ref.read(authServiceProvider).login(
          username: username,
          password: password,
        );
    // Simpan turunan kredensial server (hash PBKDF2) agar saat server down
    // fallback offline bisa memakai akun yang sama.
    await ref.read(localAuthServiceProvider).provision(
          username: username,
          password: password,
        );
    await ref.read(sessionTypeProvider.notifier).setSession(SessionType.hybrid);
    await ref.read(localAuthServiceProvider).logout();
    await ref.read(syncServiceProvider).trySync();
    final pulledAt = DateTime.now();
    await ref
        .read(sharedPreferencesProvider)
        .setString(SettingsKeys.mastersLastPulled, pulledAt.toIso8601String());
    ref.read(mastersLastPulledProvider.notifier).state = pulledAt;
    ref.invalidate(authLoggedInProvider);
    ref.invalidate(spendingItemsProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(syncUiStatusProvider);
  }

  Future<bool?> _confirmOfflineReset() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Masuk mode offline?'),
        content: const Text(
          'Ini pertama kalinya perangkat ini masuk mode offline. Data lokal '
          'dari mode hybrid (transaksi, master, plan, dan aset) akan '
          'dikosongkan satu kali agar data akun offline terpisah.\n\n'
          'Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Lanjut offline'),
          ),
        ],
      ),
    );
  }

  /// Cek keamanan workspace offline pertama kali.
  ///
  /// Mengembalikan false bila offline login harus dibatalkan (mis. masih ada
  /// transaksi pending/failed yang bisa hilang karena reset workspace).
  Future<bool> _confirmOfflineWorkspaceIfNeeded() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final workspaceReady =
        prefs.getBool(SettingsKeys.offlineWorkspaceInitialized) ?? false;
    if (workspaceReady) return true;

    final db = ref.read(databaseProvider);
    final pending = await db.getPendingTransactions();
    if (pending.isNotEmpty) {
      if (mounted) {
        setState(
          () => _error = 'Ada ${pending.length} transaksi belum tersinkron. '
              'Sambungkan ke server dan sync dulu sebelum masuk mode offline '
              'pertama kali agar data tidak hilang.',
        );
      }
      return false;
    }

    final hasData = await db.hasAnyBusinessData();
    if (!hasData) return true;
    if (!mounted) return false;
    final confirmed = await _confirmOfflineReset();
    if (confirmed != true) {
      if (mounted) setState(() => _error = 'Login offline dibatalkan');
      return false;
    }
    return true;
  }

  Future<void> _login({bool offlineOnly = false}) async {
    final username = _userCtrl.text.trim();
    final password = _passCtrl.text;
    if (username.isEmpty) {
      setState(() => _error = 'Username wajib diisi');
      return;
    }
    if (password.isEmpty) {
      setState(() => _error = 'Password wajib diisi');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (!offlineOnly) {
        // 1) Coba server → hybrid
        try {
          await _enterHybrid(username: username, password: password);
          if (mounted) context.go('/');
          return;
        } on AuthException {
          // Kredensial ditolak server → jangan fallback offline.
          rethrow;
        } catch (e) {
          // Jaringan / server down → coba offline.
          if (e is! DioException && e is! StateError) rethrow;
        }
      }

      // 2) Jangan reset workspace bila masih ada data pending/failed.
      if (!await _confirmOfflineWorkspaceIfNeeded()) return;

      // 3) Fallback / login offline (kredensial lokal)
      try {
        await _enterOffline(username: username, password: password);
        if (mounted) context.go('/');
        return;
      } on AuthException {
        final localUser = ref.read(localAuthServiceProvider).username;
        throw AuthException(
          offlineOnly
              ? 'Password atau username mode offline salah. '
                  'Akun offline terdaftar: $localUser.'
              : 'Server tidak dapat dihubungi dan login offline gagal. '
                  'Gunakan akun offline "$localUser" atau periksa koneksi.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = friendlyErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: AppScaffoldBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            children: [
              Row(
                children: [
                  const BrandMark(size: 64, radius: 16),
                  const Gap(14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bobol',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            height: 1.05,
                          ),
                        ),
                        const Gap(4),
                        Text(
                          'SADAR SEBELUM BOBOL',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Gap(14),
              Text(
                'Masuk untuk mencatat pengeluaran.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const Gap(28),
              SurfaceCard(
                child: Column(
                  children: [
                    TextField(
                      controller: _userCtrl,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      enabled: !_loading,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixIcon: Icon(PhosphorIconsRegular.user),
                      ),
                    ),
                    const Gap(14),
                    TextField(
                      controller: _passCtrl,
                      obscureText: _obscure,
                      enabled: !_loading,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _loading ? null : _login(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(PhosphorIconsRegular.lock),
                        suffixIcon: IconButton(
                          tooltip: _obscure ? 'Tampilkan' : 'Sembunyikan',
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure
                                ? PhosphorIconsRegular.eye
                                : PhosphorIconsRegular.eyeSlash,
                          ),
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const Gap(12),
                      Row(
                        children: [
                          Icon(
                            PhosphorIconsRegular.warningCircle,
                            color: scheme.error,
                            size: 18,
                          ),
                          const Gap(8),
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(color: scheme.error),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const Gap(20),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _loading ? null : _login,
                        icon: _loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(PhosphorIconsRegular.signIn),
                        label: Text(_loading ? 'Masuk…' : 'Masuk'),
                      ),
                    ),
                    const Gap(10),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () => _login(offlineOnly: true),
                      child: const Text('Masuk mode offline'),
                    ),
                  ],
                ),
              ),
              const Gap(18),
              const Center(child: CheckUpdateButton()),
            ],
          ),
        ),
      ),
    );
  }
}
