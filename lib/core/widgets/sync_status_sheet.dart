import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../providers/core_providers.dart';
import '../sync/pull_to_sync.dart';
import '../sync/sync_status.dart';
import '../utils/date_formatters.dart';
import '../utils/user_facing_error.dart';
import 'sync_status_badge.dart';
import 'ui_kit.dart';

Future<void> showSyncStatusSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => const _SyncStatusSheet(),
  );
}

class _SyncStatusSheet extends ConsumerStatefulWidget {
  const _SyncStatusSheet();

  @override
  ConsumerState<_SyncStatusSheet> createState() => _SyncStatusSheetState();
}

class _SyncStatusSheetState extends ConsumerState<_SyncStatusSheet> {
  bool _busy = false;

  Future<void> _syncNow() async {
    setState(() => _busy = true);
    try {
      await pullToSync(ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sinkronisasi selesai')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyErrorMessage(e))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusAsync = ref.watch(syncUiStatusProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: statusAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => AppErrorState(
          error: e,
          onRetry: () => ref.invalidate(syncUiStatusProvider),
        ),
        data: (SyncUiStatus s) {
          if (s.offlineMode) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Mode offline',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Gap(12),
                SyncStatusBadge(status: s),
                const Gap(14),
                Text(
                  'Data hanya di perangkat ini. Sync server tidak aktif. '
                  'Login Server (pemilik) untuk mode hybrid.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const Gap(18),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Mengerti'),
                ),
              ],
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Status sinkronisasi',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Gap(12),
              SyncStatusBadge(status: s),
              const Gap(14),
              _InfoLine(
                icon: PhosphorIconsRegular.wifiHigh,
                label: 'Jaringan',
                value: s.isNetworkUp ? 'Terhubung' : 'Tidak ada jaringan',
              ),
              _InfoLine(
                icon: PhosphorIconsRegular.cloud,
                label: 'Server',
                value: s.isServerReachable ? 'Respons' : 'Tidak respons',
              ),
              _InfoLine(
                icon: PhosphorIconsRegular.queue,
                label: 'Antrian',
                value: s.pendingCount > 0
                    ? '${s.pendingCount} menunggu sync'
                    : 'Kosong',
              ),
              _InfoLine(
                icon: PhosphorIconsRegular.clock,
                label: 'Terakhir sync',
                value: s.lastSyncAt == null
                    ? 'Belum pernah'
                    : '${AppDates.day(s.lastSyncAt)} · ${DateFormat.Hm().format(s.lastSyncAt!)}',
              ),
              if (s.lastError != null) ...[
                const Gap(8),
                Text(
                  friendlyErrorMessage(s.lastError!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ],
              const Gap(18),
              FilledButton.icon(
                onPressed: _busy ? null : _syncNow,
                icon: _busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(PhosphorIconsRegular.arrowsClockwise),
                label: Text(_busy ? 'Menyinkronkan…' : 'Sync sekarang'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const Gap(10),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
