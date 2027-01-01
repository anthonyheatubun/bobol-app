import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bobol_app/features/reports/data/assets_api.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = options.path;
    Object body;
    if (options.method == 'GET' && path == '/api/assets') {
      body = [
        {
          'id': 'a1',
          'name': 'Cash',
          'type': 'CASH',
          'typeLabel': 'Cash',
          'balance': 100,
          'active': true,
        },
        {
          'id': 'a0',
          'name': 'Lama',
          'type': 'CASH',
          'typeLabel': 'Cash',
          'balance': 0,
          'active': false,
        },
      ];
    } else if (options.method == 'DELETE') {
      body = {'ok': true};
    } else if (path.endsWith('/month-stat')) {
      body = {'id': 'a1'};
    } else {
      body = {'id': 'a1', 'name': 'Cash'};
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _RecordingAdapter adapter;
  late AssetsApi api;

  setUp(() {
    adapter = _RecordingAdapter();
    api = AssetsApi(
      Dio(BaseOptions(baseUrl: 'http://example.test'))
        ..httpClientAdapter = adapter,
    );
  });

  test('list passes active=0 and parses rows', () async {
    final rows = await api.list(includeInactive: true);
    expect(rows, hasLength(2));
    expect(rows.first['active'], true);
    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.queryParameters['active'], '0');
    expect(adapter.requests.single.queryParameters.containsKey('month'), false);
  });

  test('create posts name, type, balance', () async {
    await api.create(name: ' Emas ', type: 'EMAS', balance: 500000);
    final req = adapter.requests.single;
    expect(req.method, 'POST');
    expect(req.path, '/api/assets');
    expect(req.data, {
      'name': 'Emas',
      'type': 'EMAS',
      'balance': 500000,
      'sort': 0,
    });
  });

  test('update omits null fields and can reactivate', () async {
    await api.update('a0', name: 'Lama', active: true);
    final req = adapter.requests.single;
    expect(req.method, 'PUT');
    expect(req.path, '/api/assets/a0');
    expect(req.data, {'name': 'Lama', 'active': true});
  });

  test('delete calls DELETE /api/assets/:id', () async {
    await api.delete('a1');
    final req = adapter.requests.single;
    expect(req.method, 'DELETE');
    expect(req.path, '/api/assets/a1');
  });

  test('setMonthStat sends null opening/closing and sync flag', () async {
    await api.setMonthStat(
      assetId: 'a1',
      month: '2027-01',
      openingBalance: null,
      penambah: 1500000,
      closingBalance: null,
    );
    final req = adapter.requests.single;
    expect(req.method, 'PUT');
    expect(req.path, '/api/assets/a1/month-stat');
    expect(req.data, {
      'month': '2027-01',
      'openingBalance': null,
      'penambah': 1500000,
      'closingBalance': null,
      'syncAssetBalance': true,
    });
  });

  test('list can scope summary to a month', () async {
    await api.list(month: '2027-01');
    final req = adapter.requests.single;
    expect(req.queryParameters['active'], '1');
    expect(req.queryParameters['month'], '2027-01');
  });
}
