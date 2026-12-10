import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Maps spending category / group keys to a consistent Phosphor icon.
abstract final class CategoryIcons {
  static const groupOrder = [
    'WAJIB',
    'SELF_CARE',
    'HIBURAN',
    'WISHLIST',
    'LAINNYA',
  ];

  static String normalizeGroupKey(String? raw) {
    final key = (raw ?? '').trim().toUpperCase().replaceAll(' ', '_');
    if (key.isEmpty) return 'LAINNYA';
    if (groupOrder.contains(key)) return key;

    final lower = (raw ?? '').trim().toLowerCase();
    if (lower.contains('wajib') ||
        lower.contains('pokok') ||
        lower.contains('tagihan') ||
        lower.contains('utilit')) {
      return 'WAJIB';
    }
    if (lower.contains('self') ||
        lower.contains('perawatan') ||
        lower.contains('kesehatan') ||
        lower.contains('olahraga')) {
      return 'SELF_CARE';
    }
    if (lower.contains('hiburan') ||
        lower.contains('entertainment') ||
        lower.contains('makan') ||
        lower.contains('nongkrong')) {
      return 'HIBURAN';
    }
    if (lower.contains('wish') ||
        lower.contains('impian') ||
        lower.contains('invest')) {
      return 'WISHLIST';
    }
    return 'LAINNYA';
  }

  static String groupLabel(String? raw, {String? fallbackLabel}) {
    final trimmedFallback = fallbackLabel?.trim();
    if (trimmedFallback != null && trimmedFallback.isNotEmpty) {
      return trimmedFallback;
    }
    final original = (raw ?? '').trim();
    final key = original.toUpperCase().replaceAll(' ', '_');
    return switch (key) {
      'WAJIB' => 'Wajib',
      'SELF_CARE' => 'Self Care',
      'HIBURAN' => 'Hiburan',
      'WISHLIST' => 'Wishlist',
      'LAINNYA' => 'Lainnya',
      _ => original.isEmpty ? 'Lainnya' : original,
    };
  }

  static IconData iconForGroup(String? raw) {
    final key = (raw ?? '').trim().toUpperCase().replaceAll(' ', '_');
    return switch (key) {
      'WAJIB' => PhosphorIconsRegular.house,
      'SELF_CARE' => PhosphorIconsRegular.heart,
      'HIBURAN' => PhosphorIconsRegular.gameController,
      'WISHLIST' => PhosphorIconsRegular.gift,
      _ => PhosphorIconsRegular.tag,
    };
  }

  /// Prefer groupKey; fall back to category/item name heuristics.
  static IconData iconFor({
    String? groupKey,
    String? categoryName,
    String? itemName,
  }) {
    if (groupKey != null && groupKey.trim().isNotEmpty) {
      return iconForGroup(groupKey);
    }
    final fromCategory = categoryName?.trim() ?? '';
    if (fromCategory.isNotEmpty) {
      return iconForGroup(fromCategory);
    }
    return iconForGroup(itemName);
  }

  static Color colorFor(BuildContext context, String? raw) {
    final scheme = Theme.of(context).colorScheme;
    return switch (normalizeGroupKey(raw)) {
      'WAJIB' => scheme.primary,
      'SELF_CARE' => scheme.tertiary,
      'HIBURAN' => scheme.secondary,
      'WISHLIST' => scheme.primary.withValues(alpha: 0.85),
      _ => scheme.onSurfaceVariant,
    };
  }
}
