import 'dart:async';
import 'dart:convert';

import 'package:bobol_app/core/database/app_database.dart';
import 'package:bobol_app/core/database/tables/transactions_table.dart';
import 'package:bobol_app/core/network/connectivity_gate.dart';
import 'package:bobol_app/core/settings/settings_keys.dart';
import 'package:bobol_app/core/sync/sync_service.dart';
import 'package:bobol_app/features/transactions/data/transaction_remote_ds.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeGate extends ConnectivityGate {
  _FakeGate() : super(dio: () => throw UnimplementedError());

  bool allowed = true;

  @override
  Future<bool> hasNetwork() async => allowed;

  @override
  Future<bool> canSync({bool forceMockOnline = false}) async => allowed;
}

class _FakeRemote implements TransactionRemoteDs {
  _FakeRemote(this.handler);

  Future<SyncPushResult> Function(
    List<Transaction> pending,
    String? cursor,
  ) handler;

  int calls = 0;
  final List<List<Transaction>> pushedSnapshots = [];
  final List<String?> cursors = [];

  @override
  Future<SyncPushResult> syncPush({
    required List<Transaction> pending,
    String? deviceId,
    String? expensesUpdatedSince,
  }) async {
    calls++;
    pushedSnapshots.add(List.of(pending));
    cursors.add(expensesUpdatedSince);
    return handler(pending, expensesUpdatedSince);
  }
}

TransactionsCompanion _tx({
  required String id,
  SyncStatus status = SyncStatus.pending,
  String? serverId,
  DateTime? deletedAt,
}) {
  final now = DateTime.now();
  return TransactionsCompanion(
    id: Value(id),
    amount: const Value(10000),
    spendingItemId: const Value('item-1'),
    spendingItemName: const Value('Kopi'),
    spentAt: Value(now),
    syncStatus: Value(status),
    createdAt: Value(now),
    updatedAt: Value(now),
    serverId: Value(serverId),
    deletedAt: Value(deletedAt),
  );
}

