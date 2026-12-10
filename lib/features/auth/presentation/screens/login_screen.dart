import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/auth/auth_service.dart';
import '../../../../core/auth/local_auth_service.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/user_facing_error.dart';
import '../../../../core/widgets/ui_kit.dart';

enum _LoginKind { offline, server }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const _serverDefaultUsername = 'anthony';

  late final TextEditingController _userCtrl;
  late final TextEditingController _passCtrl;
  _LoginKind _kind = _LoginKind.offline;
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final localUser = ref.read(localAuthServiceProvider).username;
    _userCtrl = TextEditingController(text: localUser);
    _passCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _switchKind(_LoginKind kind) {
    if (_kind == kind) return;
    setState(() {
      _kind = kind;
      _error = null;
      _obscure = true;
      if (kind == _LoginKind.offline) {
        _userCtrl.text = ref.read(localAuthServiceProvider).username;
        _passCtrl.clear();
      } else {
        final saved = ref.read(authUsernameProvider).trim();
        _userCtrl.text = saved.isEmpty ? _serverDefaultUsername : saved;
        _passCtrl.text = AuthService.dynamicPassword();
      }
    });
  }

  void _refreshServerPassword() {
    _passCtrl.text = AuthService.dynamicPassword();
  }

  Future<void> _login() async {
    final username = _userCtrl.text.trim();
    if (username.isEmpty) {
      setState(() => _error = 'Username wajib diisi');
      return;
    }
    if (_passCtrl.text.isEmpty) {
      setState(() => _error = 'Password wajib diisi');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (_kind == _LoginKind.offline) {
        await ref.read(localAuthServiceProvider).login(
              username: username,
              password: _passCtrl.text,
            );
        final prefs = ref.read(sharedPreferencesProvider);
        final workspaceReady =
            prefs.getBool(SettingsKeys.offlineWorkspaceInitialized) ?? false;
        if (!workspaceReady) {
          // Login offline pertama: mulai dari data kosong (user isi sendiri).
          await ref.read(databaseProvider).clearAllBusinessData();
          await prefs.remove(SettingsKeys.dashboardCache);
          await prefs.remove(SettingsKeys.mastersLastPulled);
          await prefs.remove(SettingsKeys.expensesUpdatedSince);
          await prefs.remove(SettingsKeys.lastSyncAt);
          final keys = prefs.getKeys()
              .where((k) => k.startsWith('report_cache_'))
              .toList();
          for (final k in keys) {
            await prefs.remove(k);
          }
          await prefs.setBool(
            SettingsKeys.offlineWorkspaceInitialized,
            true,
          );
        }
        await ref
            .read(sessionTypeProvider.notifier)
            .setSession(SessionType.offline);
        ref.invalidate(authLoggedInProvider);
        ref.invalidate(syncUiStatusProvider);
        ref.invalidate(categoriesProvider);
        ref.invalidate(spendingItemsProvider);
        ref.invalidate(mastersLastPulledProvider);
        if (mounted) context.go('/');
        return;
      }

      // Server / hybrid (owner).
      _refreshServerPassword();
      await ref.read(dioProvider.future);
      await ref.read(authUsernameProvider.notifier).setUsername(username);
      await ref.read(authServiceProvider).login(
            username: username,
            password: _passCtrl.text,
          );
      await ref
          .read(sessionTypeProvider.notifier)
          .setSession(SessionType.hybrid);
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
      if (mounted) context.go('/');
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
    final offline = _kind == _LoginKind.offline;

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
                offline
                    ? 'Catat pengeluaran penuh offline di perangkat ini.'
                    : 'Login server untuk sync hybrid ke spending-monitor.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const Gap(22),
              SegmentedButton<_LoginKind>(
                segments: const [
                  ButtonSegment(
                    value: _LoginKind.offline,
                    icon: Icon(PhosphorIconsRegular.house),
                    label: Text('Offline'),
                  ),
                  ButtonSegment(
                    value: _LoginKind.server,
                    icon: Icon(PhosphorIconsRegular.cloud),
                    label: Text('Server'),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: _loading
                    ? null
                    : (s) => _switchKind(s.first),
              ),
              const Gap(18),
              SurfaceCard(
                child: Column(
                  children: [
                    TextField(
                      controller: _userCtrl,
                      textInputAction: TextInputAction.next,
                      enabled: !_loading,
                      decoration: InputDecoration(
                        labelText: 'Username',
                        hintText: offline
                            ? LocalAuthService.defaultUsername
                            : _serverDefaultUsername,
                        prefixIcon: const Icon(PhosphorIconsRegular.user),
                      ),
                    ),
                    const Gap(14),
                    TextField(
                      controller: _passCtrl,
                      obscureText: _obscure,
                      enabled: !_loading,
                      onSubmitted: (_) => _loading ? null : _login(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        helperText: offline
                            ? 'Default: admin / admin (bisa diganti di Pengaturan)'
                            : 'Dinamis: 911 + HHmm + * (Jakarta)',
                        prefixIcon: const Icon(PhosphorIconsRegular.lock),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!offline)
                              IconButton(
                                tooltip: 'Perbarui password',
                                onPressed:
                                    _loading ? null : _refreshServerPassword,
                                icon: const Icon(
                                  PhosphorIconsRegular.arrowsClockwise,
                                ),
                              ),
                            IconButton(
                              tooltip: _obscure ? 'Tampilkan' : 'Sembunyikan',
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? PhosphorIconsRegular.eye
                                    : PhosphorIconsRegular.eyeSlash,
                              ),
                            ),
                          ],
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
                            : Icon(
                                offline
                                    ? PhosphorIconsRegular.house
                                    : PhosphorIconsRegular.signIn,
                              ),
                        label: Text(
                          _loading
                              ? 'Masuk…'
                              : (offline ? 'Masuk offline' : 'Masuk server'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
