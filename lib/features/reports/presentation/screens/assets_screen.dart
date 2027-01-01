import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../providers/reports_providers.dart';
import '../widgets/asset_dialogs.dart';
import '../widgets/month_selector.dart';
import '../widgets/offline_finance_dialogs.dart';

/// Kelola aset: daftar aktif + nonaktif, tambah, edit, nonaktifkan/aktifkan.
/// Online memakai API spending-monitor; sesi offline memakai DB lokal.
class AssetsScreen extends ConsumerWidget {
  const AssetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(isOfflineSessionProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola aset'),
        actions: [
          if (!offline)
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: () async {
                ref.invalidate(assetsListProvider);
                await ref.read(assetsListProvider.future);
              },
              icon: const Icon(PhosphorIconsRegular.arrowsClockwise),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-assets-manage',
        onPressed: () {
          if (offline) {
            showOfflineAssetDialog(context, ref);
          } else {
            showAssetFormDialog(context, ref);
          }
        },
        icon: const Icon(PhosphorIconsRegular.plus),
        label: const Text('Tambah aset'),
      ),
      body: AppScaffoldBackground(
        child: offline ? const _OfflineAssetsBody() : const _OnlineAssetsBody(),
      ),
    );
  }
}

class _OnlineAssetsBody extends ConsumerWidget {
  const _OnlineAssetsBody();

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(assetsListProvider);
    await ref.read(assetsListProvider.future);
  }

  Future<void> _menu(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> a,
  ) async {
    final id = '${a['id']}';
    final name = '${a['name']}';
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(PhosphorIconsRegular.pencilSimple),
              title: const Text('Edit aset'),
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
            ListTile(
              leading: const Icon(PhosphorIconsRegular.trash),
              title: Text(
                'Nonaktifkan aset',
                style: TextStyle(color: Theme.of(ctx).colorScheme.error),
              ),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
            const Gap(8),
          ],
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'edit') {
      await showAssetFormDialog(
        context,
        ref,
        assetId: id,
        initialName: name,
        initialType: '${a['type'] ?? 'CASH'}',
        initialBalance: (a['balance'] as num?)?.toInt() ?? 0,
      );
      return;
    }
    if (choice == 'delete') {
      final ok = await confirmDeactivateAsset(context, name);
      if (!ok || !context.mounted) return;
      try {
        await ref.read(assetsApiProvider).delete(id);
        invalidateAssetViews(ref);
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Aset dinonaktifkan')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(assetApiError(e))));
        }
      }
    }
  }

  Future<void> _reactivate(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    try {
      await ref.read(assetsApiProvider).update(id, active: true);
      invalidateAssetViews(ref);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Aset diaktifkan')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(assetApiError(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(assetsListProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: async.when(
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
              hint: 'Tarik ke bawah untuk coba lagi.',
              onRetry: () => _refresh(ref),
            ),
          ],
        ),
        data: (all) {
          final active = all.where((a) => a['active'] == true).toList();
          final inactive = all.where((a) => a['active'] != true).toList();
          if (all.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 100),
              children: const [
                AppEmptyState(
                  icon: PhosphorIconsRegular.vault,
                  title: 'Belum ada aset',
                  subtitle: 'Tambahkan aset pertama lewat tombol +.',
                ),
              ],
            );
          }
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            children: [
              SectionHeader(title: 'Aktif', subtitle: '${active.length} aset'),
              const Gap(8),
              if (active.isEmpty)
                const SectionEmptyHint(message: 'Tidak ada aset aktif.')
              else
                ...active.map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _menu(context, ref, a),
                      child: _AssetRowCard(
                        asset: a,
                        active: true,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),
              if (inactive.isNotEmpty) ...[
                const Gap(16),
                SectionHeader(
                  title: 'Nonaktif',
                  subtitle: '${inactive.length} aset · riwayat tetap tersimpan',
                ),
                const Gap(8),
                ...inactive.map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _AssetRowCard(
                      asset: a,
                      active: false,
                      color: scheme.outline,
                      trailing: TextButton(
                        onPressed: () =>
                            _reactivate(context, ref, '${a['id']}'),
                        child: const Text('Aktifkan'),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AssetRowCard extends StatelessWidget {
  const _AssetRowCard({
    required this.asset,
    required this.active,
    required this.color,
    this.trailing,
  });

  final Map<String, dynamic> asset;
  final bool active;
  final Color color;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final balance = (asset['balance'] as num?) ?? 0;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          IconBadge(icon: PhosphorIconsRegular.vault, size: 40, color: color),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${asset['name']}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: active ? scheme.onSurface : scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${asset['typeLabel'] ?? asset['type']} · saldo ${idrFormat.format(balance)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _OfflineAssetsBody extends ConsumerWidget {
  const _OfflineAssetsBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return StreamBuilder<List<Asset>>(
      stream: db.watchActiveAssets(),
      builder: (context, snap) {
        if (!snap.hasData && snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final assets = snap.data ?? const <Asset>[];
        if (assets.isEmpty) {
          return const Center(
            child: AppEmptyState(
              icon: PhosphorIconsRegular.vault,
              title: 'Belum ada aset',
              subtitle: 'Tambahkan aset pertama lewat tombol +.',
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            SectionHeader(
              title: 'Aktif',
              subtitle: '${assets.length} aset · tersimpan lokal',
            ),
            const Gap(8),
            ...assets.map(
              (a) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => showOfflineAssetDialog(
                    context,
                    ref,
                    assetId: a.id,
                    initialName: a.name,
                    initialTypeKey: a.typeKey,
                  ),
                  child: SurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        IconBadge(
                          icon: PhosphorIconsRegular.vault,
                          size: 40,
                          color: scheme.primary,
                        ),
                        const Gap(12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurface,
                                ),
                              ),
                              Text(
                                a.typeLabel.isEmpty ? a.typeKey : a.typeLabel,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
