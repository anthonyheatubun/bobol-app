import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/tables/transactions_table.dart';

class SyncPushResult {
  const SyncPushResult({
    required this.pushed,
    required this.failed,
    this.pulledExpenses = 0,
    this.nextCursor,
  });

  final List<({String clientId, String serverId, String status})> pushed;
  final List<({String clientId, String error})> failed;
  final int pulledExpenses;

  /// Cursor dari server (`nextCursor` / `serverTime` / `cursor`).
  /// Null bila server tidak menyediakan — pemanggil memakai fallback aman.
  final String? nextCursor;
}

abstract class TransactionRemoteDs {
  Future<SyncPushResult> syncPush({
    required List<Transaction> pending,
    String? deviceId,
    String? expensesUpdatedSince,
  });
}

class ApiTransactionRemoteDs implements TransactionRemoteDs {
  ApiTransactionRemoteDs(this._dio, this._db);

  final Dio _dio;
  final AppDatabase _db;
  final _dateFmt = DateFormat('yyyy-MM-dd');

  @override
  Future<SyncPushResult> syncPush({
    required List<Transaction> pending,
    String? deviceId,
    String? expensesUpdatedSince,
  }) async {
    final push = pending
        .map(
          (row) => {
            'clientId': row.id,
            'op': row.deletedAt != null ? 'delete' : 'upsert',
            if (row.serverId != null) 'serverId': row.serverId,
            if (row.deletedAt == null) ...{
              'amount': row.amount,
              'spendingItemId': row.spendingItemId,
              'spentAt': _dateFmt.format(row.spentAt),
              'note': row.note,
            },
          },
        )
        .toList();

    final res = await _dio.post<Map<String, dynamic>>(
      '/api/sync',
      data: {
        'deviceId': ?deviceId,
        'push': push,
        'pull': {
          'expensesUpdatedSince': expensesUpdatedSince,
          'masters': true,
        },
      },
    );

    final data = res.data ?? {};
    await _persistMasters(data['masters'] as Map<String, dynamic>?);
    final pulled = await _persistExpenses(data['expenses'] as List<dynamic>?);

    final pushedRaw = (data['pushed'] as List<dynamic>? ?? const []);
    final failedRaw = (data['failed'] as List<dynamic>? ?? const []);

    return SyncPushResult(
      pushed: pushedRaw
          .map((e) {
            final m = e as Map<String, dynamic>;
            return (
              clientId: m['clientId'] as String,
              serverId: m['id'] as String,
              status: m['status'] as String,
            );
          })
          .toList(),
      failed: failedRaw
          .map((e) {
            final m = e as Map<String, dynamic>;
            return (
              clientId: (m['clientId'] as String?) ?? '',
              error: (m['error'] as String?) ?? 'unknown',
            );
          })
          .toList(),
      pulledExpenses: pulled,
      nextCursor: _extractCursor(data),
    );
  }

  String? _extractCursor(Map<String, dynamic> data) {
    for (final key in const ['nextCursor', 'cursor', 'serverTime']) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    final pull = data['pull'];
    if (pull is Map) {
      for (final key in const ['nextCursor', 'cursor', 'serverTime']) {
        final value = pull[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
    }
    return null;
  }

  Future<void> pullMastersOnly() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/api/sync',
      data: {
        'push': <Map<String, dynamic>>[],
        'pull': {
          'expensesUpdatedSince': null,
          'masters': true,
        },
      },
    );
    await _persistMasters(res.data?['masters'] as Map<String, dynamic>?);
    await _persistExpenses(res.data?['expenses'] as List<dynamic>?);
  }

  Future<void> _persistMasters(Map<String, dynamic>? masters) async {
    if (masters == null) return;
    final cats = (masters['categories'] as List<dynamic>? ?? const [])
        .map((e) {
          final m = e as Map<String, dynamic>;
          return CategoriesCompanion.insert(
            id: m['id'] as String,
            name: m['name'] as String,
            groupKey: m['group'] as String,
            groupLabel: Value((m['groupLabel'] as String?) ?? ''),
            sort: Value((m['sort'] as num?)?.toInt() ?? 0),
            active: Value((m['active'] as bool?) ?? true),
          );
        })
        .toList();

    final items = (masters['spendingItems'] as List<dynamic>? ?? const [])
        .map((e) {
          final m = e as Map<String, dynamic>;
          return SpendingItemsCompanion.insert(
            id: m['id'] as String,
            name: m['name'] as String,
            categoryId: m['categoryId'] as String,
            sort: Value((m['sort'] as num?)?.toInt() ?? 0),
            active: Value((m['active'] as bool?) ?? true),
            budgetAmount: Value((m['budgetAmount'] as num?)?.toInt() ?? 0),
          );
        })
        .toList();

    await _db.replaceMasters(cats: cats, items: items);
  }

  Future<int> _persistExpenses(List<dynamic>? expenses) async {
    if (expenses == null || expenses.isEmpty) return 0;
    final now = DateTime.now();
    final rows = <TransactionsCompanion>[];

    for (final raw in expenses) {
      final m = raw as Map<String, dynamic>;
      final serverId = m['id'] as String?;
      final clientId = (m['clientId'] as String?)?.trim();
      final localId =
          (clientId != null && clientId.isNotEmpty) ? clientId : serverId;
      if (localId == null || localId.isEmpty) continue;

      final item = m['spendingItem'] as Map<String, dynamic>?;
      final cat = m['category'] as Map<String, dynamic>?;
      final spentRaw = m['spentAt']?.toString() ?? '';
      final spentAt = DateTime.tryParse(spentRaw) ?? now;

      rows.add(
        TransactionsCompanion(
          id: Value(localId),
          amount: Value((m['amount'] as num?)?.toInt() ?? 0),
          spendingItemId: Value((item?['id'] as String?) ?? ''),
          spendingItemName: Value((item?['name'] as String?) ?? ''),
          categoryId: Value(cat?['id'] as String?),
          categoryName: Value((cat?['name'] as String?) ?? ''),
          spentAt: Value(spentAt),
          note: Value(m['note'] as String?),
          syncStatus: const Value(SyncStatus.synced),
          createdAt: Value(spentAt),
          updatedAt: Value(now),
          serverId: Value(serverId),
        ),
      );
    }

    await _db.upsertPulledExpenses(rows);
    return rows.length;
  }
}
