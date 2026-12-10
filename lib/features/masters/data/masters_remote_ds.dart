import 'package:dio/dio.dart';

import '../../../core/database/app_database.dart';
import '../../transactions/data/transaction_remote_ds.dart';

class MastersRemoteDs {
  MastersRemoteDs(this._dio, this._db, this._syncRemote);

  final Dio _dio;
  final AppDatabase _db;
  final ApiTransactionRemoteDs _syncRemote;

  Future<void> pullFromServer() => _syncRemote.pullMastersOnly();

  Future<void> createCategory({
    required String name,
    required String group,
    int sort = 0,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/categories',
      data: {
        'name': name.trim(),
        'group': group,
        'sort': sort,
      },
    );
    await pullFromServer();
  }

  Future<void> updateCategory({
    required String id,
    required String name,
    required String group,
    int? sort,
    bool? active,
  }) async {
    await _dio.put<Map<String, dynamic>>(
      '/api/categories/$id',
      data: {
        'name': name.trim(),
        'group': group,
        if (sort != null) 'sort': sort,
        if (active != null) 'active': active,
      },
    );
    await pullFromServer();
  }

  Future<void> deleteCategory(String id) async {
    await _dio.delete<void>('/api/categories/$id');
    await pullFromServer();
  }

  Future<void> createSpendingItem({
    required String name,
    required String categoryId,
    int sort = 0,
    int budgetAmount = 0,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/spending-items',
      data: {
        'name': name.trim(),
        'categoryId': categoryId,
        'sort': sort,
        'budgetAmount': budgetAmount,
      },
    );
    await pullFromServer();
  }

  Future<void> updateSpendingItem({
    required String id,
    required String name,
    required String categoryId,
    int? sort,
    bool? active,
    int? budgetAmount,
  }) async {
    await _dio.put<Map<String, dynamic>>(
      '/api/spending-items/$id',
      data: {
        'name': name.trim(),
        'categoryId': categoryId,
        if (sort != null) 'sort': sort,
        if (active != null) 'active': active,
        if (budgetAmount != null) 'budgetAmount': budgetAmount,
      },
    );
    await pullFromServer();
  }

  Future<void> deleteSpendingItem(String id) async {
    await _dio.delete<void>('/api/spending-items/$id');
    await pullFromServer();
  }

  Stream<List<Category>> watchCategories() => _db.watchCategories();

  Stream<List<SpendingItem>> watchSpendingItems() => _db.watchSpendingItems();
}
