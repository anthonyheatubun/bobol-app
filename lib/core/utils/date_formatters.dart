import 'package:intl/intl.dart';

/// Shared Indonesian date labels.
abstract final class AppDates {
  static final _month = DateFormat('MMMM yyyy', 'id');
  static final _day = DateFormat('dd MMMM yyyy', 'id');

  /// `2026-12` / DateTime → `Desember 2026`
  static String month(Object? value) {
    final d = _parseMonth(value);
    if (d == null) return value?.toString() ?? '-';
    return _month.format(d);
  }

  /// `2026-12-02` / DateTime → `02 Desember 2026`
  static String day(Object? value) {
    final d = _parseDay(value);
    if (d == null) return value?.toString() ?? '-';
    return _day.format(d);
  }

  static DateTime? _parseMonth(Object? value) {
    if (value is DateTime) return DateTime(value.year, value.month);
    final s = value?.toString().trim() ?? '';
    if (s.isEmpty) return null;
    final parts = s.split('-');
    if (parts.length >= 2) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (y != null && m != null) return DateTime(y, m);
    }
    return DateTime.tryParse(s);
  }

  static DateTime? _parseDay(Object? value) {
    if (value is DateTime) {
      return DateTime(value.year, value.month, value.day);
    }
    final s = value?.toString().trim() ?? '';
    if (s.isEmpty) return null;
    final parsed = DateTime.tryParse(s);
    if (parsed != null) {
      return DateTime(parsed.year, parsed.month, parsed.day);
    }
    return _parseMonth(s);
  }

  static int compareNewestFirst(Object? a, Object? b) {
    final da = _parseDay(a) ?? DateTime.fromMillisecondsSinceEpoch(0);
    final db = _parseDay(b) ?? DateTime.fromMillisecondsSinceEpoch(0);
    return db.compareTo(da);
  }
}
