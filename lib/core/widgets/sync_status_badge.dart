import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../sync/sync_status.dart';
import 'sync_status_sheet.dart';

class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({
    super.key,
    required this.status,
    this.onTap,
    this.enableDefaultSheet = true,
  }) : loading = false;

  const SyncStatusBadge.loading({super.key})
      : status = null,
        loading = true,
        onTap = null,
        enableDefaultSheet = false;

  final SyncUiStatus? status;
  final bool loading;
  final VoidCallback? onTap;
  final bool enableDefaultSheet;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (loading || status == null) {
      return Semantics(
        label: 'Status sync sedang dimuat',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 1.6,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Gap(6),
              Text(
                'Sync…',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    final current = status!;
    final (icon, bg, fg) = current.offlineMode
        ? (
            PhosphorIconsRegular.house,
            scheme.secondaryContainer,
            scheme.onSecondaryContainer,
          )
        : switch ((
            current.isNetworkUp,
            current.isServerReachable,
            current.hasPending,
          )) {
            (false, _, _) => (
                PhosphorIconsRegular.wifiSlash,
                scheme.errorContainer,
                scheme.onErrorContainer,
              ),
            (true, false, _) => (
                PhosphorIconsRegular.cloudSlash,
                scheme.tertiaryContainer,
                scheme.onTertiaryContainer,
              ),
            (true, true, true) => (
                PhosphorIconsRegular.cloudArrowUp,
                scheme.primaryContainer,
                scheme.onPrimaryContainer,
              ),
            _ => (
                PhosphorIconsRegular.cloudCheck,
                scheme.primaryContainer,
                scheme.onPrimaryContainer,
              ),
          };

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const Gap(6),
          Text(
            current.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );

    final handler = onTap ??
        (enableDefaultSheet ? () => showSyncStatusSheet(context) : null);

    return Semantics(
      button: handler != null,
      label: 'Status sync: ${current.label}',
      child: handler == null
          ? badge
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: handler,
                borderRadius: BorderRadius.circular(999),
                child: badge,
              ),
            ),
    );
  }
}