void main() {
  late AppDatabase db;
  late SharedPreferences prefs;
  late _FakeGate gate;
  late _FakeRemote remote;
  late SyncService service;
  bool offlineSession = false;

  SyncService buildService() => SyncService(
        db: db,
        remote: remote,
        connectivityGate: gate,
        prefs: prefs,
        deviceId: 'device-test',
        forceMockOnline: () => false,
        isOfflineSession: () => offlineSession,
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gate = _FakeGate();
    offlineSession = false;
    remote = _FakeRemote(
      (pending, cursor) async => SyncPushResult(
        pushed: pending
            .map((e) => (clientId: e.id, serverId: 'srv-${e.id}', status: 'ok'))
            .toList(),
        failed: const [],
      ),
    );
    service = buildService();
  });

  tearDown(() async {
    await db.close();
  });

  test('pushes pending rows, marks synced, and stores server cursor', () async {
    await db.upsertTransaction(_tx(id: 'p1'));
    remote.handler = (pending, cursor) async => SyncPushResult(
          pushed: [
            (clientId: 'p1', serverId: 'srv-1', status: 'ok'),
          ],
          failed: const [],
          pulledExpenses: 2,
          nextCursor: 'server-cursor-123',
        );

    final result = await service.trySync();

    expect(result, 3);
    final row = await db.getTransactionById('p1');
    expect(row, isNotNull);
    expect(row!.syncStatus, SyncStatus.synced);
    expect(row.serverId, 'srv-1');
    expect(
      prefs.getString(SettingsKeys.expensesUpdatedSince),
      'server-cursor-123',
    );
    expect(service.lastError, isNull);
  });

  test('marks failed rows and retries them on next sync', () async {
    await db.upsertTransaction(_tx(id: 'p1'));
    remote.handler = (pending, cursor) async => SyncPushResult(
          pushed: const [],
          failed: const [
            (clientId: 'p1', error: 'boom'),
          ],
        );

    await service.trySync();
    final failedRow = await db.getTransactionById('p1');
    expect(failedRow!.syncStatus, SyncStatus.failed);
    expect(service.lastError, contains('boom'));

    remote.handler = (pending, cursor) async => SyncPushResult(
          pushed: [
            (clientId: 'p1', serverId: 'srv-1', status: 'ok'),
          ],
          failed: const [],
        );
    await service.trySync();
    final syncedRow = await db.getTransactionById('p1');
    expect(syncedRow!.syncStatus, SyncStatus.synced);
    expect(service.lastError, isNull);
  });

  test('fallback cursor uses clock-skew overlap when server sends none',
      () async {
    final before = DateTime.now().toUtc();
    await service.trySync();
    final stored = prefs.getString(SettingsKeys.expensesUpdatedSince);
    expect(stored, isNotNull);
    final cursor = DateTime.parse(stored!);
    // Kurang lebih now - 2 menit.
    expect(
      cursor.isBefore(before.subtract(const Duration(minutes: 1))),
      isTrue,
    );
    expect(
      cursor.isAfter(before.subtract(const Duration(minutes: 3))),
      isTrue,
    );
  });

  test('tombstone is pushed and removed after server confirms', () async {
    await db.upsertTransaction(
      _tx(id: 'p1', status: SyncStatus.synced, serverId: 'srv-1'),
    );
    await db.markTransactionDeleted('p1');

    // Tidak muncul di list UI, tapi masih di outbox.
    expect(await db.getAllTransactions(), isEmpty);
    final outbox = await db.getPendingTransactions();
    expect(outbox.map((e) => e.id), ['p1']);
    expect(outbox.first.deletedAt, isNotNull);

    await service.trySync();

    expect(await db.getTransactionRowById('p1'), isNull);
    expect(await db.getPendingTransactions(), isEmpty);
    expect(remote.pushedSnapshots.first.single.deletedAt, isNotNull);
  });

  test('coalesces sync called while another sync is running', () async {
    final firstGate = Completer<void>();
    var call = 0;
    remote.handler = (pending, cursor) async {
      call++;
      if (call == 1) {
        await firstGate.future;
      }
      return SyncPushResult(
        pushed: pending
            .map((e) => (clientId: e.id, serverId: 'srv-${e.id}', status: 'ok'))
            .toList(),
        failed: const [],
      );
    };

    final f1 = service.trySync();
    await Future<void>.delayed(Duration.zero);
    expect(remote.calls, 1);

    // Panggilan kedua saat sync berjalan → minta putaran ulang.
    final f2 = service.trySync();
    await Future<void>.delayed(Duration.zero);
    firstGate.complete();

    await Future.wait([f1, f2]);
    expect(remote.calls, 2);
  });

  test('offline session skips sync without touching remote', () async {
    offlineSession = true;
    await db.upsertTransaction(_tx(id: 'p1'));

    final result = await service.trySync();

    expect(result, 0);
    expect(remote.calls, 0);
    expect(service.lastError, isNull);
  });

  test('unreachable gate sets lastError and skips remote', () async {
    gate.allowed = false;
    await db.upsertTransaction(_tx(id: 'p1'));

    final result = await service.trySync();

    expect(result, 0);
    expect(remote.calls, 0);
    expect(service.lastError, contains('dilewati'));
  });

  test('remote payload sends delete op for tombstone and parses cursor',
      () async {
    String? capturedBody;
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://example.test',
        validateStatus: (code) => code != null && code < 400,
      ),
    );
    dio.httpClientAdapter = _FakeAdapter((options) async {
      capturedBody = jsonEncode(options.data);
      return ResponseBody.fromString(
        jsonEncode({
          'pushed': [
            {'clientId': 'tomb-1', 'id': 'srv-tomb', 'status': 'ok'},
          ],
          'failed': [],
          'expenses': [],
          'nextCursor': 'cursor-abc',
        }),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    });

    final now = DateTime(2026, 1, 2);
    final tomb = Transaction(
      id: 'tomb-1',
      amount: 1000,
      spendingItemId: 'item-1',
      spendingItemName: 'Kopi',
      categoryId: null,
      categoryName: '',
      spentAt: now,
      note: null,
      syncStatus: SyncStatus.pending,
      createdAt: now,
      updatedAt: now,
      serverId: 'srv-tomb',
      deletedAt: now,
    );
    final normal = Transaction(
      id: 'up-1',
      amount: 2000,
      spendingItemId: 'item-1',
      spendingItemName: 'Kopi',
      categoryId: null,
      categoryName: '',
      spentAt: now,
      note: 'catatan',
      syncStatus: SyncStatus.pending,
      createdAt: now,
      updatedAt: now,
      serverId: null,
      deletedAt: null,
    );

    final remoteDs = ApiTransactionRemoteDs(dio, db);
    final result = await remoteDs.syncPush(
      pending: [tomb, normal],
      deviceId: 'dev-1',
      expensesUpdatedSince: 'old-cursor',
    );

    expect(result.nextCursor, 'cursor-abc');
    final body = jsonDecode(capturedBody!) as Map<String, dynamic>;
    final push = body['push'] as List<dynamic>;
    final tombPayload = push[0] as Map<String, dynamic>;
    expect(tombPayload['op'], 'delete');
    expect(tombPayload['clientId'], 'tomb-1');
    expect(tombPayload['serverId'], 'srv-tomb');
    expect(tombPayload.containsKey('amount'), isFalse);
    final normalPayload = push[1] as Map<String, dynamic>;
    expect(normalPayload['op'], 'upsert');
    expect(normalPayload['amount'], 2000);
    expect(normalPayload['note'], 'catatan');
  });
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      onFetch(options);

  @override
  void close({bool force = false}) {}
}
