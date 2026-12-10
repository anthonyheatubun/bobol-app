import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import 'masters_remote_ds.dart';

/// Default group hybrid/server (API spending-monitor).
const defaultCategoryGroupLabels = <String, String>{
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

  Stream<List<SpendingGroup>> watchSpendingGroups() =>
      _db.watchActiveSpendingGroups();

  Future<void> pullFromServer() {
    if (_isOfflineSession()) {
      throw StateError('Mode offline — tarik master dimatikan');
    }
    return _remote.pullFromServer();
  }

  static String slugGroupKey(String label) {
    final base = label
        .trim()
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return base.isEmpty ? 'GROUP' : base;
  }

  Future<String> _resolveGroupLabel(String groupKey) async {
    final custom = await _db.getSpendingGroupByKey(groupKey);
    if (custom != null) return custom.label;
    return defaultCategoryGroupLabels[groupKey] ?? groupKey;
  }

  Future<SpendingGroup> createSpendingGroup({
    required String label,
    int sort = 0,
  }) async {
    if (!_isOfflineSession()) {
      throw StateError('Tambah group hanya di mode offline');
    }
    final trimmed = label.trim();
    if (trimmed.isEmpty) {
      throw StateError('Nama group wajib diisi');
    }
    var key = slugGroupKey(trimmed);
    final existing = await _db.getSpendingGroupByKey(key);
    if (existing != null) {
      key = '${key}_${_uuid.v4().substring(0, 6).toUpperCase()}';
    }
    final id = _uuid.v4();
    await _db.upsertSpendingGroup(
      SpendingGroupsCompanion.insert(
        id: id,
        key: key,
        label: trimmed,
        sort: Value(sort),
      ),
    );
    return SpendingGroup(
      id: id,
      key: key,
      label: trimmed,
      sort: sort,
      active: true,
    );
  }

  Future<void> updateSpendingGroup({
    required String id,
    required String label,
    int? sort,
  }) async {
    if (!_isOfflineSession()) {
      throw StateError('Edit group hanya di mode offline');
    }
    final trimmed = label.trim();
    if (trimmed.isEmpty) {
      throw StateError('Nama group wajib diisi');
    }
    final rows = await _db.getActiveSpendingGroups();
    final current = rows.where((g) => g.id == id).firstOrNull;
    if (current == null) {
      throw StateError('Group tidak ditemukan');
    }
    await _db.upsertSpendingGroup(
      SpendingGroupsCompanion(
        id: Value(id),
        key: Value(current.key),
        label: Value(trimmed),
        sort: sort == null ? const Value.absent() : Value(sort),
        active: const Value(true),
      ),
    );
    // Sinkron label pada kategori yang memakai key ini.
    final cats = await _db.getActiveCategories();
    for (final cat in cats.where((c) => c.groupKey == current.key)) {
      await _db.upsertCategoryRow(
        CategoriesCompanion(
          id: Value(cat.id),
          name: Value(cat.name),
          groupKey: Value(cat.groupKey),
          groupLabel: Value(trimmed),
          sort: Value(cat.sort),
          active: Value(cat.active),
        ),
      );
    }
  }

  Future<void> deleteSpendingGroup(String id) async {
    if (!_isOfflineSession()) {
      throw StateError('Hapus group hanya di mode offline');
    }
    await _db.softDeleteSpendingGroup(id);
  }

  Future<void> createCategory({
    required String name,
    required String group,
    String? groupLabel,
    int sort = 0,
  }) async {
    if (_isOfflineSession()) {
      final label = groupLabel?.trim().isNotEmpty == true
          ? groupLabel!.trim()
          : await _resolveGroupLabel(group);
      await _db.upsertCategoryRow(
        CategoriesCompanion.insert(
          id: _uuid.v4(),
          name: name.trim(),
          groupKey: group,
          groupLabel: Value(label),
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
    String? groupLabel,
    int? sort,
    bool? active,
  }) async {
    if (_isOfflineSession()) {
      final label = groupLabel?.trim().isNotEmpty == true
          ? groupLabel!.trim()
          : await _resolveGroupLabel(group);
      await _db.upsertCategoryRow(
        CategoriesCompanion(
          id: Value(id),
          name: Value(name.trim()),
          groupKey: Value(group),
          groupLabel: Value(label),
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
