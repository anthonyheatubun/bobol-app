// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spendingItemIdMeta = const VerificationMeta(
    'spendingItemId',
  );
  @override
  late final GeneratedColumn<String> spendingItemId = GeneratedColumn<String>(
    'spending_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spendingItemNameMeta = const VerificationMeta(
    'spendingItemName',
  );
  @override
  late final GeneratedColumn<String> spendingItemName = GeneratedColumn<String>(
    'spending_item_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta(
    'categoryName',
  );
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _spentAtMeta = const VerificationMeta(
    'spentAt',
  );
  @override
  late final GeneratedColumn<DateTime> spentAt = GeneratedColumn<DateTime>(
    'spent_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, int> syncStatus =
      GeneratedColumn<int>(
        'sync_status',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<SyncStatus>($TransactionsTable.$convertersyncStatus);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    spendingItemId,
    spendingItemName,
    categoryId,
    categoryName,
    spentAt,
    note,
    syncStatus,
    createdAt,
    updatedAt,
    serverId,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('spending_item_id')) {
      context.handle(
        _spendingItemIdMeta,
        spendingItemId.isAcceptableOrUnknown(
          data['spending_item_id']!,
          _spendingItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_spendingItemIdMeta);
    }
    if (data.containsKey('spending_item_name')) {
      context.handle(
        _spendingItemNameMeta,
        spendingItemName.isAcceptableOrUnknown(
          data['spending_item_name']!,
          _spendingItemNameMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(
          data['category_name']!,
          _categoryNameMeta,
        ),
      );
    }
    if (data.containsKey('spent_at')) {
      context.handle(
        _spentAtMeta,
        spentAt.isAcceptableOrUnknown(data['spent_at']!, _spentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_spentAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      spendingItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spending_item_id'],
      )!,
      spendingItemName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spending_item_name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      )!,
      spentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}spent_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      syncStatus: $TransactionsTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncStatus, int, int> $convertersyncStatus =
      const EnumIndexConverter<SyncStatus>(SyncStatus.values);
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final String id;
  final int amount;
  final String spendingItemId;
  final String spendingItemName;
  final String? categoryId;
  final String categoryName;
  final DateTime spentAt;
  final String? note;
  final SyncStatus syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? serverId;

  /// Tombstone: diisi saat transaksi yang sudah pernah tersinkron dihapus.
  /// Baris tetap ada di outbox sampai server mengonfirmasi `op: delete`.
  final DateTime? deletedAt;
  const Transaction({
    required this.id,
    required this.amount,
    required this.spendingItemId,
    required this.spendingItemName,
    this.categoryId,
    required this.categoryName,
    required this.spentAt,
    this.note,
    required this.syncStatus,
    required this.createdAt,
    required this.updatedAt,
    this.serverId,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['amount'] = Variable<int>(amount);
    map['spending_item_id'] = Variable<String>(spendingItemId);
    map['spending_item_name'] = Variable<String>(spendingItemName);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['category_name'] = Variable<String>(categoryName);
    map['spent_at'] = Variable<DateTime>(spentAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['sync_status'] = Variable<int>(
        $TransactionsTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      amount: Value(amount),
      spendingItemId: Value(spendingItemId),
      spendingItemName: Value(spendingItemName),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      categoryName: Value(categoryName),
      spentAt: Value(spentAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Transaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<String>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      spendingItemId: serializer.fromJson<String>(json['spendingItemId']),
      spendingItemName: serializer.fromJson<String>(json['spendingItemName']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      categoryName: serializer.fromJson<String>(json['categoryName']),
      spentAt: serializer.fromJson<DateTime>(json['spentAt']),
      note: serializer.fromJson<String?>(json['note']),
      syncStatus: $TransactionsTable.$convertersyncStatus.fromJson(
        serializer.fromJson<int>(json['syncStatus']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'amount': serializer.toJson<int>(amount),
      'spendingItemId': serializer.toJson<String>(spendingItemId),
      'spendingItemName': serializer.toJson<String>(spendingItemName),
      'categoryId': serializer.toJson<String?>(categoryId),
      'categoryName': serializer.toJson<String>(categoryName),
      'spentAt': serializer.toJson<DateTime>(spentAt),
      'note': serializer.toJson<String?>(note),
      'syncStatus': serializer.toJson<int>(
        $TransactionsTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverId': serializer.toJson<String?>(serverId),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Transaction copyWith({
    String? id,
    int? amount,
    String? spendingItemId,
    String? spendingItemName,
    Value<String?> categoryId = const Value.absent(),
    String? categoryName,
    DateTime? spentAt,
    Value<String?> note = const Value.absent(),
    SyncStatus? syncStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> serverId = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Transaction(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    spendingItemId: spendingItemId ?? this.spendingItemId,
    spendingItemName: spendingItemName ?? this.spendingItemName,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    categoryName: categoryName ?? this.categoryName,
    spentAt: spentAt ?? this.spentAt,
    note: note.present ? note.value : this.note,
    syncStatus: syncStatus ?? this.syncStatus,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverId: serverId.present ? serverId.value : this.serverId,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      spendingItemId: data.spendingItemId.present
          ? data.spendingItemId.value
          : this.spendingItemId,
      spendingItemName: data.spendingItemName.present
          ? data.spendingItemName.value
          : this.spendingItemName,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      spentAt: data.spentAt.present ? data.spentAt.value : this.spentAt,
      note: data.note.present ? data.note.value : this.note,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('spendingItemId: $spendingItemId, ')
          ..write('spendingItemName: $spendingItemName, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('spentAt: $spentAt, ')
          ..write('note: $note, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverId: $serverId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amount,
    spendingItemId,
    spendingItemName,
    categoryId,
    categoryName,
    spentAt,
    note,
    syncStatus,
    createdAt,
    updatedAt,
    serverId,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.spendingItemId == this.spendingItemId &&
          other.spendingItemName == this.spendingItemName &&
          other.categoryId == this.categoryId &&
          other.categoryName == this.categoryName &&
          other.spentAt == this.spentAt &&
          other.note == this.note &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverId == this.serverId &&
          other.deletedAt == this.deletedAt);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<String> id;
  final Value<int> amount;
  final Value<String> spendingItemId;
  final Value<String> spendingItemName;
  final Value<String?> categoryId;
  final Value<String> categoryName;
  final Value<DateTime> spentAt;
  final Value<String?> note;
  final Value<SyncStatus> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> serverId;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.spendingItemId = const Value.absent(),
    this.spendingItemName = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.spentAt = const Value.absent(),
    this.note = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required int amount,
    required String spendingItemId,
    this.spendingItemName = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    required DateTime spentAt,
    this.note = const Value.absent(),
    required SyncStatus syncStatus,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       amount = Value(amount),
       spendingItemId = Value(spendingItemId),
       spentAt = Value(spentAt),
       syncStatus = Value(syncStatus),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Transaction> custom({
    Expression<String>? id,
    Expression<int>? amount,
    Expression<String>? spendingItemId,
    Expression<String>? spendingItemName,
    Expression<String>? categoryId,
    Expression<String>? categoryName,
    Expression<DateTime>? spentAt,
    Expression<String>? note,
    Expression<int>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? serverId,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (spendingItemId != null) 'spending_item_id': spendingItemId,
      if (spendingItemName != null) 'spending_item_name': spendingItemName,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryName != null) 'category_name': categoryName,
      if (spentAt != null) 'spent_at': spentAt,
      if (note != null) 'note': note,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverId != null) 'server_id': serverId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<int>? amount,
    Value<String>? spendingItemId,
    Value<String>? spendingItemName,
    Value<String?>? categoryId,
    Value<String>? categoryName,
    Value<DateTime>? spentAt,
    Value<String?>? note,
    Value<SyncStatus>? syncStatus,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? serverId,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      spendingItemId: spendingItemId ?? this.spendingItemId,
      spendingItemName: spendingItemName ?? this.spendingItemName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      spentAt: spentAt ?? this.spentAt,
      note: note ?? this.note,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverId: serverId ?? this.serverId,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (spendingItemId.present) {
      map['spending_item_id'] = Variable<String>(spendingItemId.value);
    }
    if (spendingItemName.present) {
      map['spending_item_name'] = Variable<String>(spendingItemName.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (spentAt.present) {
      map['spent_at'] = Variable<DateTime>(spentAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<int>(
        $TransactionsTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('spendingItemId: $spendingItemId, ')
          ..write('spendingItemName: $spendingItemName, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('spentAt: $spentAt, ')
          ..write('note: $note, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverId: $serverId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SpendingGroupsTable extends SpendingGroups
    with TableInfo<$SpendingGroupsTable, SpendingGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpendingGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, key, label, sort, active];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'spending_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpendingGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpendingGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpendingGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $SpendingGroupsTable createAlias(String alias) {
    return $SpendingGroupsTable(attachedDatabase, alias);
  }
}

class SpendingGroup extends DataClass implements Insertable<SpendingGroup> {
  final String id;
  final String key;
  final String label;
  final int sort;
  final bool active;
  const SpendingGroup({
    required this.id,
    required this.key,
    required this.label,
    required this.sort,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['key'] = Variable<String>(key);
    map['label'] = Variable<String>(label);
    map['sort'] = Variable<int>(sort);
    map['active'] = Variable<bool>(active);
    return map;
  }

  SpendingGroupsCompanion toCompanion(bool nullToAbsent) {
    return SpendingGroupsCompanion(
      id: Value(id),
      key: Value(key),
      label: Value(label),
      sort: Value(sort),
      active: Value(active),
    );
  }

  factory SpendingGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpendingGroup(
      id: serializer.fromJson<String>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      label: serializer.fromJson<String>(json['label']),
      sort: serializer.fromJson<int>(json['sort']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'key': serializer.toJson<String>(key),
      'label': serializer.toJson<String>(label),
      'sort': serializer.toJson<int>(sort),
      'active': serializer.toJson<bool>(active),
    };
  }

  SpendingGroup copyWith({
    String? id,
    String? key,
    String? label,
    int? sort,
    bool? active,
  }) => SpendingGroup(
    id: id ?? this.id,
    key: key ?? this.key,
    label: label ?? this.label,
    sort: sort ?? this.sort,
    active: active ?? this.active,
  );
  SpendingGroup copyWithCompanion(SpendingGroupsCompanion data) {
    return SpendingGroup(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      label: data.label.present ? data.label.value : this.label,
      sort: data.sort.present ? data.sort.value : this.sort,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpendingGroup(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('label: $label, ')
          ..write('sort: $sort, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, key, label, sort, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpendingGroup &&
          other.id == this.id &&
          other.key == this.key &&
          other.label == this.label &&
          other.sort == this.sort &&
          other.active == this.active);
}

class SpendingGroupsCompanion extends UpdateCompanion<SpendingGroup> {
  final Value<String> id;
  final Value<String> key;
  final Value<String> label;
  final Value<int> sort;
  final Value<bool> active;
  final Value<int> rowid;
  const SpendingGroupsCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.label = const Value.absent(),
    this.sort = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpendingGroupsCompanion.insert({
    required String id,
    required String key,
    required String label,
    this.sort = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       key = Value(key),
       label = Value(label);
  static Insertable<SpendingGroup> custom({
    Expression<String>? id,
    Expression<String>? key,
    Expression<String>? label,
    Expression<int>? sort,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (label != null) 'label': label,
      if (sort != null) 'sort': sort,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpendingGroupsCompanion copyWith({
    Value<String>? id,
    Value<String>? key,
    Value<String>? label,
    Value<int>? sort,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return SpendingGroupsCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      label: label ?? this.label,
      sort: sort ?? this.sort,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpendingGroupsCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('label: $label, ')
          ..write('sort: $sort, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupKeyMeta = const VerificationMeta(
    'groupKey',
  );
  @override
  late final GeneratedColumn<String> groupKey = GeneratedColumn<String>(
    'group_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupLabelMeta = const VerificationMeta(
    'groupLabel',
  );
  @override
  late final GeneratedColumn<String> groupLabel = GeneratedColumn<String>(
    'group_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    groupKey,
    groupLabel,
    sort,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('group_key')) {
      context.handle(
        _groupKeyMeta,
        groupKey.isAcceptableOrUnknown(data['group_key']!, _groupKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_groupKeyMeta);
    }
    if (data.containsKey('group_label')) {
      context.handle(
        _groupLabelMeta,
        groupLabel.isAcceptableOrUnknown(data['group_label']!, _groupLabelMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      groupKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_key'],
      )!,
      groupLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_label'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String name;
  final String groupKey;
  final String groupLabel;
  final int sort;
  final bool active;
  const Category({
    required this.id,
    required this.name,
    required this.groupKey,
    required this.groupLabel,
    required this.sort,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['group_key'] = Variable<String>(groupKey);
    map['group_label'] = Variable<String>(groupLabel);
    map['sort'] = Variable<int>(sort);
    map['active'] = Variable<bool>(active);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      groupKey: Value(groupKey),
      groupLabel: Value(groupLabel),
      sort: Value(sort),
      active: Value(active),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      groupKey: serializer.fromJson<String>(json['groupKey']),
      groupLabel: serializer.fromJson<String>(json['groupLabel']),
      sort: serializer.fromJson<int>(json['sort']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'groupKey': serializer.toJson<String>(groupKey),
      'groupLabel': serializer.toJson<String>(groupLabel),
      'sort': serializer.toJson<int>(sort),
      'active': serializer.toJson<bool>(active),
    };
  }

  Category copyWith({
    String? id,
    String? name,
    String? groupKey,
    String? groupLabel,
    int? sort,
    bool? active,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    groupKey: groupKey ?? this.groupKey,
    groupLabel: groupLabel ?? this.groupLabel,
    sort: sort ?? this.sort,
    active: active ?? this.active,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      groupKey: data.groupKey.present ? data.groupKey.value : this.groupKey,
      groupLabel: data.groupLabel.present
          ? data.groupLabel.value
          : this.groupLabel,
      sort: data.sort.present ? data.sort.value : this.sort,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('groupKey: $groupKey, ')
          ..write('groupLabel: $groupLabel, ')
          ..write('sort: $sort, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, groupKey, groupLabel, sort, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.groupKey == this.groupKey &&
          other.groupLabel == this.groupLabel &&
          other.sort == this.sort &&
          other.active == this.active);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> groupKey;
  final Value<String> groupLabel;
  final Value<int> sort;
  final Value<bool> active;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.groupKey = const Value.absent(),
    this.groupLabel = const Value.absent(),
    this.sort = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    required String groupKey,
    this.groupLabel = const Value.absent(),
    this.sort = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       groupKey = Value(groupKey);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? groupKey,
    Expression<String>? groupLabel,
    Expression<int>? sort,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (groupKey != null) 'group_key': groupKey,
      if (groupLabel != null) 'group_label': groupLabel,
      if (sort != null) 'sort': sort,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? groupKey,
    Value<String>? groupLabel,
    Value<int>? sort,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      groupKey: groupKey ?? this.groupKey,
      groupLabel: groupLabel ?? this.groupLabel,
      sort: sort ?? this.sort,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (groupKey.present) {
      map['group_key'] = Variable<String>(groupKey.value);
    }
    if (groupLabel.present) {
      map['group_label'] = Variable<String>(groupLabel.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('groupKey: $groupKey, ')
          ..write('groupLabel: $groupLabel, ')
          ..write('sort: $sort, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SpendingItemsTable extends SpendingItems
    with TableInfo<$SpendingItemsTable, SpendingItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpendingItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _budgetAmountMeta = const VerificationMeta(
    'budgetAmount',
  );
  @override
  late final GeneratedColumn<int> budgetAmount = GeneratedColumn<int>(
    'budget_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    categoryId,
    sort,
    active,
    budgetAmount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'spending_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpendingItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('budget_amount')) {
      context.handle(
        _budgetAmountMeta,
        budgetAmount.isAcceptableOrUnknown(
          data['budget_amount']!,
          _budgetAmountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpendingItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpendingItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      budgetAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}budget_amount'],
      )!,
    );
  }

  @override
  $SpendingItemsTable createAlias(String alias) {
    return $SpendingItemsTable(attachedDatabase, alias);
  }
}

class SpendingItem extends DataClass implements Insertable<SpendingItem> {
  final String id;
  final String name;
  final String categoryId;
  final int sort;
  final bool active;
  final int budgetAmount;
  const SpendingItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.sort,
    required this.active,
    required this.budgetAmount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['category_id'] = Variable<String>(categoryId);
    map['sort'] = Variable<int>(sort);
    map['active'] = Variable<bool>(active);
    map['budget_amount'] = Variable<int>(budgetAmount);
    return map;
  }

  SpendingItemsCompanion toCompanion(bool nullToAbsent) {
    return SpendingItemsCompanion(
      id: Value(id),
      name: Value(name),
      categoryId: Value(categoryId),
      sort: Value(sort),
      active: Value(active),
      budgetAmount: Value(budgetAmount),
    );
  }

  factory SpendingItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpendingItem(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      sort: serializer.fromJson<int>(json['sort']),
      active: serializer.fromJson<bool>(json['active']),
      budgetAmount: serializer.fromJson<int>(json['budgetAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'categoryId': serializer.toJson<String>(categoryId),
      'sort': serializer.toJson<int>(sort),
      'active': serializer.toJson<bool>(active),
      'budgetAmount': serializer.toJson<int>(budgetAmount),
    };
  }

  SpendingItem copyWith({
    String? id,
    String? name,
    String? categoryId,
    int? sort,
    bool? active,
    int? budgetAmount,
  }) => SpendingItem(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    sort: sort ?? this.sort,
    active: active ?? this.active,
    budgetAmount: budgetAmount ?? this.budgetAmount,
  );
  SpendingItem copyWithCompanion(SpendingItemsCompanion data) {
    return SpendingItem(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      sort: data.sort.present ? data.sort.value : this.sort,
      active: data.active.present ? data.active.value : this.active,
      budgetAmount: data.budgetAmount.present
          ? data.budgetAmount.value
          : this.budgetAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpendingItem(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('sort: $sort, ')
          ..write('active: $active, ')
          ..write('budgetAmount: $budgetAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, categoryId, sort, active, budgetAmount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpendingItem &&
          other.id == this.id &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.sort == this.sort &&
          other.active == this.active &&
          other.budgetAmount == this.budgetAmount);
}

class SpendingItemsCompanion extends UpdateCompanion<SpendingItem> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> categoryId;
  final Value<int> sort;
  final Value<bool> active;
  final Value<int> budgetAmount;
  final Value<int> rowid;
  const SpendingItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.sort = const Value.absent(),
    this.active = const Value.absent(),
    this.budgetAmount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpendingItemsCompanion.insert({
    required String id,
    required String name,
    required String categoryId,
    this.sort = const Value.absent(),
    this.active = const Value.absent(),
    this.budgetAmount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       categoryId = Value(categoryId);
  static Insertable<SpendingItem> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? categoryId,
    Expression<int>? sort,
    Expression<bool>? active,
    Expression<int>? budgetAmount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (sort != null) 'sort': sort,
      if (active != null) 'active': active,
      if (budgetAmount != null) 'budget_amount': budgetAmount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpendingItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? categoryId,
    Value<int>? sort,
    Value<bool>? active,
    Value<int>? budgetAmount,
    Value<int>? rowid,
  }) {
    return SpendingItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      sort: sort ?? this.sort,
      active: active ?? this.active,
      budgetAmount: budgetAmount ?? this.budgetAmount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (budgetAmount.present) {
      map['budget_amount'] = Variable<int>(budgetAmount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpendingItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('sort: $sort, ')
          ..write('active: $active, ')
          ..write('budgetAmount: $budgetAmount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanLinesTable extends PlanLines
    with TableInfo<$PlanLinesTable, PlanLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<String> month = GeneratedColumn<String>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedMeta = const VerificationMeta(
    'planned',
  );
  @override
  late final GeneratedColumn<int> planned = GeneratedColumn<int>(
    'planned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _realizedMeta = const VerificationMeta(
    'realized',
  );
  @override
  late final GeneratedColumn<int> realized = GeneratedColumn<int>(
    'realized',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    month,
    kind,
    name,
    planned,
    realized,
    sort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('planned')) {
      context.handle(
        _plannedMeta,
        planned.isAcceptableOrUnknown(data['planned']!, _plannedMeta),
      );
    } else if (isInserting) {
      context.missing(_plannedMeta);
    }
    if (data.containsKey('realized')) {
      context.handle(
        _realizedMeta,
        realized.isAcceptableOrUnknown(data['realized']!, _realizedMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanLine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      planned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned'],
      )!,
      realized: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}realized'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  $PlanLinesTable createAlias(String alias) {
    return $PlanLinesTable(attachedDatabase, alias);
  }
}

class PlanLine extends DataClass implements Insertable<PlanLine> {
  final String id;
  final String month;

  /// `income` | `saving`
  final String kind;
  final String name;
  final int planned;
  final int realized;
  final int sort;
  const PlanLine({
    required this.id,
    required this.month,
    required this.kind,
    required this.name,
    required this.planned,
    required this.realized,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['month'] = Variable<String>(month);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['planned'] = Variable<int>(planned);
    map['realized'] = Variable<int>(realized);
    map['sort'] = Variable<int>(sort);
    return map;
  }

  PlanLinesCompanion toCompanion(bool nullToAbsent) {
    return PlanLinesCompanion(
      id: Value(id),
      month: Value(month),
      kind: Value(kind),
      name: Value(name),
      planned: Value(planned),
      realized: Value(realized),
      sort: Value(sort),
    );
  }

  factory PlanLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanLine(
      id: serializer.fromJson<String>(json['id']),
      month: serializer.fromJson<String>(json['month']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      planned: serializer.fromJson<int>(json['planned']),
      realized: serializer.fromJson<int>(json['realized']),
      sort: serializer.fromJson<int>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'month': serializer.toJson<String>(month),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'planned': serializer.toJson<int>(planned),
      'realized': serializer.toJson<int>(realized),
      'sort': serializer.toJson<int>(sort),
    };
  }

  PlanLine copyWith({
    String? id,
    String? month,
    String? kind,
    String? name,
    int? planned,
    int? realized,
    int? sort,
  }) => PlanLine(
    id: id ?? this.id,
    month: month ?? this.month,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    planned: planned ?? this.planned,
    realized: realized ?? this.realized,
    sort: sort ?? this.sort,
  );
  PlanLine copyWithCompanion(PlanLinesCompanion data) {
    return PlanLine(
      id: data.id.present ? data.id.value : this.id,
      month: data.month.present ? data.month.value : this.month,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      planned: data.planned.present ? data.planned.value : this.planned,
      realized: data.realized.present ? data.realized.value : this.realized,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanLine(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('planned: $planned, ')
          ..write('realized: $realized, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, month, kind, name, planned, realized, sort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanLine &&
          other.id == this.id &&
          other.month == this.month &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.planned == this.planned &&
          other.realized == this.realized &&
          other.sort == this.sort);
}

class PlanLinesCompanion extends UpdateCompanion<PlanLine> {
  final Value<String> id;
  final Value<String> month;
  final Value<String> kind;
  final Value<String> name;
  final Value<int> planned;
  final Value<int> realized;
  final Value<int> sort;
  final Value<int> rowid;
  const PlanLinesCompanion({
    this.id = const Value.absent(),
    this.month = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.planned = const Value.absent(),
    this.realized = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanLinesCompanion.insert({
    required String id,
    required String month,
    required String kind,
    required String name,
    required int planned,
    this.realized = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       month = Value(month),
       kind = Value(kind),
       name = Value(name),
       planned = Value(planned);
  static Insertable<PlanLine> custom({
    Expression<String>? id,
    Expression<String>? month,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<int>? planned,
    Expression<int>? realized,
    Expression<int>? sort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (month != null) 'month': month,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (planned != null) 'planned': planned,
      if (realized != null) 'realized': realized,
      if (sort != null) 'sort': sort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? month,
    Value<String>? kind,
    Value<String>? name,
    Value<int>? planned,
    Value<int>? realized,
    Value<int>? sort,
    Value<int>? rowid,
  }) {
    return PlanLinesCompanion(
      id: id ?? this.id,
      month: month ?? this.month,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      planned: planned ?? this.planned,
      realized: realized ?? this.realized,
      sort: sort ?? this.sort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (planned.present) {
      map['planned'] = Variable<int>(planned.value);
    }
    if (realized.present) {
      map['realized'] = Variable<int>(realized.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanLinesCompanion(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('planned: $planned, ')
          ..write('realized: $realized, ')
          ..write('sort: $sort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthlyPlansTable extends MonthlyPlans
    with TableInfo<$MonthlyPlansTable, MonthlyPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthlyPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<String> month = GeneratedColumn<String>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bufferMeta = const VerificationMeta('buffer');
  @override
  late final GeneratedColumn<int> buffer = GeneratedColumn<int>(
    'buffer',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [month, buffer];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'monthly_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthlyPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('buffer')) {
      context.handle(
        _bufferMeta,
        buffer.isAcceptableOrUnknown(data['buffer']!, _bufferMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {month};
  @override
  MonthlyPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthlyPlan(
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month'],
      )!,
      buffer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}buffer'],
      )!,
    );
  }

  @override
  $MonthlyPlansTable createAlias(String alias) {
    return $MonthlyPlansTable(attachedDatabase, alias);
  }
}

class MonthlyPlan extends DataClass implements Insertable<MonthlyPlan> {
  final String month;
  final int buffer;
  const MonthlyPlan({required this.month, required this.buffer});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['month'] = Variable<String>(month);
    map['buffer'] = Variable<int>(buffer);
    return map;
  }

  MonthlyPlansCompanion toCompanion(bool nullToAbsent) {
    return MonthlyPlansCompanion(month: Value(month), buffer: Value(buffer));
  }

  factory MonthlyPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthlyPlan(
      month: serializer.fromJson<String>(json['month']),
      buffer: serializer.fromJson<int>(json['buffer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'month': serializer.toJson<String>(month),
      'buffer': serializer.toJson<int>(buffer),
    };
  }

  MonthlyPlan copyWith({String? month, int? buffer}) =>
      MonthlyPlan(month: month ?? this.month, buffer: buffer ?? this.buffer);
  MonthlyPlan copyWithCompanion(MonthlyPlansCompanion data) {
    return MonthlyPlan(
      month: data.month.present ? data.month.value : this.month,
      buffer: data.buffer.present ? data.buffer.value : this.buffer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyPlan(')
          ..write('month: $month, ')
          ..write('buffer: $buffer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(month, buffer);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthlyPlan &&
          other.month == this.month &&
          other.buffer == this.buffer);
}

class MonthlyPlansCompanion extends UpdateCompanion<MonthlyPlan> {
  final Value<String> month;
  final Value<int> buffer;
  final Value<int> rowid;
  const MonthlyPlansCompanion({
    this.month = const Value.absent(),
    this.buffer = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthlyPlansCompanion.insert({
    required String month,
    this.buffer = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : month = Value(month);
  static Insertable<MonthlyPlan> custom({
    Expression<String>? month,
    Expression<int>? buffer,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (month != null) 'month': month,
      if (buffer != null) 'buffer': buffer,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthlyPlansCompanion copyWith({
    Value<String>? month,
    Value<int>? buffer,
    Value<int>? rowid,
  }) {
    return MonthlyPlansCompanion(
      month: month ?? this.month,
      buffer: buffer ?? this.buffer,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (buffer.present) {
      map['buffer'] = Variable<int>(buffer.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyPlansCompanion(')
          ..write('month: $month, ')
          ..write('buffer: $buffer, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanSpendLinesTable extends PlanSpendLines
    with TableInfo<$PlanSpendLinesTable, PlanSpendLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanSpendLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<String> month = GeneratedColumn<String>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spendingItemIdMeta = const VerificationMeta(
    'spendingItemId',
  );
  @override
  late final GeneratedColumn<String> spendingItemId = GeneratedColumn<String>(
    'spending_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedMeta = const VerificationMeta(
    'planned',
  );
  @override
  late final GeneratedColumn<int> planned = GeneratedColumn<int>(
    'planned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    month,
    spendingItemId,
    planned,
    sort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_spend_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanSpendLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('spending_item_id')) {
      context.handle(
        _spendingItemIdMeta,
        spendingItemId.isAcceptableOrUnknown(
          data['spending_item_id']!,
          _spendingItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_spendingItemIdMeta);
    }
    if (data.containsKey('planned')) {
      context.handle(
        _plannedMeta,
        planned.isAcceptableOrUnknown(data['planned']!, _plannedMeta),
      );
    } else if (isInserting) {
      context.missing(_plannedMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanSpendLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanSpendLine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month'],
      )!,
      spendingItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spending_item_id'],
      )!,
      planned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  $PlanSpendLinesTable createAlias(String alias) {
    return $PlanSpendLinesTable(attachedDatabase, alias);
  }
}

class PlanSpendLine extends DataClass implements Insertable<PlanSpendLine> {
  final String id;
  final String month;
  final String spendingItemId;
  final int planned;
  final int sort;
  const PlanSpendLine({
    required this.id,
    required this.month,
    required this.spendingItemId,
    required this.planned,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['month'] = Variable<String>(month);
    map['spending_item_id'] = Variable<String>(spendingItemId);
    map['planned'] = Variable<int>(planned);
    map['sort'] = Variable<int>(sort);
    return map;
  }

  PlanSpendLinesCompanion toCompanion(bool nullToAbsent) {
    return PlanSpendLinesCompanion(
      id: Value(id),
      month: Value(month),
      spendingItemId: Value(spendingItemId),
      planned: Value(planned),
      sort: Value(sort),
    );
  }

  factory PlanSpendLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanSpendLine(
      id: serializer.fromJson<String>(json['id']),
      month: serializer.fromJson<String>(json['month']),
      spendingItemId: serializer.fromJson<String>(json['spendingItemId']),
      planned: serializer.fromJson<int>(json['planned']),
      sort: serializer.fromJson<int>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'month': serializer.toJson<String>(month),
      'spendingItemId': serializer.toJson<String>(spendingItemId),
      'planned': serializer.toJson<int>(planned),
      'sort': serializer.toJson<int>(sort),
    };
  }

  PlanSpendLine copyWith({
    String? id,
    String? month,
    String? spendingItemId,
    int? planned,
    int? sort,
  }) => PlanSpendLine(
    id: id ?? this.id,
    month: month ?? this.month,
    spendingItemId: spendingItemId ?? this.spendingItemId,
    planned: planned ?? this.planned,
    sort: sort ?? this.sort,
  );
  PlanSpendLine copyWithCompanion(PlanSpendLinesCompanion data) {
    return PlanSpendLine(
      id: data.id.present ? data.id.value : this.id,
      month: data.month.present ? data.month.value : this.month,
      spendingItemId: data.spendingItemId.present
          ? data.spendingItemId.value
          : this.spendingItemId,
      planned: data.planned.present ? data.planned.value : this.planned,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanSpendLine(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('spendingItemId: $spendingItemId, ')
          ..write('planned: $planned, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, month, spendingItemId, planned, sort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanSpendLine &&
          other.id == this.id &&
          other.month == this.month &&
          other.spendingItemId == this.spendingItemId &&
          other.planned == this.planned &&
          other.sort == this.sort);
}

class PlanSpendLinesCompanion extends UpdateCompanion<PlanSpendLine> {
  final Value<String> id;
  final Value<String> month;
  final Value<String> spendingItemId;
  final Value<int> planned;
  final Value<int> sort;
  final Value<int> rowid;
  const PlanSpendLinesCompanion({
    this.id = const Value.absent(),
    this.month = const Value.absent(),
    this.spendingItemId = const Value.absent(),
    this.planned = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanSpendLinesCompanion.insert({
    required String id,
    required String month,
    required String spendingItemId,
    required int planned,
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       month = Value(month),
       spendingItemId = Value(spendingItemId),
       planned = Value(planned);
  static Insertable<PlanSpendLine> custom({
    Expression<String>? id,
    Expression<String>? month,
    Expression<String>? spendingItemId,
    Expression<int>? planned,
    Expression<int>? sort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (month != null) 'month': month,
      if (spendingItemId != null) 'spending_item_id': spendingItemId,
      if (planned != null) 'planned': planned,
      if (sort != null) 'sort': sort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanSpendLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? month,
    Value<String>? spendingItemId,
    Value<int>? planned,
    Value<int>? sort,
    Value<int>? rowid,
  }) {
    return PlanSpendLinesCompanion(
      id: id ?? this.id,
      month: month ?? this.month,
      spendingItemId: spendingItemId ?? this.spendingItemId,
      planned: planned ?? this.planned,
      sort: sort ?? this.sort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (spendingItemId.present) {
      map['spending_item_id'] = Variable<String>(spendingItemId.value);
    }
    if (planned.present) {
      map['planned'] = Variable<int>(planned.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanSpendLinesCompanion(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('spendingItemId: $spendingItemId, ')
          ..write('planned: $planned, ')
          ..write('sort: $sort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssetsTable extends Assets with TableInfo<$AssetsTable, Asset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeKeyMeta = const VerificationMeta(
    'typeKey',
  );
  @override
  late final GeneratedColumn<String> typeKey = GeneratedColumn<String>(
    'type_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeLabelMeta = const VerificationMeta(
    'typeLabel',
  );
  @override
  late final GeneratedColumn<String> typeLabel = GeneratedColumn<String>(
    'type_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    typeKey,
    typeLabel,
    sort,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Asset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type_key')) {
      context.handle(
        _typeKeyMeta,
        typeKey.isAcceptableOrUnknown(data['type_key']!, _typeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_typeKeyMeta);
    }
    if (data.containsKey('type_label')) {
      context.handle(
        _typeLabelMeta,
        typeLabel.isAcceptableOrUnknown(data['type_label']!, _typeLabelMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Asset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Asset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      typeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_key'],
      )!,
      typeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_label'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $AssetsTable createAlias(String alias) {
    return $AssetsTable(attachedDatabase, alias);
  }
}

class Asset extends DataClass implements Insertable<Asset> {
  final String id;
  final String name;
  final String typeKey;
  final String typeLabel;
  final int sort;
  final bool active;
  const Asset({
    required this.id,
    required this.name,
    required this.typeKey,
    required this.typeLabel,
    required this.sort,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type_key'] = Variable<String>(typeKey);
    map['type_label'] = Variable<String>(typeLabel);
    map['sort'] = Variable<int>(sort);
    map['active'] = Variable<bool>(active);
    return map;
  }

  AssetsCompanion toCompanion(bool nullToAbsent) {
    return AssetsCompanion(
      id: Value(id),
      name: Value(name),
      typeKey: Value(typeKey),
      typeLabel: Value(typeLabel),
      sort: Value(sort),
      active: Value(active),
    );
  }

  factory Asset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Asset(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      typeKey: serializer.fromJson<String>(json['typeKey']),
      typeLabel: serializer.fromJson<String>(json['typeLabel']),
      sort: serializer.fromJson<int>(json['sort']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'typeKey': serializer.toJson<String>(typeKey),
      'typeLabel': serializer.toJson<String>(typeLabel),
      'sort': serializer.toJson<int>(sort),
      'active': serializer.toJson<bool>(active),
    };
  }

  Asset copyWith({
    String? id,
    String? name,
    String? typeKey,
    String? typeLabel,
    int? sort,
    bool? active,
  }) => Asset(
    id: id ?? this.id,
    name: name ?? this.name,
    typeKey: typeKey ?? this.typeKey,
    typeLabel: typeLabel ?? this.typeLabel,
    sort: sort ?? this.sort,
    active: active ?? this.active,
  );
  Asset copyWithCompanion(AssetsCompanion data) {
    return Asset(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      typeKey: data.typeKey.present ? data.typeKey.value : this.typeKey,
      typeLabel: data.typeLabel.present ? data.typeLabel.value : this.typeLabel,
      sort: data.sort.present ? data.sort.value : this.sort,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Asset(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('typeKey: $typeKey, ')
          ..write('typeLabel: $typeLabel, ')
          ..write('sort: $sort, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, typeKey, typeLabel, sort, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Asset &&
          other.id == this.id &&
          other.name == this.name &&
          other.typeKey == this.typeKey &&
          other.typeLabel == this.typeLabel &&
          other.sort == this.sort &&
          other.active == this.active);
}

class AssetsCompanion extends UpdateCompanion<Asset> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> typeKey;
  final Value<String> typeLabel;
  final Value<int> sort;
  final Value<bool> active;
  final Value<int> rowid;
  const AssetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.typeKey = const Value.absent(),
    this.typeLabel = const Value.absent(),
    this.sort = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetsCompanion.insert({
    required String id,
    required String name,
    required String typeKey,
    this.typeLabel = const Value.absent(),
    this.sort = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       typeKey = Value(typeKey);
  static Insertable<Asset> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? typeKey,
    Expression<String>? typeLabel,
    Expression<int>? sort,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (typeKey != null) 'type_key': typeKey,
      if (typeLabel != null) 'type_label': typeLabel,
      if (sort != null) 'sort': sort,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? typeKey,
    Value<String>? typeLabel,
    Value<int>? sort,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return AssetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      typeKey: typeKey ?? this.typeKey,
      typeLabel: typeLabel ?? this.typeLabel,
      sort: sort ?? this.sort,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (typeKey.present) {
      map['type_key'] = Variable<String>(typeKey.value);
    }
    if (typeLabel.present) {
      map['type_label'] = Variable<String>(typeLabel.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('typeKey: $typeKey, ')
          ..write('typeLabel: $typeLabel, ')
          ..write('sort: $sort, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssetMonthEntriesTable extends AssetMonthEntries
    with TableInfo<$AssetMonthEntriesTable, AssetMonthEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetMonthEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<String> month = GeneratedColumn<String>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingMeta = const VerificationMeta(
    'opening',
  );
  @override
  late final GeneratedColumn<int> opening = GeneratedColumn<int>(
    'opening',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _penambahMeta = const VerificationMeta(
    'penambah',
  );
  @override
  late final GeneratedColumn<int> penambah = GeneratedColumn<int>(
    'penambah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _actualMeta = const VerificationMeta('actual');
  @override
  late final GeneratedColumn<int> actual = GeneratedColumn<int>(
    'actual',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _untungRugiMeta = const VerificationMeta(
    'untungRugi',
  );
  @override
  late final GeneratedColumn<int> untungRugi = GeneratedColumn<int>(
    'untung_rugi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    assetId,
    month,
    opening,
    penambah,
    actual,
    untungRugi,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asset_month_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssetMonthEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('opening')) {
      context.handle(
        _openingMeta,
        opening.isAcceptableOrUnknown(data['opening']!, _openingMeta),
      );
    }
    if (data.containsKey('penambah')) {
      context.handle(
        _penambahMeta,
        penambah.isAcceptableOrUnknown(data['penambah']!, _penambahMeta),
      );
    }
    if (data.containsKey('actual')) {
      context.handle(
        _actualMeta,
        actual.isAcceptableOrUnknown(data['actual']!, _actualMeta),
      );
    }
    if (data.containsKey('untung_rugi')) {
      context.handle(
        _untungRugiMeta,
        untungRugi.isAcceptableOrUnknown(data['untung_rugi']!, _untungRugiMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssetMonthEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetMonthEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month'],
      )!,
      opening: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening'],
      )!,
      penambah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}penambah'],
      )!,
      actual: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual'],
      )!,
      untungRugi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}untung_rugi'],
      )!,
    );
  }

  @override
  $AssetMonthEntriesTable createAlias(String alias) {
    return $AssetMonthEntriesTable(attachedDatabase, alias);
  }
}

class AssetMonthEntry extends DataClass implements Insertable<AssetMonthEntry> {
  final String id;
  final String assetId;
  final String month;
  final int opening;
  final int penambah;
  final int actual;
  final int untungRugi;
  const AssetMonthEntry({
    required this.id,
    required this.assetId,
    required this.month,
    required this.opening,
    required this.penambah,
    required this.actual,
    required this.untungRugi,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['asset_id'] = Variable<String>(assetId);
    map['month'] = Variable<String>(month);
    map['opening'] = Variable<int>(opening);
    map['penambah'] = Variable<int>(penambah);
    map['actual'] = Variable<int>(actual);
    map['untung_rugi'] = Variable<int>(untungRugi);
    return map;
  }

  AssetMonthEntriesCompanion toCompanion(bool nullToAbsent) {
    return AssetMonthEntriesCompanion(
      id: Value(id),
      assetId: Value(assetId),
      month: Value(month),
      opening: Value(opening),
      penambah: Value(penambah),
      actual: Value(actual),
      untungRugi: Value(untungRugi),
    );
  }

  factory AssetMonthEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetMonthEntry(
      id: serializer.fromJson<String>(json['id']),
      assetId: serializer.fromJson<String>(json['assetId']),
      month: serializer.fromJson<String>(json['month']),
      opening: serializer.fromJson<int>(json['opening']),
      penambah: serializer.fromJson<int>(json['penambah']),
      actual: serializer.fromJson<int>(json['actual']),
      untungRugi: serializer.fromJson<int>(json['untungRugi']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assetId': serializer.toJson<String>(assetId),
      'month': serializer.toJson<String>(month),
      'opening': serializer.toJson<int>(opening),
      'penambah': serializer.toJson<int>(penambah),
      'actual': serializer.toJson<int>(actual),
      'untungRugi': serializer.toJson<int>(untungRugi),
    };
  }

  AssetMonthEntry copyWith({
    String? id,
    String? assetId,
    String? month,
    int? opening,
    int? penambah,
    int? actual,
    int? untungRugi,
  }) => AssetMonthEntry(
    id: id ?? this.id,
    assetId: assetId ?? this.assetId,
    month: month ?? this.month,
    opening: opening ?? this.opening,
    penambah: penambah ?? this.penambah,
    actual: actual ?? this.actual,
    untungRugi: untungRugi ?? this.untungRugi,
  );
  AssetMonthEntry copyWithCompanion(AssetMonthEntriesCompanion data) {
    return AssetMonthEntry(
      id: data.id.present ? data.id.value : this.id,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      month: data.month.present ? data.month.value : this.month,
      opening: data.opening.present ? data.opening.value : this.opening,
      penambah: data.penambah.present ? data.penambah.value : this.penambah,
      actual: data.actual.present ? data.actual.value : this.actual,
      untungRugi: data.untungRugi.present
          ? data.untungRugi.value
          : this.untungRugi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetMonthEntry(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('month: $month, ')
          ..write('opening: $opening, ')
          ..write('penambah: $penambah, ')
          ..write('actual: $actual, ')
          ..write('untungRugi: $untungRugi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, assetId, month, opening, penambah, actual, untungRugi);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetMonthEntry &&
          other.id == this.id &&
          other.assetId == this.assetId &&
          other.month == this.month &&
          other.opening == this.opening &&
          other.penambah == this.penambah &&
          other.actual == this.actual &&
          other.untungRugi == this.untungRugi);
}

class AssetMonthEntriesCompanion extends UpdateCompanion<AssetMonthEntry> {
  final Value<String> id;
  final Value<String> assetId;
  final Value<String> month;
  final Value<int> opening;
  final Value<int> penambah;
  final Value<int> actual;
  final Value<int> untungRugi;
  final Value<int> rowid;
  const AssetMonthEntriesCompanion({
    this.id = const Value.absent(),
    this.assetId = const Value.absent(),
    this.month = const Value.absent(),
    this.opening = const Value.absent(),
    this.penambah = const Value.absent(),
    this.actual = const Value.absent(),
    this.untungRugi = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetMonthEntriesCompanion.insert({
    required String id,
    required String assetId,
    required String month,
    this.opening = const Value.absent(),
    this.penambah = const Value.absent(),
    this.actual = const Value.absent(),
    this.untungRugi = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       assetId = Value(assetId),
       month = Value(month);
  static Insertable<AssetMonthEntry> custom({
    Expression<String>? id,
    Expression<String>? assetId,
    Expression<String>? month,
    Expression<int>? opening,
    Expression<int>? penambah,
    Expression<int>? actual,
    Expression<int>? untungRugi,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetId != null) 'asset_id': assetId,
      if (month != null) 'month': month,
      if (opening != null) 'opening': opening,
      if (penambah != null) 'penambah': penambah,
      if (actual != null) 'actual': actual,
      if (untungRugi != null) 'untung_rugi': untungRugi,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetMonthEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? assetId,
    Value<String>? month,
    Value<int>? opening,
    Value<int>? penambah,
    Value<int>? actual,
    Value<int>? untungRugi,
    Value<int>? rowid,
  }) {
    return AssetMonthEntriesCompanion(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      month: month ?? this.month,
      opening: opening ?? this.opening,
      penambah: penambah ?? this.penambah,
      actual: actual ?? this.actual,
      untungRugi: untungRugi ?? this.untungRugi,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (opening.present) {
      map['opening'] = Variable<int>(opening.value);
    }
    if (penambah.present) {
      map['penambah'] = Variable<int>(penambah.value);
    }
    if (actual.present) {
      map['actual'] = Variable<int>(actual.value);
    }
    if (untungRugi.present) {
      map['untung_rugi'] = Variable<int>(untungRugi.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetMonthEntriesCompanion(')
          ..write('id: $id, ')
          ..write('assetId: $assetId, ')
          ..write('month: $month, ')
          ..write('opening: $opening, ')
          ..write('penambah: $penambah, ')
          ..write('actual: $actual, ')
          ..write('untungRugi: $untungRugi, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $SpendingGroupsTable spendingGroups = $SpendingGroupsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $SpendingItemsTable spendingItems = $SpendingItemsTable(this);
  late final $PlanLinesTable planLines = $PlanLinesTable(this);
  late final $MonthlyPlansTable monthlyPlans = $MonthlyPlansTable(this);
  late final $PlanSpendLinesTable planSpendLines = $PlanSpendLinesTable(this);
  late final $AssetsTable assets = $AssetsTable(this);
  late final $AssetMonthEntriesTable assetMonthEntries =
      $AssetMonthEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transactions,
    spendingGroups,
    categories,
    spendingItems,
    planLines,
    monthlyPlans,
    planSpendLines,
    assets,
    assetMonthEntries,
  ];
}

typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      required int amount,
      required String spendingItemId,
      Value<String> spendingItemName,
      Value<String?> categoryId,
      Value<String> categoryName,
      required DateTime spentAt,
      Value<String?> note,
      required SyncStatus syncStatus,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String?> serverId,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<int> amount,
      Value<String> spendingItemId,
      Value<String> spendingItemName,
      Value<String?> categoryId,
      Value<String> categoryName,
      Value<DateTime> spentAt,
      Value<String?> note,
      Value<SyncStatus> syncStatus,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String?> serverId,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spendingItemId => $composableBuilder(
    column: $table.spendingItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spendingItemName => $composableBuilder(
    column: $table.spendingItemName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, int> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spendingItemId => $composableBuilder(
    column: $table.spendingItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spendingItemName => $composableBuilder(
    column: $table.spendingItemName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get spendingItemId => $composableBuilder(
    column: $table.spendingItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get spendingItemName => $composableBuilder(
    column: $table.spendingItemName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get spentAt =>
      $composableBuilder(column: $table.spentAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, int> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          Transaction,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (
            Transaction,
            BaseReferences<_$AppDatabase, $TransactionsTable, Transaction>,
          ),
          Transaction,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> spendingItemId = const Value.absent(),
                Value<String> spendingItemName = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                Value<DateTime> spentAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                amount: amount,
                spendingItemId: spendingItemId,
                spendingItemName: spendingItemName,
                categoryId: categoryId,
                categoryName: categoryName,
                spentAt: spentAt,
                note: note,
                syncStatus: syncStatus,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverId: serverId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int amount,
                required String spendingItemId,
                Value<String> spendingItemName = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> categoryName = const Value.absent(),
                required DateTime spentAt,
                Value<String?> note = const Value.absent(),
                required SyncStatus syncStatus,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String?> serverId = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                amount: amount,
                spendingItemId: spendingItemId,
                spendingItemName: spendingItemName,
                categoryId: categoryId,
                categoryName: categoryName,
                spentAt: spentAt,
                note: note,
                syncStatus: syncStatus,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverId: serverId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      Transaction,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (
        Transaction,
        BaseReferences<_$AppDatabase, $TransactionsTable, Transaction>,
      ),
      Transaction,
      PrefetchHooks Function()
    >;
typedef $$SpendingGroupsTableCreateCompanionBuilder =
    SpendingGroupsCompanion Function({
      required String id,
      required String key,
      required String label,
      Value<int> sort,
      Value<bool> active,
      Value<int> rowid,
    });
typedef $$SpendingGroupsTableUpdateCompanionBuilder =
    SpendingGroupsCompanion Function({
      Value<String> id,
      Value<String> key,
      Value<String> label,
      Value<int> sort,
      Value<bool> active,
      Value<int> rowid,
    });

class $$SpendingGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $SpendingGroupsTable> {
  $$SpendingGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SpendingGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $SpendingGroupsTable> {
  $$SpendingGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpendingGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpendingGroupsTable> {
  $$SpendingGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);
}

class $$SpendingGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpendingGroupsTable,
          SpendingGroup,
          $$SpendingGroupsTableFilterComposer,
          $$SpendingGroupsTableOrderingComposer,
          $$SpendingGroupsTableAnnotationComposer,
          $$SpendingGroupsTableCreateCompanionBuilder,
          $$SpendingGroupsTableUpdateCompanionBuilder,
          (
            SpendingGroup,
            BaseReferences<_$AppDatabase, $SpendingGroupsTable, SpendingGroup>,
          ),
          SpendingGroup,
          PrefetchHooks Function()
        > {
  $$SpendingGroupsTableTableManager(
    _$AppDatabase db,
    $SpendingGroupsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpendingGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpendingGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpendingGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpendingGroupsCompanion(
                id: id,
                key: key,
                label: label,
                sort: sort,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String key,
                required String label,
                Value<int> sort = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpendingGroupsCompanion.insert(
                id: id,
                key: key,
                label: label,
                sort: sort,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SpendingGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpendingGroupsTable,
      SpendingGroup,
      $$SpendingGroupsTableFilterComposer,
      $$SpendingGroupsTableOrderingComposer,
      $$SpendingGroupsTableAnnotationComposer,
      $$SpendingGroupsTableCreateCompanionBuilder,
      $$SpendingGroupsTableUpdateCompanionBuilder,
      (
        SpendingGroup,
        BaseReferences<_$AppDatabase, $SpendingGroupsTable, SpendingGroup>,
      ),
      SpendingGroup,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String id,
      required String name,
      required String groupKey,
      Value<String> groupLabel,
      Value<int> sort,
      Value<bool> active,
      Value<int> rowid,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> groupKey,
      Value<String> groupLabel,
      Value<int> sort,
      Value<bool> active,
      Value<int> rowid,
    });

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupKey => $composableBuilder(
    column: $table.groupKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupLabel => $composableBuilder(
    column: $table.groupLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupKey => $composableBuilder(
    column: $table.groupKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupLabel => $composableBuilder(
    column: $table.groupLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get groupKey =>
      $composableBuilder(column: $table.groupKey, builder: (column) => column);

  GeneratedColumn<String> get groupLabel => $composableBuilder(
    column: $table.groupLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> groupKey = const Value.absent(),
                Value<String> groupLabel = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                groupKey: groupKey,
                groupLabel: groupLabel,
                sort: sort,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String groupKey,
                Value<String> groupLabel = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                groupKey: groupKey,
                groupLabel: groupLabel,
                sort: sort,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $$SpendingItemsTableCreateCompanionBuilder =
    SpendingItemsCompanion Function({
      required String id,
      required String name,
      required String categoryId,
      Value<int> sort,
      Value<bool> active,
      Value<int> budgetAmount,
      Value<int> rowid,
    });
typedef $$SpendingItemsTableUpdateCompanionBuilder =
    SpendingItemsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> categoryId,
      Value<int> sort,
      Value<bool> active,
      Value<int> budgetAmount,
      Value<int> rowid,
    });

class $$SpendingItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SpendingItemsTable> {
  $$SpendingItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get budgetAmount => $composableBuilder(
    column: $table.budgetAmount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SpendingItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SpendingItemsTable> {
  $$SpendingItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get budgetAmount => $composableBuilder(
    column: $table.budgetAmount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpendingItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpendingItemsTable> {
  $$SpendingItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<int> get budgetAmount => $composableBuilder(
    column: $table.budgetAmount,
    builder: (column) => column,
  );
}

class $$SpendingItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpendingItemsTable,
          SpendingItem,
          $$SpendingItemsTableFilterComposer,
          $$SpendingItemsTableOrderingComposer,
          $$SpendingItemsTableAnnotationComposer,
          $$SpendingItemsTableCreateCompanionBuilder,
          $$SpendingItemsTableUpdateCompanionBuilder,
          (
            SpendingItem,
            BaseReferences<_$AppDatabase, $SpendingItemsTable, SpendingItem>,
          ),
          SpendingItem,
          PrefetchHooks Function()
        > {
  $$SpendingItemsTableTableManager(_$AppDatabase db, $SpendingItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpendingItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpendingItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpendingItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> budgetAmount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpendingItemsCompanion(
                id: id,
                name: name,
                categoryId: categoryId,
                sort: sort,
                active: active,
                budgetAmount: budgetAmount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String categoryId,
                Value<int> sort = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> budgetAmount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpendingItemsCompanion.insert(
                id: id,
                name: name,
                categoryId: categoryId,
                sort: sort,
                active: active,
                budgetAmount: budgetAmount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SpendingItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpendingItemsTable,
      SpendingItem,
      $$SpendingItemsTableFilterComposer,
      $$SpendingItemsTableOrderingComposer,
      $$SpendingItemsTableAnnotationComposer,
      $$SpendingItemsTableCreateCompanionBuilder,
      $$SpendingItemsTableUpdateCompanionBuilder,
      (
        SpendingItem,
        BaseReferences<_$AppDatabase, $SpendingItemsTable, SpendingItem>,
      ),
      SpendingItem,
      PrefetchHooks Function()
    >;
typedef $$PlanLinesTableCreateCompanionBuilder =
    PlanLinesCompanion Function({
      required String id,
      required String month,
      required String kind,
      required String name,
      required int planned,
      Value<int> realized,
      Value<int> sort,
      Value<int> rowid,
    });
typedef $$PlanLinesTableUpdateCompanionBuilder =
    PlanLinesCompanion Function({
      Value<String> id,
      Value<String> month,
      Value<String> kind,
      Value<String> name,
      Value<int> planned,
      Value<int> realized,
      Value<int> sort,
      Value<int> rowid,
    });

class $$PlanLinesTableFilterComposer
    extends Composer<_$AppDatabase, $PlanLinesTable> {
  $$PlanLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get realized => $composableBuilder(
    column: $table.realized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanLinesTable> {
  $$PlanLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get realized => $composableBuilder(
    column: $table.realized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanLinesTable> {
  $$PlanLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get planned =>
      $composableBuilder(column: $table.planned, builder: (column) => column);

  GeneratedColumn<int> get realized =>
      $composableBuilder(column: $table.realized, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);
}

class $$PlanLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanLinesTable,
          PlanLine,
          $$PlanLinesTableFilterComposer,
          $$PlanLinesTableOrderingComposer,
          $$PlanLinesTableAnnotationComposer,
          $$PlanLinesTableCreateCompanionBuilder,
          $$PlanLinesTableUpdateCompanionBuilder,
          (PlanLine, BaseReferences<_$AppDatabase, $PlanLinesTable, PlanLine>),
          PlanLine,
          PrefetchHooks Function()
        > {
  $$PlanLinesTableTableManager(_$AppDatabase db, $PlanLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> month = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> planned = const Value.absent(),
                Value<int> realized = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanLinesCompanion(
                id: id,
                month: month,
                kind: kind,
                name: name,
                planned: planned,
                realized: realized,
                sort: sort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String month,
                required String kind,
                required String name,
                required int planned,
                Value<int> realized = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanLinesCompanion.insert(
                id: id,
                month: month,
                kind: kind,
                name: name,
                planned: planned,
                realized: realized,
                sort: sort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanLinesTable,
      PlanLine,
      $$PlanLinesTableFilterComposer,
      $$PlanLinesTableOrderingComposer,
      $$PlanLinesTableAnnotationComposer,
      $$PlanLinesTableCreateCompanionBuilder,
      $$PlanLinesTableUpdateCompanionBuilder,
      (PlanLine, BaseReferences<_$AppDatabase, $PlanLinesTable, PlanLine>),
      PlanLine,
      PrefetchHooks Function()
    >;
typedef $$MonthlyPlansTableCreateCompanionBuilder =
    MonthlyPlansCompanion Function({
      required String month,
      Value<int> buffer,
      Value<int> rowid,
    });
typedef $$MonthlyPlansTableUpdateCompanionBuilder =
    MonthlyPlansCompanion Function({
      Value<String> month,
      Value<int> buffer,
      Value<int> rowid,
    });

class $$MonthlyPlansTableFilterComposer
    extends Composer<_$AppDatabase, $MonthlyPlansTable> {
  $$MonthlyPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get buffer => $composableBuilder(
    column: $table.buffer,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MonthlyPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthlyPlansTable> {
  $$MonthlyPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get buffer => $composableBuilder(
    column: $table.buffer,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthlyPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthlyPlansTable> {
  $$MonthlyPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<int> get buffer =>
      $composableBuilder(column: $table.buffer, builder: (column) => column);
}

class $$MonthlyPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthlyPlansTable,
          MonthlyPlan,
          $$MonthlyPlansTableFilterComposer,
          $$MonthlyPlansTableOrderingComposer,
          $$MonthlyPlansTableAnnotationComposer,
          $$MonthlyPlansTableCreateCompanionBuilder,
          $$MonthlyPlansTableUpdateCompanionBuilder,
          (
            MonthlyPlan,
            BaseReferences<_$AppDatabase, $MonthlyPlansTable, MonthlyPlan>,
          ),
          MonthlyPlan,
          PrefetchHooks Function()
        > {
  $$MonthlyPlansTableTableManager(_$AppDatabase db, $MonthlyPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthlyPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthlyPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthlyPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> month = const Value.absent(),
                Value<int> buffer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthlyPlansCompanion(
                month: month,
                buffer: buffer,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String month,
                Value<int> buffer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthlyPlansCompanion.insert(
                month: month,
                buffer: buffer,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MonthlyPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthlyPlansTable,
      MonthlyPlan,
      $$MonthlyPlansTableFilterComposer,
      $$MonthlyPlansTableOrderingComposer,
      $$MonthlyPlansTableAnnotationComposer,
      $$MonthlyPlansTableCreateCompanionBuilder,
      $$MonthlyPlansTableUpdateCompanionBuilder,
      (
        MonthlyPlan,
        BaseReferences<_$AppDatabase, $MonthlyPlansTable, MonthlyPlan>,
      ),
      MonthlyPlan,
      PrefetchHooks Function()
    >;
typedef $$PlanSpendLinesTableCreateCompanionBuilder =
    PlanSpendLinesCompanion Function({
      required String id,
      required String month,
      required String spendingItemId,
      required int planned,
      Value<int> sort,
      Value<int> rowid,
    });
typedef $$PlanSpendLinesTableUpdateCompanionBuilder =
    PlanSpendLinesCompanion Function({
      Value<String> id,
      Value<String> month,
      Value<String> spendingItemId,
      Value<int> planned,
      Value<int> sort,
      Value<int> rowid,
    });

class $$PlanSpendLinesTableFilterComposer
    extends Composer<_$AppDatabase, $PlanSpendLinesTable> {
  $$PlanSpendLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spendingItemId => $composableBuilder(
    column: $table.spendingItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanSpendLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanSpendLinesTable> {
  $$PlanSpendLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spendingItemId => $composableBuilder(
    column: $table.spendingItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanSpendLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanSpendLinesTable> {
  $$PlanSpendLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<String> get spendingItemId => $composableBuilder(
    column: $table.spendingItemId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get planned =>
      $composableBuilder(column: $table.planned, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);
}

class $$PlanSpendLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanSpendLinesTable,
          PlanSpendLine,
          $$PlanSpendLinesTableFilterComposer,
          $$PlanSpendLinesTableOrderingComposer,
          $$PlanSpendLinesTableAnnotationComposer,
          $$PlanSpendLinesTableCreateCompanionBuilder,
          $$PlanSpendLinesTableUpdateCompanionBuilder,
          (
            PlanSpendLine,
            BaseReferences<_$AppDatabase, $PlanSpendLinesTable, PlanSpendLine>,
          ),
          PlanSpendLine,
          PrefetchHooks Function()
        > {
  $$PlanSpendLinesTableTableManager(
    _$AppDatabase db,
    $PlanSpendLinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanSpendLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanSpendLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanSpendLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> month = const Value.absent(),
                Value<String> spendingItemId = const Value.absent(),
                Value<int> planned = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanSpendLinesCompanion(
                id: id,
                month: month,
                spendingItemId: spendingItemId,
                planned: planned,
                sort: sort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String month,
                required String spendingItemId,
                required int planned,
                Value<int> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanSpendLinesCompanion.insert(
                id: id,
                month: month,
                spendingItemId: spendingItemId,
                planned: planned,
                sort: sort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanSpendLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanSpendLinesTable,
      PlanSpendLine,
      $$PlanSpendLinesTableFilterComposer,
      $$PlanSpendLinesTableOrderingComposer,
      $$PlanSpendLinesTableAnnotationComposer,
      $$PlanSpendLinesTableCreateCompanionBuilder,
      $$PlanSpendLinesTableUpdateCompanionBuilder,
      (
        PlanSpendLine,
        BaseReferences<_$AppDatabase, $PlanSpendLinesTable, PlanSpendLine>,
      ),
      PlanSpendLine,
      PrefetchHooks Function()
    >;
typedef $$AssetsTableCreateCompanionBuilder =
    AssetsCompanion Function({
      required String id,
      required String name,
      required String typeKey,
      Value<String> typeLabel,
      Value<int> sort,
      Value<bool> active,
      Value<int> rowid,
    });
typedef $$AssetsTableUpdateCompanionBuilder =
    AssetsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> typeKey,
      Value<String> typeLabel,
      Value<int> sort,
      Value<bool> active,
      Value<int> rowid,
    });

class $$AssetsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeKey => $composableBuilder(
    column: $table.typeKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeLabel => $composableBuilder(
    column: $table.typeLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeKey => $composableBuilder(
    column: $table.typeKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeLabel => $composableBuilder(
    column: $table.typeLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get typeKey =>
      $composableBuilder(column: $table.typeKey, builder: (column) => column);

  GeneratedColumn<String> get typeLabel =>
      $composableBuilder(column: $table.typeLabel, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);
}

class $$AssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetsTable,
          Asset,
          $$AssetsTableFilterComposer,
          $$AssetsTableOrderingComposer,
          $$AssetsTableAnnotationComposer,
          $$AssetsTableCreateCompanionBuilder,
          $$AssetsTableUpdateCompanionBuilder,
          (Asset, BaseReferences<_$AppDatabase, $AssetsTable, Asset>),
          Asset,
          PrefetchHooks Function()
        > {
  $$AssetsTableTableManager(_$AppDatabase db, $AssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> typeKey = const Value.absent(),
                Value<String> typeLabel = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetsCompanion(
                id: id,
                name: name,
                typeKey: typeKey,
                typeLabel: typeLabel,
                sort: sort,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String typeKey,
                Value<String> typeLabel = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetsCompanion.insert(
                id: id,
                name: name,
                typeKey: typeKey,
                typeLabel: typeLabel,
                sort: sort,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetsTable,
      Asset,
      $$AssetsTableFilterComposer,
      $$AssetsTableOrderingComposer,
      $$AssetsTableAnnotationComposer,
      $$AssetsTableCreateCompanionBuilder,
      $$AssetsTableUpdateCompanionBuilder,
      (Asset, BaseReferences<_$AppDatabase, $AssetsTable, Asset>),
      Asset,
      PrefetchHooks Function()
    >;
typedef $$AssetMonthEntriesTableCreateCompanionBuilder =
    AssetMonthEntriesCompanion Function({
      required String id,
      required String assetId,
      required String month,
      Value<int> opening,
      Value<int> penambah,
      Value<int> actual,
      Value<int> untungRugi,
      Value<int> rowid,
    });
typedef $$AssetMonthEntriesTableUpdateCompanionBuilder =
    AssetMonthEntriesCompanion Function({
      Value<String> id,
      Value<String> assetId,
      Value<String> month,
      Value<int> opening,
      Value<int> penambah,
      Value<int> actual,
      Value<int> untungRugi,
      Value<int> rowid,
    });

class $$AssetMonthEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AssetMonthEntriesTable> {
  $$AssetMonthEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get penambah => $composableBuilder(
    column: $table.penambah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actual => $composableBuilder(
    column: $table.actual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get untungRugi => $composableBuilder(
    column: $table.untungRugi,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssetMonthEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetMonthEntriesTable> {
  $$AssetMonthEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get penambah => $composableBuilder(
    column: $table.penambah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actual => $composableBuilder(
    column: $table.actual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get untungRugi => $composableBuilder(
    column: $table.untungRugi,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssetMonthEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetMonthEntriesTable> {
  $$AssetMonthEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<int> get opening =>
      $composableBuilder(column: $table.opening, builder: (column) => column);

  GeneratedColumn<int> get penambah =>
      $composableBuilder(column: $table.penambah, builder: (column) => column);

  GeneratedColumn<int> get actual =>
      $composableBuilder(column: $table.actual, builder: (column) => column);

  GeneratedColumn<int> get untungRugi => $composableBuilder(
    column: $table.untungRugi,
    builder: (column) => column,
  );
}

class $$AssetMonthEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetMonthEntriesTable,
          AssetMonthEntry,
          $$AssetMonthEntriesTableFilterComposer,
          $$AssetMonthEntriesTableOrderingComposer,
          $$AssetMonthEntriesTableAnnotationComposer,
          $$AssetMonthEntriesTableCreateCompanionBuilder,
          $$AssetMonthEntriesTableUpdateCompanionBuilder,
          (
            AssetMonthEntry,
            BaseReferences<
              _$AppDatabase,
              $AssetMonthEntriesTable,
              AssetMonthEntry
            >,
          ),
          AssetMonthEntry,
          PrefetchHooks Function()
        > {
  $$AssetMonthEntriesTableTableManager(
    _$AppDatabase db,
    $AssetMonthEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetMonthEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetMonthEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetMonthEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> assetId = const Value.absent(),
                Value<String> month = const Value.absent(),
                Value<int> opening = const Value.absent(),
                Value<int> penambah = const Value.absent(),
                Value<int> actual = const Value.absent(),
                Value<int> untungRugi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetMonthEntriesCompanion(
                id: id,
                assetId: assetId,
                month: month,
                opening: opening,
                penambah: penambah,
                actual: actual,
                untungRugi: untungRugi,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String assetId,
                required String month,
                Value<int> opening = const Value.absent(),
                Value<int> penambah = const Value.absent(),
                Value<int> actual = const Value.absent(),
                Value<int> untungRugi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetMonthEntriesCompanion.insert(
                id: id,
                assetId: assetId,
                month: month,
                opening: opening,
                penambah: penambah,
                actual: actual,
                untungRugi: untungRugi,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssetMonthEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetMonthEntriesTable,
      AssetMonthEntry,
      $$AssetMonthEntriesTableFilterComposer,
      $$AssetMonthEntriesTableOrderingComposer,
      $$AssetMonthEntriesTableAnnotationComposer,
      $$AssetMonthEntriesTableCreateCompanionBuilder,
      $$AssetMonthEntriesTableUpdateCompanionBuilder,
      (
        AssetMonthEntry,
        BaseReferences<_$AppDatabase, $AssetMonthEntriesTable, AssetMonthEntry>,
      ),
      AssetMonthEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$SpendingGroupsTableTableManager get spendingGroups =>
      $$SpendingGroupsTableTableManager(_db, _db.spendingGroups);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$SpendingItemsTableTableManager get spendingItems =>
      $$SpendingItemsTableTableManager(_db, _db.spendingItems);
  $$PlanLinesTableTableManager get planLines =>
      $$PlanLinesTableTableManager(_db, _db.planLines);
  $$MonthlyPlansTableTableManager get monthlyPlans =>
      $$MonthlyPlansTableTableManager(_db, _db.monthlyPlans);
  $$PlanSpendLinesTableTableManager get planSpendLines =>
      $$PlanSpendLinesTableTableManager(_db, _db.planSpendLines);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db, _db.assets);
  $$AssetMonthEntriesTableTableManager get assetMonthEntries =>
      $$AssetMonthEntriesTableTableManager(_db, _db.assetMonthEntries);
}
