import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import 'masters_remote_ds.dart';

const _categoryGroupLabels = <String, String>{
  'WAJIB': 'Wajib',
  'SELF_CARE': 'Self Care',
  'HIBURAN': 'Hiburan',
  'WISHLIST': 'Wishlist',
  'LAINNYA': 'Lainnya',
};

/// Master CRUD: lokal murni di sesi offline, API + pull di hybrid.
class MastersRepository {
  MastersRepository({
    required AppDatabase db,
    required MastersRemoteDs remote,
    required bool Function() isOfflineSession,
    Uuid? uuid,
  })  : _db = db,
        _remote = remote,
        _isOfflineSession = isOfflineSession,
        _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final MastersRemoteDs _remote;
  final bool Function() _isOfflineSession;
  final Uuid _uuid;

  Future<void> pullFromServer() {
    if (_isOfflineSession()) {
      throw StateError('Mode offline — tarik master dimatikan');
    }
    return _remote.pullFromServer();
  }

  Future<void> createCategory({
    required String name,
    required String group,
    int sort = 0,
  }) async {
    if (_isOfflineSession()) {
      final id = _uuid.v4();
      await _db.upsertCategoryRow(
        CategoriesCompanion.insert(
          id: id,
          name: name.trim(),
          groupKey: group,
          groupLabel: Value(_categoryGroupLabels[group] ?? group),
          sort: Value(sort),
        ),
      );
      return;
    }
    await _remote.createCategory(name: name, group: group, sort: sort);
  }

  Future<void> updateCategory({
    required String id,
    required String name,
    required String group,
    int? sort,
    bool? active,
  }) async {
    if (_isOfflineSession()) {
      await _db.upsertCategoryRow(
        CategoriesCompanion(
          id: Value(id),
          name: Value(name.trim()),
          groupKey: Value(group),
          groupLabel: Value(_categoryGroupLabels[group] ?? group),
          sort: sort == null ? const Value.absent() : Value(sort),
          active: active == null ? const Value.absent() : Value(active),
        ),
      );
      return;
    }
    await _remote.updateCategory(
      id: id,
      name: name,
      group: group,
      sort: sort,
      active: active,
    );
  }

  Future<void> deleteCategory(String id) async {
    if (_isOfflineSession()) {
      await _db.softDeleteCategory(id);
      return;
    }
    await _remote.deleteCategory(id);
  }

  Future<void> createSpendingItem({
    required String name,
    required String categoryId,
    int sort = 0,
    int budgetAmount = 0,
  }) async {
    if (_isOfflineSession()) {
      await _db.upsertSpendingItemRow(
        SpendingItemsCompanion.insert(
          id: _uuid.v4(),
          name: name.trim(),
          categoryId: categoryId,
          sort: Value(sort),
          budgetAmount: Value(budgetAmount),
        ),
      );
      return;
    }
    await _remote.createSpendingItem(
      name: name,
      categoryId: categoryId,
      sort: sort,
      budgetAmount: budgetAmount,
    );
  }

  Future<void> updateSpendingItem({
    required String id,
    required String name,
    required String categoryId,
    int? sort,
    bool? active,
    int? budgetAmount,
  }) async {
    if (_isOfflineSession()) {
      await _db.upsertSpendingItemRow(
        SpendingItemsCompanion(
          id: Value(id),
          name: Value(name.trim()),
          categoryId: Value(categoryId),
          sort: sort == null ? const Value.absent() : Value(sort),
          active: active == null ? const Value.absent() : Value(active),
          budgetAmount:
              budgetAmount == null ? const Value.absent() : Value(budgetAmount),
        ),
      );
      return;
    }
    await _remote.updateSpendingItem(
      id: id,
      name: name,
      categoryId: categoryId,
      sort: sort,
      active: active,
      budgetAmount: budgetAmount,
    );
  }

  Future<void> deleteSpendingItem(String id) async {
    if (_isOfflineSession()) {
      await _db.softDeleteSpendingItem(id);
      return;
    }
    await _remote.deleteSpendingItem(id);
  }
}
