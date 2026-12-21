import 'package:drift/drift.dart';

enum SyncStatus {
  pending,
  synced,
  failed,
}

/// Local expense. [id] is the client UUID used for idempotent sync.
class Transactions extends Table {
  TextColumn get id => text()();

  IntColumn get amount => integer()();

  TextColumn get spendingItemId => text()();

  TextColumn get spendingItemName => text().withDefault(const Constant(''))();

  TextColumn get categoryId => text().nullable()();

  TextColumn get categoryName => text().withDefault(const Constant(''))();

  DateTimeColumn get spentAt => dateTime()();

  TextColumn get note => text().nullable()();

  IntColumn get syncStatus => intEnum<SyncStatus>()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  TextColumn get serverId => text().nullable()();

  /// Tombstone: diisi saat transaksi yang sudah pernah tersinkron dihapus.
  /// Baris tetap ada di outbox sampai server mengonfirmasi `op: delete`.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Group spending custom (terutama mode offline — tiap user beda).
class SpendingGroups extends Table {
  TextColumn get id => text()();
  TextColumn get key => text()();
  TextColumn get label => text()();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get groupKey => text().named('group_key')();
  TextColumn get groupLabel => text().withDefault(const Constant(''))();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SpendingItems extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get categoryId => text()();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  IntColumn get budgetAmount => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Baris income/saving untuk budget plan lokal (offline).
class PlanLines extends Table {
  TextColumn get id => text()();
  TextColumn get month => text()(); // yyyy-MM
  /// `income` | `saving`
  TextColumn get kind => text()();
  TextColumn get name => text()();
  IntColumn get planned => integer()();
  IntColumn get realized => integer().withDefault(const Constant(0))();
  IntColumn get sort => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class MonthlyPlans extends Table {
  TextColumn get month => text()(); // yyyy-MM
  IntColumn get buffer => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {month};
}

/// Spend planned per item, terikat bulan (bukan master).
class PlanSpendLines extends Table {
  TextColumn get id => text()();
  TextColumn get month => text()(); // yyyy-MM
  TextColumn get spendingItemId => text()();
  IntColumn get planned => integer()();
  IntColumn get sort => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Assets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get typeKey => text()();
  TextColumn get typeLabel => text().withDefault(const Constant(''))();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class AssetMonthEntries extends Table {
  TextColumn get id => text()();
  TextColumn get assetId => text()();
  TextColumn get month => text()(); // yyyy-MM
  IntColumn get opening => integer().withDefault(const Constant(0))();
  IntColumn get penambah => integer().withDefault(const Constant(0))();
  IntColumn get actual => integer().withDefault(const Constant(0))();
  IntColumn get untungRugi => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
