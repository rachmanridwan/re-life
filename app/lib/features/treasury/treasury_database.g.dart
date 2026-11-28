// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'treasury_database.dart';

// ignore_for_file: type=lint
class $TrCategoriesTable extends TrCategories
    with TableInfo<$TrCategoriesTable, TrCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, kind, archived];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tr_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $TrCategoriesTable createAlias(String alias) {
    return $TrCategoriesTable(attachedDatabase, alias);
  }
}

class TrCategory extends DataClass implements Insertable<TrCategory> {
  final int id;
  final String name;

  /// 'expense' | 'income'
  final String kind;
  final bool archived;
  const TrCategory({
    required this.id,
    required this.name,
    required this.kind,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  TrCategoriesCompanion toCompanion(bool nullToAbsent) {
    return TrCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      archived: Value(archived),
    );
  }

  factory TrCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrCategory(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  TrCategory copyWith({int? id, String? name, String? kind, bool? archived}) =>
      TrCategory(
        id: id ?? this.id,
        name: name ?? this.name,
        kind: kind ?? this.kind,
        archived: archived ?? this.archived,
      );
  TrCategory copyWithCompanion(TrCategoriesCompanion data) {
    return TrCategory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrCategory(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, kind, archived);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrCategory &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.archived == this.archived);
}

class TrCategoriesCompanion extends UpdateCompanion<TrCategory> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<bool> archived;
  const TrCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.archived = const Value.absent(),
  });
  TrCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String kind,
    this.archived = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind);
  static Insertable<TrCategory> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (archived != null) 'archived': archived,
    });
  }

  TrCategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? kind,
    Value<bool>? archived,
  }) {
    return TrCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      archived: archived ?? this.archived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $TrMethodsTable extends TrMethods
    with TableInfo<$TrMethodsTable, TrMethod> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrMethodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, archived];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tr_methods';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrMethod> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrMethod map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrMethod(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $TrMethodsTable createAlias(String alias) {
    return $TrMethodsTable(attachedDatabase, alias);
  }
}

class TrMethod extends DataClass implements Insertable<TrMethod> {
  final int id;
  final String name;
  final bool archived;
  const TrMethod({
    required this.id,
    required this.name,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  TrMethodsCompanion toCompanion(bool nullToAbsent) {
    return TrMethodsCompanion(
      id: Value(id),
      name: Value(name),
      archived: Value(archived),
    );
  }

  factory TrMethod.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrMethod(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  TrMethod copyWith({int? id, String? name, bool? archived}) => TrMethod(
    id: id ?? this.id,
    name: name ?? this.name,
    archived: archived ?? this.archived,
  );
  TrMethod copyWithCompanion(TrMethodsCompanion data) {
    return TrMethod(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrMethod(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, archived);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrMethod &&
          other.id == this.id &&
          other.name == this.name &&
          other.archived == this.archived);
}

class TrMethodsCompanion extends UpdateCompanion<TrMethod> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> archived;
  const TrMethodsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.archived = const Value.absent(),
  });
  TrMethodsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.archived = const Value.absent(),
  }) : name = Value(name);
  static Insertable<TrMethod> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (archived != null) 'archived': archived,
    });
  }

  TrMethodsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? archived,
  }) {
    return TrMethodsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      archived: archived ?? this.archived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrMethodsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $TrTransactionsTable extends TrTransactions
    with TableInfo<$TrTransactionsTable, TrTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tr_categories (id)',
    ),
  );
  static const VerificationMeta _methodIdMeta = const VerificationMeta(
    'methodId',
  );
  @override
  late final GeneratedColumn<int> methodId = GeneratedColumn<int>(
    'method_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tr_methods (id)',
    ),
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
  static const VerificationMeta _occurredOnMeta = const VerificationMeta(
    'occurredOn',
  );
  @override
  late final GeneratedColumn<String> occurredOn = GeneratedColumn<String>(
    'occurred_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _recurringIdMeta = const VerificationMeta(
    'recurringId',
  );
  @override
  late final GeneratedColumn<int> recurringId = GeneratedColumn<int>(
    'recurring_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    amount,
    categoryId,
    methodId,
    note,
    occurredOn,
    source,
    recurringId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tr_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('method_id')) {
      context.handle(
        _methodIdMeta,
        methodId.isAcceptableOrUnknown(data['method_id']!, _methodIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('occurred_on')) {
      context.handle(
        _occurredOnMeta,
        occurredOn.isAcceptableOrUnknown(data['occurred_on']!, _occurredOnMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredOnMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('recurring_id')) {
      context.handle(
        _recurringIdMeta,
        recurringId.isAcceptableOrUnknown(
          data['recurring_id']!,
          _recurringIdMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      methodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}method_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      occurredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_on'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      recurringId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurring_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TrTransactionsTable createAlias(String alias) {
    return $TrTransactionsTable(attachedDatabase, alias);
  }
}

class TrTransaction extends DataClass implements Insertable<TrTransaction> {
  final int id;

  /// 'expense' | 'income'
  final String kind;
  final int amount;
  final int categoryId;
  final int? methodId;
  final String? note;

  /// Local calendar day, YYYY-MM-DD.
  final String occurredOn;

  /// 'manual' now; 'auto' for the auto-logging that arrives later ("Verified" needs 80% of these).
  final String source;
  final int? recurringId;
  final String createdAt;
  const TrTransaction({
    required this.id,
    required this.kind,
    required this.amount,
    required this.categoryId,
    this.methodId,
    this.note,
    required this.occurredOn,
    required this.source,
    this.recurringId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['amount'] = Variable<int>(amount);
    map['category_id'] = Variable<int>(categoryId);
    if (!nullToAbsent || methodId != null) {
      map['method_id'] = Variable<int>(methodId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['occurred_on'] = Variable<String>(occurredOn);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || recurringId != null) {
      map['recurring_id'] = Variable<int>(recurringId);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  TrTransactionsCompanion toCompanion(bool nullToAbsent) {
    return TrTransactionsCompanion(
      id: Value(id),
      kind: Value(kind),
      amount: Value(amount),
      categoryId: Value(categoryId),
      methodId: methodId == null && nullToAbsent
          ? const Value.absent()
          : Value(methodId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      occurredOn: Value(occurredOn),
      source: Value(source),
      recurringId: recurringId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurringId),
      createdAt: Value(createdAt),
    );
  }

  factory TrTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrTransaction(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      amount: serializer.fromJson<int>(json['amount']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      methodId: serializer.fromJson<int?>(json['methodId']),
      note: serializer.fromJson<String?>(json['note']),
      occurredOn: serializer.fromJson<String>(json['occurredOn']),
      source: serializer.fromJson<String>(json['source']),
      recurringId: serializer.fromJson<int?>(json['recurringId']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'amount': serializer.toJson<int>(amount),
      'categoryId': serializer.toJson<int>(categoryId),
      'methodId': serializer.toJson<int?>(methodId),
      'note': serializer.toJson<String?>(note),
      'occurredOn': serializer.toJson<String>(occurredOn),
      'source': serializer.toJson<String>(source),
      'recurringId': serializer.toJson<int?>(recurringId),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  TrTransaction copyWith({
    int? id,
    String? kind,
    int? amount,
    int? categoryId,
    Value<int?> methodId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? occurredOn,
    String? source,
    Value<int?> recurringId = const Value.absent(),
    String? createdAt,
  }) => TrTransaction(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    categoryId: categoryId ?? this.categoryId,
    methodId: methodId.present ? methodId.value : this.methodId,
    note: note.present ? note.value : this.note,
    occurredOn: occurredOn ?? this.occurredOn,
    source: source ?? this.source,
    recurringId: recurringId.present ? recurringId.value : this.recurringId,
    createdAt: createdAt ?? this.createdAt,
  );
  TrTransaction copyWithCompanion(TrTransactionsCompanion data) {
    return TrTransaction(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      methodId: data.methodId.present ? data.methodId.value : this.methodId,
      note: data.note.present ? data.note.value : this.note,
      occurredOn: data.occurredOn.present
          ? data.occurredOn.value
          : this.occurredOn,
      source: data.source.present ? data.source.value : this.source,
      recurringId: data.recurringId.present
          ? data.recurringId.value
          : this.recurringId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrTransaction(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('methodId: $methodId, ')
          ..write('note: $note, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('source: $source, ')
          ..write('recurringId: $recurringId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    amount,
    categoryId,
    methodId,
    note,
    occurredOn,
    source,
    recurringId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrTransaction &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.categoryId == this.categoryId &&
          other.methodId == this.methodId &&
          other.note == this.note &&
          other.occurredOn == this.occurredOn &&
          other.source == this.source &&
          other.recurringId == this.recurringId &&
          other.createdAt == this.createdAt);
}

class TrTransactionsCompanion extends UpdateCompanion<TrTransaction> {
  final Value<int> id;
  final Value<String> kind;
  final Value<int> amount;
  final Value<int> categoryId;
  final Value<int?> methodId;
  final Value<String?> note;
  final Value<String> occurredOn;
  final Value<String> source;
  final Value<int?> recurringId;
  final Value<String> createdAt;
  const TrTransactionsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.methodId = const Value.absent(),
    this.note = const Value.absent(),
    this.occurredOn = const Value.absent(),
    this.source = const Value.absent(),
    this.recurringId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TrTransactionsCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required int amount,
    required int categoryId,
    this.methodId = const Value.absent(),
    this.note = const Value.absent(),
    required String occurredOn,
    this.source = const Value.absent(),
    this.recurringId = const Value.absent(),
    required String createdAt,
  }) : kind = Value(kind),
       amount = Value(amount),
       categoryId = Value(categoryId),
       occurredOn = Value(occurredOn),
       createdAt = Value(createdAt);
  static Insertable<TrTransaction> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<int>? categoryId,
    Expression<int>? methodId,
    Expression<String>? note,
    Expression<String>? occurredOn,
    Expression<String>? source,
    Expression<int>? recurringId,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (categoryId != null) 'category_id': categoryId,
      if (methodId != null) 'method_id': methodId,
      if (note != null) 'note': note,
      if (occurredOn != null) 'occurred_on': occurredOn,
      if (source != null) 'source': source,
      if (recurringId != null) 'recurring_id': recurringId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TrTransactionsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<int>? amount,
    Value<int>? categoryId,
    Value<int?>? methodId,
    Value<String?>? note,
    Value<String>? occurredOn,
    Value<String>? source,
    Value<int?>? recurringId,
    Value<String>? createdAt,
  }) {
    return TrTransactionsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      methodId: methodId ?? this.methodId,
      note: note ?? this.note,
      occurredOn: occurredOn ?? this.occurredOn,
      source: source ?? this.source,
      recurringId: recurringId ?? this.recurringId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (methodId.present) {
      map['method_id'] = Variable<int>(methodId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (occurredOn.present) {
      map['occurred_on'] = Variable<String>(occurredOn.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (recurringId.present) {
      map['recurring_id'] = Variable<int>(recurringId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('methodId: $methodId, ')
          ..write('note: $note, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('source: $source, ')
          ..write('recurringId: $recurringId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TrBudgetsTable extends TrBudgets
    with TableInfo<$TrBudgetsTable, TrBudget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrBudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tr_categories (id)',
    ),
  );
  static const VerificationMeta _limitAmountMeta = const VerificationMeta(
    'limitAmount',
  );
  @override
  late final GeneratedColumn<int> limitAmount = GeneratedColumn<int>(
    'limit_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, categoryId, limitAmount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tr_budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrBudget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('limit_amount')) {
      context.handle(
        _limitAmountMeta,
        limitAmount.isAcceptableOrUnknown(
          data['limit_amount']!,
          _limitAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_limitAmountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {categoryId},
  ];
  @override
  TrBudget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrBudget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      limitAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_amount'],
      )!,
    );
  }

  @override
  $TrBudgetsTable createAlias(String alias) {
    return $TrBudgetsTable(attachedDatabase, alias);
  }
}

class TrBudget extends DataClass implements Insertable<TrBudget> {
  final int id;
  final int categoryId;

  /// Monthly limit.
  final int limitAmount;
  const TrBudget({
    required this.id,
    required this.categoryId,
    required this.limitAmount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_id'] = Variable<int>(categoryId);
    map['limit_amount'] = Variable<int>(limitAmount);
    return map;
  }

  TrBudgetsCompanion toCompanion(bool nullToAbsent) {
    return TrBudgetsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      limitAmount: Value(limitAmount),
    );
  }

  factory TrBudget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrBudget(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      limitAmount: serializer.fromJson<int>(json['limitAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int>(categoryId),
      'limitAmount': serializer.toJson<int>(limitAmount),
    };
  }

  TrBudget copyWith({int? id, int? categoryId, int? limitAmount}) => TrBudget(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    limitAmount: limitAmount ?? this.limitAmount,
  );
  TrBudget copyWithCompanion(TrBudgetsCompanion data) {
    return TrBudget(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      limitAmount: data.limitAmount.present
          ? data.limitAmount.value
          : this.limitAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrBudget(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('limitAmount: $limitAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, categoryId, limitAmount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrBudget &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.limitAmount == this.limitAmount);
}

class TrBudgetsCompanion extends UpdateCompanion<TrBudget> {
  final Value<int> id;
  final Value<int> categoryId;
  final Value<int> limitAmount;
  const TrBudgetsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.limitAmount = const Value.absent(),
  });
  TrBudgetsCompanion.insert({
    this.id = const Value.absent(),
    required int categoryId,
    required int limitAmount,
  }) : categoryId = Value(categoryId),
       limitAmount = Value(limitAmount);
  static Insertable<TrBudget> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<int>? limitAmount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (limitAmount != null) 'limit_amount': limitAmount,
    });
  }

  TrBudgetsCompanion copyWith({
    Value<int>? id,
    Value<int>? categoryId,
    Value<int>? limitAmount,
  }) {
    return TrBudgetsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      limitAmount: limitAmount ?? this.limitAmount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (limitAmount.present) {
      map['limit_amount'] = Variable<int>(limitAmount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrBudgetsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('limitAmount: $limitAmount')
          ..write(')'))
        .toString();
  }
}

class $TrGoalsTable extends TrGoals with TableInfo<$TrGoalsTable, TrGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _targetAmountMeta = const VerificationMeta(
    'targetAmount',
  );
  @override
  late final GeneratedColumn<int> targetAmount = GeneratedColumn<int>(
    'target_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAmountMeta = const VerificationMeta(
    'savedAmount',
  );
  @override
  late final GeneratedColumn<int> savedAmount = GeneratedColumn<int>(
    'saved_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _emergencyMeta = const VerificationMeta(
    'emergency',
  );
  @override
  late final GeneratedColumn<bool> emergency = GeneratedColumn<bool>(
    'emergency',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("emergency" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    targetAmount,
    savedAmount,
    emergency,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tr_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target_amount')) {
      context.handle(
        _targetAmountMeta,
        targetAmount.isAcceptableOrUnknown(
          data['target_amount']!,
          _targetAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetAmountMeta);
    }
    if (data.containsKey('saved_amount')) {
      context.handle(
        _savedAmountMeta,
        savedAmount.isAcceptableOrUnknown(
          data['saved_amount']!,
          _savedAmountMeta,
        ),
      );
    }
    if (data.containsKey('emergency')) {
      context.handle(
        _emergencyMeta,
        emergency.isAcceptableOrUnknown(data['emergency']!, _emergencyMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      targetAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_amount'],
      )!,
      savedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_amount'],
      )!,
      emergency: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}emergency'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TrGoalsTable createAlias(String alias) {
    return $TrGoalsTable(attachedDatabase, alias);
  }
}

class TrGoal extends DataClass implements Insertable<TrGoal> {
  final int id;
  final String name;
  final int targetAmount;
  final int savedAmount;

  /// The emergency fund is measured in months of spending instead of a plain percentage.
  final bool emergency;
  final String createdAt;
  const TrGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
    required this.emergency,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['target_amount'] = Variable<int>(targetAmount);
    map['saved_amount'] = Variable<int>(savedAmount);
    map['emergency'] = Variable<bool>(emergency);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  TrGoalsCompanion toCompanion(bool nullToAbsent) {
    return TrGoalsCompanion(
      id: Value(id),
      name: Value(name),
      targetAmount: Value(targetAmount),
      savedAmount: Value(savedAmount),
      emergency: Value(emergency),
      createdAt: Value(createdAt),
    );
  }

  factory TrGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrGoal(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      targetAmount: serializer.fromJson<int>(json['targetAmount']),
      savedAmount: serializer.fromJson<int>(json['savedAmount']),
      emergency: serializer.fromJson<bool>(json['emergency']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'targetAmount': serializer.toJson<int>(targetAmount),
      'savedAmount': serializer.toJson<int>(savedAmount),
      'emergency': serializer.toJson<bool>(emergency),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  TrGoal copyWith({
    int? id,
    String? name,
    int? targetAmount,
    int? savedAmount,
    bool? emergency,
    String? createdAt,
  }) => TrGoal(
    id: id ?? this.id,
    name: name ?? this.name,
    targetAmount: targetAmount ?? this.targetAmount,
    savedAmount: savedAmount ?? this.savedAmount,
    emergency: emergency ?? this.emergency,
    createdAt: createdAt ?? this.createdAt,
  );
  TrGoal copyWithCompanion(TrGoalsCompanion data) {
    return TrGoal(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      savedAmount: data.savedAmount.present
          ? data.savedAmount.value
          : this.savedAmount,
      emergency: data.emergency.present ? data.emergency.value : this.emergency,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrGoal(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('savedAmount: $savedAmount, ')
          ..write('emergency: $emergency, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, targetAmount, savedAmount, emergency, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrGoal &&
          other.id == this.id &&
          other.name == this.name &&
          other.targetAmount == this.targetAmount &&
          other.savedAmount == this.savedAmount &&
          other.emergency == this.emergency &&
          other.createdAt == this.createdAt);
}

class TrGoalsCompanion extends UpdateCompanion<TrGoal> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> targetAmount;
  final Value<int> savedAmount;
  final Value<bool> emergency;
  final Value<String> createdAt;
  const TrGoalsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.savedAmount = const Value.absent(),
    this.emergency = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TrGoalsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int targetAmount,
    this.savedAmount = const Value.absent(),
    this.emergency = const Value.absent(),
    required String createdAt,
  }) : name = Value(name),
       targetAmount = Value(targetAmount),
       createdAt = Value(createdAt);
  static Insertable<TrGoal> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? targetAmount,
    Expression<int>? savedAmount,
    Expression<bool>? emergency,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (savedAmount != null) 'saved_amount': savedAmount,
      if (emergency != null) 'emergency': emergency,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TrGoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? targetAmount,
    Value<int>? savedAmount,
    Value<bool>? emergency,
    Value<String>? createdAt,
  }) {
    return TrGoalsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      emergency: emergency ?? this.emergency,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (targetAmount.present) {
      map['target_amount'] = Variable<int>(targetAmount.value);
    }
    if (savedAmount.present) {
      map['saved_amount'] = Variable<int>(savedAmount.value);
    }
    if (emergency.present) {
      map['emergency'] = Variable<bool>(emergency.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrGoalsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('savedAmount: $savedAmount, ')
          ..write('emergency: $emergency, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TrRecurringTable extends TrRecurring
    with TableInfo<$TrRecurringTable, TrRecurringData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrRecurringTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayOfMonthMeta = const VerificationMeta(
    'dayOfMonth',
  );
  @override
  late final GeneratedColumn<int> dayOfMonth = GeneratedColumn<int>(
    'day_of_month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tr_categories (id)',
    ),
  );
  static const VerificationMeta _methodIdMeta = const VerificationMeta(
    'methodId',
  );
  @override
  late final GeneratedColumn<int> methodId = GeneratedColumn<int>(
    'method_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tr_methods (id)',
    ),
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
  static const VerificationMeta _createdOnMeta = const VerificationMeta(
    'createdOn',
  );
  @override
  late final GeneratedColumn<String> createdOn = GeneratedColumn<String>(
    'created_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('1970-01-01'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    amount,
    dayOfMonth,
    categoryId,
    methodId,
    active,
    createdOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tr_recurring';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrRecurringData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('day_of_month')) {
      context.handle(
        _dayOfMonthMeta,
        dayOfMonth.isAcceptableOrUnknown(
          data['day_of_month']!,
          _dayOfMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dayOfMonthMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('method_id')) {
      context.handle(
        _methodIdMeta,
        methodId.isAcceptableOrUnknown(data['method_id']!, _methodIdMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('created_on')) {
      context.handle(
        _createdOnMeta,
        createdOn.isAcceptableOrUnknown(data['created_on']!, _createdOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrRecurringData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrRecurringData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      dayOfMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_of_month'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      methodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}method_id'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      createdOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_on'],
      )!,
    );
  }

  @override
  $TrRecurringTable createAlias(String alias) {
    return $TrRecurringTable(attachedDatabase, alias);
  }
}

class TrRecurringData extends DataClass implements Insertable<TrRecurringData> {
  final int id;
  final String name;
  final int amount;

  /// 1 to 28, so every month has the day.
  final int dayOfMonth;
  final int categoryId;
  final int? methodId;
  final bool active;

  /// The day the bill was added. A bill counts from its first due date on or after this day, so adding rent
  /// on the 28th does not make this month's 5th a missed payment.
  final String createdOn;
  const TrRecurringData({
    required this.id,
    required this.name,
    required this.amount,
    required this.dayOfMonth,
    required this.categoryId,
    this.methodId,
    required this.active,
    required this.createdOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<int>(amount);
    map['day_of_month'] = Variable<int>(dayOfMonth);
    map['category_id'] = Variable<int>(categoryId);
    if (!nullToAbsent || methodId != null) {
      map['method_id'] = Variable<int>(methodId);
    }
    map['active'] = Variable<bool>(active);
    map['created_on'] = Variable<String>(createdOn);
    return map;
  }

  TrRecurringCompanion toCompanion(bool nullToAbsent) {
    return TrRecurringCompanion(
      id: Value(id),
      name: Value(name),
      amount: Value(amount),
      dayOfMonth: Value(dayOfMonth),
      categoryId: Value(categoryId),
      methodId: methodId == null && nullToAbsent
          ? const Value.absent()
          : Value(methodId),
      active: Value(active),
      createdOn: Value(createdOn),
    );
  }

  factory TrRecurringData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrRecurringData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<int>(json['amount']),
      dayOfMonth: serializer.fromJson<int>(json['dayOfMonth']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      methodId: serializer.fromJson<int?>(json['methodId']),
      active: serializer.fromJson<bool>(json['active']),
      createdOn: serializer.fromJson<String>(json['createdOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<int>(amount),
      'dayOfMonth': serializer.toJson<int>(dayOfMonth),
      'categoryId': serializer.toJson<int>(categoryId),
      'methodId': serializer.toJson<int?>(methodId),
      'active': serializer.toJson<bool>(active),
      'createdOn': serializer.toJson<String>(createdOn),
    };
  }

  TrRecurringData copyWith({
    int? id,
    String? name,
    int? amount,
    int? dayOfMonth,
    int? categoryId,
    Value<int?> methodId = const Value.absent(),
    bool? active,
    String? createdOn,
  }) => TrRecurringData(
    id: id ?? this.id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    dayOfMonth: dayOfMonth ?? this.dayOfMonth,
    categoryId: categoryId ?? this.categoryId,
    methodId: methodId.present ? methodId.value : this.methodId,
    active: active ?? this.active,
    createdOn: createdOn ?? this.createdOn,
  );
  TrRecurringData copyWithCompanion(TrRecurringCompanion data) {
    return TrRecurringData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      dayOfMonth: data.dayOfMonth.present
          ? data.dayOfMonth.value
          : this.dayOfMonth,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      methodId: data.methodId.present ? data.methodId.value : this.methodId,
      active: data.active.present ? data.active.value : this.active,
      createdOn: data.createdOn.present ? data.createdOn.value : this.createdOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrRecurringData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('categoryId: $categoryId, ')
          ..write('methodId: $methodId, ')
          ..write('active: $active, ')
          ..write('createdOn: $createdOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    amount,
    dayOfMonth,
    categoryId,
    methodId,
    active,
    createdOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrRecurringData &&
          other.id == this.id &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.dayOfMonth == this.dayOfMonth &&
          other.categoryId == this.categoryId &&
          other.methodId == this.methodId &&
          other.active == this.active &&
          other.createdOn == this.createdOn);
}

class TrRecurringCompanion extends UpdateCompanion<TrRecurringData> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> amount;
  final Value<int> dayOfMonth;
  final Value<int> categoryId;
  final Value<int?> methodId;
  final Value<bool> active;
  final Value<String> createdOn;
  const TrRecurringCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.methodId = const Value.absent(),
    this.active = const Value.absent(),
    this.createdOn = const Value.absent(),
  });
  TrRecurringCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int amount,
    required int dayOfMonth,
    required int categoryId,
    this.methodId = const Value.absent(),
    this.active = const Value.absent(),
    this.createdOn = const Value.absent(),
  }) : name = Value(name),
       amount = Value(amount),
       dayOfMonth = Value(dayOfMonth),
       categoryId = Value(categoryId);
  static Insertable<TrRecurringData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? amount,
    Expression<int>? dayOfMonth,
    Expression<int>? categoryId,
    Expression<int>? methodId,
    Expression<bool>? active,
    Expression<String>? createdOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (dayOfMonth != null) 'day_of_month': dayOfMonth,
      if (categoryId != null) 'category_id': categoryId,
      if (methodId != null) 'method_id': methodId,
      if (active != null) 'active': active,
      if (createdOn != null) 'created_on': createdOn,
    });
  }

  TrRecurringCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? amount,
    Value<int>? dayOfMonth,
    Value<int>? categoryId,
    Value<int?>? methodId,
    Value<bool>? active,
    Value<String>? createdOn,
  }) {
    return TrRecurringCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      categoryId: categoryId ?? this.categoryId,
      methodId: methodId ?? this.methodId,
      active: active ?? this.active,
      createdOn: createdOn ?? this.createdOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (dayOfMonth.present) {
      map['day_of_month'] = Variable<int>(dayOfMonth.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (methodId.present) {
      map['method_id'] = Variable<int>(methodId.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdOn.present) {
      map['created_on'] = Variable<String>(createdOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrRecurringCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('categoryId: $categoryId, ')
          ..write('methodId: $methodId, ')
          ..write('active: $active, ')
          ..write('createdOn: $createdOn')
          ..write(')'))
        .toString();
  }
}

class $TrBillPaymentsTable extends TrBillPayments
    with TableInfo<$TrBillPaymentsTable, TrBillPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrBillPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recurringIdMeta = const VerificationMeta(
    'recurringId',
  );
  @override
  late final GeneratedColumn<int> recurringId = GeneratedColumn<int>(
    'recurring_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tr_recurring (id)',
    ),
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
  static const VerificationMeta _paidOnMeta = const VerificationMeta('paidOn');
  @override
  late final GeneratedColumn<String> paidOn = GeneratedColumn<String>(
    'paid_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    recurringId,
    month,
    paidOn,
    transactionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tr_bill_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrBillPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('recurring_id')) {
      context.handle(
        _recurringIdMeta,
        recurringId.isAcceptableOrUnknown(
          data['recurring_id']!,
          _recurringIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recurringIdMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('paid_on')) {
      context.handle(
        _paidOnMeta,
        paidOn.isAcceptableOrUnknown(data['paid_on']!, _paidOnMeta),
      );
    } else if (isInserting) {
      context.missing(_paidOnMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recurringId, month};
  @override
  TrBillPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrBillPayment(
      recurringId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurring_id'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month'],
      )!,
      paidOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paid_on'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      ),
    );
  }

  @override
  $TrBillPaymentsTable createAlias(String alias) {
    return $TrBillPaymentsTable(attachedDatabase, alias);
  }
}

class TrBillPayment extends DataClass implements Insertable<TrBillPayment> {
  final int recurringId;

  /// YYYY-MM
  final String month;
  final String paidOn;
  final int? transactionId;
  const TrBillPayment({
    required this.recurringId,
    required this.month,
    required this.paidOn,
    this.transactionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['recurring_id'] = Variable<int>(recurringId);
    map['month'] = Variable<String>(month);
    map['paid_on'] = Variable<String>(paidOn);
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<int>(transactionId);
    }
    return map;
  }

  TrBillPaymentsCompanion toCompanion(bool nullToAbsent) {
    return TrBillPaymentsCompanion(
      recurringId: Value(recurringId),
      month: Value(month),
      paidOn: Value(paidOn),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
    );
  }

  factory TrBillPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrBillPayment(
      recurringId: serializer.fromJson<int>(json['recurringId']),
      month: serializer.fromJson<String>(json['month']),
      paidOn: serializer.fromJson<String>(json['paidOn']),
      transactionId: serializer.fromJson<int?>(json['transactionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recurringId': serializer.toJson<int>(recurringId),
      'month': serializer.toJson<String>(month),
      'paidOn': serializer.toJson<String>(paidOn),
      'transactionId': serializer.toJson<int?>(transactionId),
    };
  }

  TrBillPayment copyWith({
    int? recurringId,
    String? month,
    String? paidOn,
    Value<int?> transactionId = const Value.absent(),
  }) => TrBillPayment(
    recurringId: recurringId ?? this.recurringId,
    month: month ?? this.month,
    paidOn: paidOn ?? this.paidOn,
    transactionId: transactionId.present
        ? transactionId.value
        : this.transactionId,
  );
  TrBillPayment copyWithCompanion(TrBillPaymentsCompanion data) {
    return TrBillPayment(
      recurringId: data.recurringId.present
          ? data.recurringId.value
          : this.recurringId,
      month: data.month.present ? data.month.value : this.month,
      paidOn: data.paidOn.present ? data.paidOn.value : this.paidOn,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrBillPayment(')
          ..write('recurringId: $recurringId, ')
          ..write('month: $month, ')
          ..write('paidOn: $paidOn, ')
          ..write('transactionId: $transactionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(recurringId, month, paidOn, transactionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrBillPayment &&
          other.recurringId == this.recurringId &&
          other.month == this.month &&
          other.paidOn == this.paidOn &&
          other.transactionId == this.transactionId);
}

class TrBillPaymentsCompanion extends UpdateCompanion<TrBillPayment> {
  final Value<int> recurringId;
  final Value<String> month;
  final Value<String> paidOn;
  final Value<int?> transactionId;
  final Value<int> rowid;
  const TrBillPaymentsCompanion({
    this.recurringId = const Value.absent(),
    this.month = const Value.absent(),
    this.paidOn = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrBillPaymentsCompanion.insert({
    required int recurringId,
    required String month,
    required String paidOn,
    this.transactionId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : recurringId = Value(recurringId),
       month = Value(month),
       paidOn = Value(paidOn);
  static Insertable<TrBillPayment> custom({
    Expression<int>? recurringId,
    Expression<String>? month,
    Expression<String>? paidOn,
    Expression<int>? transactionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recurringId != null) 'recurring_id': recurringId,
      if (month != null) 'month': month,
      if (paidOn != null) 'paid_on': paidOn,
      if (transactionId != null) 'transaction_id': transactionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrBillPaymentsCompanion copyWith({
    Value<int>? recurringId,
    Value<String>? month,
    Value<String>? paidOn,
    Value<int?>? transactionId,
    Value<int>? rowid,
  }) {
    return TrBillPaymentsCompanion(
      recurringId: recurringId ?? this.recurringId,
      month: month ?? this.month,
      paidOn: paidOn ?? this.paidOn,
      transactionId: transactionId ?? this.transactionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recurringId.present) {
      map['recurring_id'] = Variable<int>(recurringId.value);
    }
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (paidOn.present) {
      map['paid_on'] = Variable<String>(paidOn.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrBillPaymentsCompanion(')
          ..write('recurringId: $recurringId, ')
          ..write('month: $month, ')
          ..write('paidOn: $paidOn, ')
          ..write('transactionId: $transactionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$TreasuryDatabase extends GeneratedDatabase {
  _$TreasuryDatabase(QueryExecutor e) : super(e);
  $TreasuryDatabaseManager get managers => $TreasuryDatabaseManager(this);
  late final $TrCategoriesTable trCategories = $TrCategoriesTable(this);
  late final $TrMethodsTable trMethods = $TrMethodsTable(this);
  late final $TrTransactionsTable trTransactions = $TrTransactionsTable(this);
  late final $TrBudgetsTable trBudgets = $TrBudgetsTable(this);
  late final $TrGoalsTable trGoals = $TrGoalsTable(this);
  late final $TrRecurringTable trRecurring = $TrRecurringTable(this);
  late final $TrBillPaymentsTable trBillPayments = $TrBillPaymentsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    trCategories,
    trMethods,
    trTransactions,
    trBudgets,
    trGoals,
    trRecurring,
    trBillPayments,
  ];
}

typedef $$TrCategoriesTableCreateCompanionBuilder =
    TrCategoriesCompanion Function({
      Value<int> id,
      required String name,
      required String kind,
      Value<bool> archived,
    });
typedef $$TrCategoriesTableUpdateCompanionBuilder =
    TrCategoriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> kind,
      Value<bool> archived,
    });

final class $$TrCategoriesTableReferences
    extends BaseReferences<_$TreasuryDatabase, $TrCategoriesTable, TrCategory> {
  $$TrCategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TrTransactionsTable, List<TrTransaction>>
  _trTransactionsRefsTable(_$TreasuryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.trTransactions,
        aliasName: 'tr_categories__id__tr_transactions__category_id',
      );

  $$TrTransactionsTableProcessedTableManager get trTransactionsRefs {
    final manager = $$TrTransactionsTableTableManager(
      $_db,
      $_db.trTransactions,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trTransactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrBudgetsTable, List<TrBudget>>
  _trBudgetsRefsTable(_$TreasuryDatabase db) => MultiTypedResultKey.fromTable(
    db.trBudgets,
    aliasName: 'tr_categories__id__tr_budgets__category_id',
  );

  $$TrBudgetsTableProcessedTableManager get trBudgetsRefs {
    final manager = $$TrBudgetsTableTableManager(
      $_db,
      $_db.trBudgets,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trBudgetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrRecurringTable, List<TrRecurringData>>
  _trRecurringRefsTable(_$TreasuryDatabase db) => MultiTypedResultKey.fromTable(
    db.trRecurring,
    aliasName: 'tr_categories__id__tr_recurring__category_id',
  );

  $$TrRecurringTableProcessedTableManager get trRecurringRefs {
    final manager = $$TrRecurringTableTableManager(
      $_db,
      $_db.trRecurring,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trRecurringRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TrCategoriesTableFilterComposer
    extends Composer<_$TreasuryDatabase, $TrCategoriesTable> {
  $$TrCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> trTransactionsRefs(
    Expression<bool> Function($$TrTransactionsTableFilterComposer f) f,
  ) {
    final $$TrTransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trTransactions,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrTransactionsTableFilterComposer(
            $db: $db,
            $table: $db.trTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trBudgetsRefs(
    Expression<bool> Function($$TrBudgetsTableFilterComposer f) f,
  ) {
    final $$TrBudgetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trBudgets,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrBudgetsTableFilterComposer(
            $db: $db,
            $table: $db.trBudgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trRecurringRefs(
    Expression<bool> Function($$TrRecurringTableFilterComposer f) f,
  ) {
    final $$TrRecurringTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trRecurring,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrRecurringTableFilterComposer(
            $db: $db,
            $table: $db.trRecurring,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrCategoriesTableOrderingComposer
    extends Composer<_$TreasuryDatabase, $TrCategoriesTable> {
  $$TrCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrCategoriesTableAnnotationComposer
    extends Composer<_$TreasuryDatabase, $TrCategoriesTable> {
  $$TrCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  Expression<T> trTransactionsRefs<T extends Object>(
    Expression<T> Function($$TrTransactionsTableAnnotationComposer a) f,
  ) {
    final $$TrTransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trTransactions,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrTransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.trTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trBudgetsRefs<T extends Object>(
    Expression<T> Function($$TrBudgetsTableAnnotationComposer a) f,
  ) {
    final $$TrBudgetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trBudgets,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrBudgetsTableAnnotationComposer(
            $db: $db,
            $table: $db.trBudgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trRecurringRefs<T extends Object>(
    Expression<T> Function($$TrRecurringTableAnnotationComposer a) f,
  ) {
    final $$TrRecurringTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trRecurring,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrRecurringTableAnnotationComposer(
            $db: $db,
            $table: $db.trRecurring,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrCategoriesTableTableManager
    extends
        RootTableManager<
          _$TreasuryDatabase,
          $TrCategoriesTable,
          TrCategory,
          $$TrCategoriesTableFilterComposer,
          $$TrCategoriesTableOrderingComposer,
          $$TrCategoriesTableAnnotationComposer,
          $$TrCategoriesTableCreateCompanionBuilder,
          $$TrCategoriesTableUpdateCompanionBuilder,
          (TrCategory, $$TrCategoriesTableReferences),
          TrCategory,
          PrefetchHooks Function({
            bool trTransactionsRefs,
            bool trBudgetsRefs,
            bool trRecurringRefs,
          })
        > {
  $$TrCategoriesTableTableManager(
    _$TreasuryDatabase db,
    $TrCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<bool> archived = const Value.absent(),
              }) => TrCategoriesCompanion(
                id: id,
                name: name,
                kind: kind,
                archived: archived,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String kind,
                Value<bool> archived = const Value.absent(),
              }) => TrCategoriesCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                archived: archived,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TrCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                trTransactionsRefs = false,
                trBudgetsRefs = false,
                trRecurringRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (trTransactionsRefs) db.trTransactions,
                    if (trBudgetsRefs) db.trBudgets,
                    if (trRecurringRefs) db.trRecurring,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (trTransactionsRefs)
                        await $_getPrefetchedData<
                          TrCategory,
                          $TrCategoriesTable,
                          TrTransaction
                        >(
                          currentTable: table,
                          referencedTable: $$TrCategoriesTableReferences
                              ._trTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrCategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).trTransactionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (trBudgetsRefs)
                        await $_getPrefetchedData<
                          TrCategory,
                          $TrCategoriesTable,
                          TrBudget
                        >(
                          currentTable: table,
                          referencedTable: $$TrCategoriesTableReferences
                              ._trBudgetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrCategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).trBudgetsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (trRecurringRefs)
                        await $_getPrefetchedData<
                          TrCategory,
                          $TrCategoriesTable,
                          TrRecurringData
                        >(
                          currentTable: table,
                          referencedTable: $$TrCategoriesTableReferences
                              ._trRecurringRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrCategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).trRecurringRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TrCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$TreasuryDatabase,
      $TrCategoriesTable,
      TrCategory,
      $$TrCategoriesTableFilterComposer,
      $$TrCategoriesTableOrderingComposer,
      $$TrCategoriesTableAnnotationComposer,
      $$TrCategoriesTableCreateCompanionBuilder,
      $$TrCategoriesTableUpdateCompanionBuilder,
      (TrCategory, $$TrCategoriesTableReferences),
      TrCategory,
      PrefetchHooks Function({
        bool trTransactionsRefs,
        bool trBudgetsRefs,
        bool trRecurringRefs,
      })
    >;
typedef $$TrMethodsTableCreateCompanionBuilder =
    TrMethodsCompanion Function({
      Value<int> id,
      required String name,
      Value<bool> archived,
    });
typedef $$TrMethodsTableUpdateCompanionBuilder =
    TrMethodsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<bool> archived,
    });

final class $$TrMethodsTableReferences
    extends BaseReferences<_$TreasuryDatabase, $TrMethodsTable, TrMethod> {
  $$TrMethodsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TrTransactionsTable, List<TrTransaction>>
  _trTransactionsRefsTable(_$TreasuryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.trTransactions,
        aliasName: 'tr_methods__id__tr_transactions__method_id',
      );

  $$TrTransactionsTableProcessedTableManager get trTransactionsRefs {
    final manager = $$TrTransactionsTableTableManager(
      $_db,
      $_db.trTransactions,
    ).filter((f) => f.methodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trTransactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrRecurringTable, List<TrRecurringData>>
  _trRecurringRefsTable(_$TreasuryDatabase db) => MultiTypedResultKey.fromTable(
    db.trRecurring,
    aliasName: 'tr_methods__id__tr_recurring__method_id',
  );

  $$TrRecurringTableProcessedTableManager get trRecurringRefs {
    final manager = $$TrRecurringTableTableManager(
      $_db,
      $_db.trRecurring,
    ).filter((f) => f.methodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trRecurringRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TrMethodsTableFilterComposer
    extends Composer<_$TreasuryDatabase, $TrMethodsTable> {
  $$TrMethodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> trTransactionsRefs(
    Expression<bool> Function($$TrTransactionsTableFilterComposer f) f,
  ) {
    final $$TrTransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trTransactions,
      getReferencedColumn: (t) => t.methodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrTransactionsTableFilterComposer(
            $db: $db,
            $table: $db.trTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trRecurringRefs(
    Expression<bool> Function($$TrRecurringTableFilterComposer f) f,
  ) {
    final $$TrRecurringTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trRecurring,
      getReferencedColumn: (t) => t.methodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrRecurringTableFilterComposer(
            $db: $db,
            $table: $db.trRecurring,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrMethodsTableOrderingComposer
    extends Composer<_$TreasuryDatabase, $TrMethodsTable> {
  $$TrMethodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrMethodsTableAnnotationComposer
    extends Composer<_$TreasuryDatabase, $TrMethodsTable> {
  $$TrMethodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  Expression<T> trTransactionsRefs<T extends Object>(
    Expression<T> Function($$TrTransactionsTableAnnotationComposer a) f,
  ) {
    final $$TrTransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trTransactions,
      getReferencedColumn: (t) => t.methodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrTransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.trTransactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trRecurringRefs<T extends Object>(
    Expression<T> Function($$TrRecurringTableAnnotationComposer a) f,
  ) {
    final $$TrRecurringTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trRecurring,
      getReferencedColumn: (t) => t.methodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrRecurringTableAnnotationComposer(
            $db: $db,
            $table: $db.trRecurring,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrMethodsTableTableManager
    extends
        RootTableManager<
          _$TreasuryDatabase,
          $TrMethodsTable,
          TrMethod,
          $$TrMethodsTableFilterComposer,
          $$TrMethodsTableOrderingComposer,
          $$TrMethodsTableAnnotationComposer,
          $$TrMethodsTableCreateCompanionBuilder,
          $$TrMethodsTableUpdateCompanionBuilder,
          (TrMethod, $$TrMethodsTableReferences),
          TrMethod,
          PrefetchHooks Function({
            bool trTransactionsRefs,
            bool trRecurringRefs,
          })
        > {
  $$TrMethodsTableTableManager(_$TreasuryDatabase db, $TrMethodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrMethodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrMethodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrMethodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> archived = const Value.absent(),
              }) => TrMethodsCompanion(id: id, name: name, archived: archived),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<bool> archived = const Value.absent(),
              }) => TrMethodsCompanion.insert(
                id: id,
                name: name,
                archived: archived,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TrMethodsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({trTransactionsRefs = false, trRecurringRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (trTransactionsRefs) db.trTransactions,
                    if (trRecurringRefs) db.trRecurring,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (trTransactionsRefs)
                        await $_getPrefetchedData<
                          TrMethod,
                          $TrMethodsTable,
                          TrTransaction
                        >(
                          currentTable: table,
                          referencedTable: $$TrMethodsTableReferences
                              ._trTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrMethodsTableReferences(
                                db,
                                table,
                                p0,
                              ).trTransactionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.methodId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (trRecurringRefs)
                        await $_getPrefetchedData<
                          TrMethod,
                          $TrMethodsTable,
                          TrRecurringData
                        >(
                          currentTable: table,
                          referencedTable: $$TrMethodsTableReferences
                              ._trRecurringRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrMethodsTableReferences(
                                db,
                                table,
                                p0,
                              ).trRecurringRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.methodId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TrMethodsTableProcessedTableManager =
    ProcessedTableManager<
      _$TreasuryDatabase,
      $TrMethodsTable,
      TrMethod,
      $$TrMethodsTableFilterComposer,
      $$TrMethodsTableOrderingComposer,
      $$TrMethodsTableAnnotationComposer,
      $$TrMethodsTableCreateCompanionBuilder,
      $$TrMethodsTableUpdateCompanionBuilder,
      (TrMethod, $$TrMethodsTableReferences),
      TrMethod,
      PrefetchHooks Function({bool trTransactionsRefs, bool trRecurringRefs})
    >;
typedef $$TrTransactionsTableCreateCompanionBuilder =
    TrTransactionsCompanion Function({
      Value<int> id,
      required String kind,
      required int amount,
      required int categoryId,
      Value<int?> methodId,
      Value<String?> note,
      required String occurredOn,
      Value<String> source,
      Value<int?> recurringId,
      required String createdAt,
    });
typedef $$TrTransactionsTableUpdateCompanionBuilder =
    TrTransactionsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<int> amount,
      Value<int> categoryId,
      Value<int?> methodId,
      Value<String?> note,
      Value<String> occurredOn,
      Value<String> source,
      Value<int?> recurringId,
      Value<String> createdAt,
    });

final class $$TrTransactionsTableReferences
    extends
        BaseReferences<
          _$TreasuryDatabase,
          $TrTransactionsTable,
          TrTransaction
        > {
  $$TrTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TrCategoriesTable _categoryIdTable(_$TreasuryDatabase db) => db
      .trCategories
      .createAlias('tr_transactions__category_id__tr_categories__id');

  $$TrCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$TrCategoriesTableTableManager(
      $_db,
      $_db.trCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TrMethodsTable _methodIdTable(_$TreasuryDatabase db) =>
      db.trMethods.createAlias('tr_transactions__method_id__tr_methods__id');

  $$TrMethodsTableProcessedTableManager? get methodId {
    final $_column = $_itemColumn<int>('method_id');
    if ($_column == null) return null;
    final manager = $$TrMethodsTableTableManager(
      $_db,
      $_db.trMethods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_methodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrTransactionsTableFilterComposer
    extends Composer<_$TreasuryDatabase, $TrTransactionsTable> {
  $$TrTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recurringId => $composableBuilder(
    column: $table.recurringId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TrCategoriesTableFilterComposer get categoryId {
    final $$TrCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.trCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.trCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrMethodsTableFilterComposer get methodId {
    final $$TrMethodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.trMethods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrMethodsTableFilterComposer(
            $db: $db,
            $table: $db.trMethods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrTransactionsTableOrderingComposer
    extends Composer<_$TreasuryDatabase, $TrTransactionsTable> {
  $$TrTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurringId => $composableBuilder(
    column: $table.recurringId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TrCategoriesTableOrderingComposer get categoryId {
    final $$TrCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.trCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.trCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrMethodsTableOrderingComposer get methodId {
    final $$TrMethodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.trMethods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrMethodsTableOrderingComposer(
            $db: $db,
            $table: $db.trMethods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrTransactionsTableAnnotationComposer
    extends Composer<_$TreasuryDatabase, $TrTransactionsTable> {
  $$TrTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get recurringId => $composableBuilder(
    column: $table.recurringId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$TrCategoriesTableAnnotationComposer get categoryId {
    final $$TrCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.trCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.trCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrMethodsTableAnnotationComposer get methodId {
    final $$TrMethodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.trMethods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrMethodsTableAnnotationComposer(
            $db: $db,
            $table: $db.trMethods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrTransactionsTableTableManager
    extends
        RootTableManager<
          _$TreasuryDatabase,
          $TrTransactionsTable,
          TrTransaction,
          $$TrTransactionsTableFilterComposer,
          $$TrTransactionsTableOrderingComposer,
          $$TrTransactionsTableAnnotationComposer,
          $$TrTransactionsTableCreateCompanionBuilder,
          $$TrTransactionsTableUpdateCompanionBuilder,
          (TrTransaction, $$TrTransactionsTableReferences),
          TrTransaction,
          PrefetchHooks Function({bool categoryId, bool methodId})
        > {
  $$TrTransactionsTableTableManager(
    _$TreasuryDatabase db,
    $TrTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrTransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrTransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<int?> methodId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> occurredOn = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int?> recurringId = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => TrTransactionsCompanion(
                id: id,
                kind: kind,
                amount: amount,
                categoryId: categoryId,
                methodId: methodId,
                note: note,
                occurredOn: occurredOn,
                source: source,
                recurringId: recurringId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required int amount,
                required int categoryId,
                Value<int?> methodId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required String occurredOn,
                Value<String> source = const Value.absent(),
                Value<int?> recurringId = const Value.absent(),
                required String createdAt,
              }) => TrTransactionsCompanion.insert(
                id: id,
                kind: kind,
                amount: amount,
                categoryId: categoryId,
                methodId: methodId,
                note: note,
                occurredOn: occurredOn,
                source: source,
                recurringId: recurringId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TrTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false, methodId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (categoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoryId,
                                referencedTable: $$TrTransactionsTableReferences
                                    ._categoryIdTable(db),
                                referencedColumn:
                                    $$TrTransactionsTableReferences
                                        ._categoryIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (methodId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.methodId,
                                referencedTable: $$TrTransactionsTableReferences
                                    ._methodIdTable(db),
                                referencedColumn:
                                    $$TrTransactionsTableReferences
                                        ._methodIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TrTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$TreasuryDatabase,
      $TrTransactionsTable,
      TrTransaction,
      $$TrTransactionsTableFilterComposer,
      $$TrTransactionsTableOrderingComposer,
      $$TrTransactionsTableAnnotationComposer,
      $$TrTransactionsTableCreateCompanionBuilder,
      $$TrTransactionsTableUpdateCompanionBuilder,
      (TrTransaction, $$TrTransactionsTableReferences),
      TrTransaction,
      PrefetchHooks Function({bool categoryId, bool methodId})
    >;
typedef $$TrBudgetsTableCreateCompanionBuilder =
    TrBudgetsCompanion Function({
      Value<int> id,
      required int categoryId,
      required int limitAmount,
    });
typedef $$TrBudgetsTableUpdateCompanionBuilder =
    TrBudgetsCompanion Function({
      Value<int> id,
      Value<int> categoryId,
      Value<int> limitAmount,
    });

final class $$TrBudgetsTableReferences
    extends BaseReferences<_$TreasuryDatabase, $TrBudgetsTable, TrBudget> {
  $$TrBudgetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TrCategoriesTable _categoryIdTable(_$TreasuryDatabase db) =>
      db.trCategories.createAlias('tr_budgets__category_id__tr_categories__id');

  $$TrCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$TrCategoriesTableTableManager(
      $_db,
      $_db.trCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrBudgetsTableFilterComposer
    extends Composer<_$TreasuryDatabase, $TrBudgetsTable> {
  $$TrBudgetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => ColumnFilters(column),
  );

  $$TrCategoriesTableFilterComposer get categoryId {
    final $$TrCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.trCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.trCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrBudgetsTableOrderingComposer
    extends Composer<_$TreasuryDatabase, $TrBudgetsTable> {
  $$TrBudgetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => ColumnOrderings(column),
  );

  $$TrCategoriesTableOrderingComposer get categoryId {
    final $$TrCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.trCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.trCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrBudgetsTableAnnotationComposer
    extends Composer<_$TreasuryDatabase, $TrBudgetsTable> {
  $$TrBudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => column,
  );

  $$TrCategoriesTableAnnotationComposer get categoryId {
    final $$TrCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.trCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.trCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrBudgetsTableTableManager
    extends
        RootTableManager<
          _$TreasuryDatabase,
          $TrBudgetsTable,
          TrBudget,
          $$TrBudgetsTableFilterComposer,
          $$TrBudgetsTableOrderingComposer,
          $$TrBudgetsTableAnnotationComposer,
          $$TrBudgetsTableCreateCompanionBuilder,
          $$TrBudgetsTableUpdateCompanionBuilder,
          (TrBudget, $$TrBudgetsTableReferences),
          TrBudget,
          PrefetchHooks Function({bool categoryId})
        > {
  $$TrBudgetsTableTableManager(_$TreasuryDatabase db, $TrBudgetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrBudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrBudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrBudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<int> limitAmount = const Value.absent(),
              }) => TrBudgetsCompanion(
                id: id,
                categoryId: categoryId,
                limitAmount: limitAmount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int categoryId,
                required int limitAmount,
              }) => TrBudgetsCompanion.insert(
                id: id,
                categoryId: categoryId,
                limitAmount: limitAmount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TrBudgetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (categoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoryId,
                                referencedTable: $$TrBudgetsTableReferences
                                    ._categoryIdTable(db),
                                referencedColumn: $$TrBudgetsTableReferences
                                    ._categoryIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TrBudgetsTableProcessedTableManager =
    ProcessedTableManager<
      _$TreasuryDatabase,
      $TrBudgetsTable,
      TrBudget,
      $$TrBudgetsTableFilterComposer,
      $$TrBudgetsTableOrderingComposer,
      $$TrBudgetsTableAnnotationComposer,
      $$TrBudgetsTableCreateCompanionBuilder,
      $$TrBudgetsTableUpdateCompanionBuilder,
      (TrBudget, $$TrBudgetsTableReferences),
      TrBudget,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$TrGoalsTableCreateCompanionBuilder =
    TrGoalsCompanion Function({
      Value<int> id,
      required String name,
      required int targetAmount,
      Value<int> savedAmount,
      Value<bool> emergency,
      required String createdAt,
    });
typedef $$TrGoalsTableUpdateCompanionBuilder =
    TrGoalsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> targetAmount,
      Value<int> savedAmount,
      Value<bool> emergency,
      Value<String> createdAt,
    });

class $$TrGoalsTableFilterComposer
    extends Composer<_$TreasuryDatabase, $TrGoalsTable> {
  $$TrGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get emergency => $composableBuilder(
    column: $table.emergency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrGoalsTableOrderingComposer
    extends Composer<_$TreasuryDatabase, $TrGoalsTable> {
  $$TrGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get emergency => $composableBuilder(
    column: $table.emergency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrGoalsTableAnnotationComposer
    extends Composer<_$TreasuryDatabase, $TrGoalsTable> {
  $$TrGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get emergency =>
      $composableBuilder(column: $table.emergency, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TrGoalsTableTableManager
    extends
        RootTableManager<
          _$TreasuryDatabase,
          $TrGoalsTable,
          TrGoal,
          $$TrGoalsTableFilterComposer,
          $$TrGoalsTableOrderingComposer,
          $$TrGoalsTableAnnotationComposer,
          $$TrGoalsTableCreateCompanionBuilder,
          $$TrGoalsTableUpdateCompanionBuilder,
          (TrGoal, BaseReferences<_$TreasuryDatabase, $TrGoalsTable, TrGoal>),
          TrGoal,
          PrefetchHooks Function()
        > {
  $$TrGoalsTableTableManager(_$TreasuryDatabase db, $TrGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> targetAmount = const Value.absent(),
                Value<int> savedAmount = const Value.absent(),
                Value<bool> emergency = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => TrGoalsCompanion(
                id: id,
                name: name,
                targetAmount: targetAmount,
                savedAmount: savedAmount,
                emergency: emergency,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int targetAmount,
                Value<int> savedAmount = const Value.absent(),
                Value<bool> emergency = const Value.absent(),
                required String createdAt,
              }) => TrGoalsCompanion.insert(
                id: id,
                name: name,
                targetAmount: targetAmount,
                savedAmount: savedAmount,
                emergency: emergency,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$TreasuryDatabase,
      $TrGoalsTable,
      TrGoal,
      $$TrGoalsTableFilterComposer,
      $$TrGoalsTableOrderingComposer,
      $$TrGoalsTableAnnotationComposer,
      $$TrGoalsTableCreateCompanionBuilder,
      $$TrGoalsTableUpdateCompanionBuilder,
      (TrGoal, BaseReferences<_$TreasuryDatabase, $TrGoalsTable, TrGoal>),
      TrGoal,
      PrefetchHooks Function()
    >;
typedef $$TrRecurringTableCreateCompanionBuilder =
    TrRecurringCompanion Function({
      Value<int> id,
      required String name,
      required int amount,
      required int dayOfMonth,
      required int categoryId,
      Value<int?> methodId,
      Value<bool> active,
      Value<String> createdOn,
    });
typedef $$TrRecurringTableUpdateCompanionBuilder =
    TrRecurringCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> amount,
      Value<int> dayOfMonth,
      Value<int> categoryId,
      Value<int?> methodId,
      Value<bool> active,
      Value<String> createdOn,
    });

final class $$TrRecurringTableReferences
    extends
        BaseReferences<_$TreasuryDatabase, $TrRecurringTable, TrRecurringData> {
  $$TrRecurringTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TrCategoriesTable _categoryIdTable(_$TreasuryDatabase db) => db
      .trCategories
      .createAlias('tr_recurring__category_id__tr_categories__id');

  $$TrCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$TrCategoriesTableTableManager(
      $_db,
      $_db.trCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TrMethodsTable _methodIdTable(_$TreasuryDatabase db) =>
      db.trMethods.createAlias('tr_recurring__method_id__tr_methods__id');

  $$TrMethodsTableProcessedTableManager? get methodId {
    final $_column = $_itemColumn<int>('method_id');
    if ($_column == null) return null;
    final manager = $$TrMethodsTableTableManager(
      $_db,
      $_db.trMethods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_methodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TrBillPaymentsTable, List<TrBillPayment>>
  _trBillPaymentsRefsTable(_$TreasuryDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.trBillPayments,
        aliasName: 'tr_recurring__id__tr_bill_payments__recurring_id',
      );

  $$TrBillPaymentsTableProcessedTableManager get trBillPaymentsRefs {
    final manager = $$TrBillPaymentsTableTableManager(
      $_db,
      $_db.trBillPayments,
    ).filter((f) => f.recurringId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_trBillPaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TrRecurringTableFilterComposer
    extends Composer<_$TreasuryDatabase, $TrRecurringTable> {
  $$TrRecurringTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdOn => $composableBuilder(
    column: $table.createdOn,
    builder: (column) => ColumnFilters(column),
  );

  $$TrCategoriesTableFilterComposer get categoryId {
    final $$TrCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.trCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.trCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrMethodsTableFilterComposer get methodId {
    final $$TrMethodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.trMethods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrMethodsTableFilterComposer(
            $db: $db,
            $table: $db.trMethods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> trBillPaymentsRefs(
    Expression<bool> Function($$TrBillPaymentsTableFilterComposer f) f,
  ) {
    final $$TrBillPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trBillPayments,
      getReferencedColumn: (t) => t.recurringId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrBillPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.trBillPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrRecurringTableOrderingComposer
    extends Composer<_$TreasuryDatabase, $TrRecurringTable> {
  $$TrRecurringTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdOn => $composableBuilder(
    column: $table.createdOn,
    builder: (column) => ColumnOrderings(column),
  );

  $$TrCategoriesTableOrderingComposer get categoryId {
    final $$TrCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.trCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.trCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrMethodsTableOrderingComposer get methodId {
    final $$TrMethodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.trMethods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrMethodsTableOrderingComposer(
            $db: $db,
            $table: $db.trMethods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrRecurringTableAnnotationComposer
    extends Composer<_$TreasuryDatabase, $TrRecurringTable> {
  $$TrRecurringTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get createdOn =>
      $composableBuilder(column: $table.createdOn, builder: (column) => column);

  $$TrCategoriesTableAnnotationComposer get categoryId {
    final $$TrCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.trCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.trCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TrMethodsTableAnnotationComposer get methodId {
    final $$TrMethodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.trMethods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrMethodsTableAnnotationComposer(
            $db: $db,
            $table: $db.trMethods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> trBillPaymentsRefs<T extends Object>(
    Expression<T> Function($$TrBillPaymentsTableAnnotationComposer a) f,
  ) {
    final $$TrBillPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trBillPayments,
      getReferencedColumn: (t) => t.recurringId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrBillPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.trBillPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TrRecurringTableTableManager
    extends
        RootTableManager<
          _$TreasuryDatabase,
          $TrRecurringTable,
          TrRecurringData,
          $$TrRecurringTableFilterComposer,
          $$TrRecurringTableOrderingComposer,
          $$TrRecurringTableAnnotationComposer,
          $$TrRecurringTableCreateCompanionBuilder,
          $$TrRecurringTableUpdateCompanionBuilder,
          (TrRecurringData, $$TrRecurringTableReferences),
          TrRecurringData,
          PrefetchHooks Function({
            bool categoryId,
            bool methodId,
            bool trBillPaymentsRefs,
          })
        > {
  $$TrRecurringTableTableManager(_$TreasuryDatabase db, $TrRecurringTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrRecurringTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrRecurringTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrRecurringTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> dayOfMonth = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<int?> methodId = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String> createdOn = const Value.absent(),
              }) => TrRecurringCompanion(
                id: id,
                name: name,
                amount: amount,
                dayOfMonth: dayOfMonth,
                categoryId: categoryId,
                methodId: methodId,
                active: active,
                createdOn: createdOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int amount,
                required int dayOfMonth,
                required int categoryId,
                Value<int?> methodId = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String> createdOn = const Value.absent(),
              }) => TrRecurringCompanion.insert(
                id: id,
                name: name,
                amount: amount,
                dayOfMonth: dayOfMonth,
                categoryId: categoryId,
                methodId: methodId,
                active: active,
                createdOn: createdOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TrRecurringTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                methodId = false,
                trBillPaymentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (trBillPaymentsRefs) db.trBillPayments,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable:
                                        $$TrRecurringTableReferences
                                            ._categoryIdTable(db),
                                    referencedColumn:
                                        $$TrRecurringTableReferences
                                            ._categoryIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (methodId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.methodId,
                                    referencedTable:
                                        $$TrRecurringTableReferences
                                            ._methodIdTable(db),
                                    referencedColumn:
                                        $$TrRecurringTableReferences
                                            ._methodIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (trBillPaymentsRefs)
                        await $_getPrefetchedData<
                          TrRecurringData,
                          $TrRecurringTable,
                          TrBillPayment
                        >(
                          currentTable: table,
                          referencedTable: $$TrRecurringTableReferences
                              ._trBillPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrRecurringTableReferences(
                                db,
                                table,
                                p0,
                              ).trBillPaymentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.recurringId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TrRecurringTableProcessedTableManager =
    ProcessedTableManager<
      _$TreasuryDatabase,
      $TrRecurringTable,
      TrRecurringData,
      $$TrRecurringTableFilterComposer,
      $$TrRecurringTableOrderingComposer,
      $$TrRecurringTableAnnotationComposer,
      $$TrRecurringTableCreateCompanionBuilder,
      $$TrRecurringTableUpdateCompanionBuilder,
      (TrRecurringData, $$TrRecurringTableReferences),
      TrRecurringData,
      PrefetchHooks Function({
        bool categoryId,
        bool methodId,
        bool trBillPaymentsRefs,
      })
    >;
typedef $$TrBillPaymentsTableCreateCompanionBuilder =
    TrBillPaymentsCompanion Function({
      required int recurringId,
      required String month,
      required String paidOn,
      Value<int?> transactionId,
      Value<int> rowid,
    });
typedef $$TrBillPaymentsTableUpdateCompanionBuilder =
    TrBillPaymentsCompanion Function({
      Value<int> recurringId,
      Value<String> month,
      Value<String> paidOn,
      Value<int?> transactionId,
      Value<int> rowid,
    });

final class $$TrBillPaymentsTableReferences
    extends
        BaseReferences<
          _$TreasuryDatabase,
          $TrBillPaymentsTable,
          TrBillPayment
        > {
  $$TrBillPaymentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TrRecurringTable _recurringIdTable(_$TreasuryDatabase db) => db
      .trRecurring
      .createAlias('tr_bill_payments__recurring_id__tr_recurring__id');

  $$TrRecurringTableProcessedTableManager get recurringId {
    final $_column = $_itemColumn<int>('recurring_id')!;

    final manager = $$TrRecurringTableTableManager(
      $_db,
      $_db.trRecurring,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recurringIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrBillPaymentsTableFilterComposer
    extends Composer<_$TreasuryDatabase, $TrBillPaymentsTable> {
  $$TrBillPaymentsTableFilterComposer({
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

  ColumnFilters<String> get paidOn => $composableBuilder(
    column: $table.paidOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  $$TrRecurringTableFilterComposer get recurringId {
    final $$TrRecurringTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurringId,
      referencedTable: $db.trRecurring,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrRecurringTableFilterComposer(
            $db: $db,
            $table: $db.trRecurring,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrBillPaymentsTableOrderingComposer
    extends Composer<_$TreasuryDatabase, $TrBillPaymentsTable> {
  $$TrBillPaymentsTableOrderingComposer({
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

  ColumnOrderings<String> get paidOn => $composableBuilder(
    column: $table.paidOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  $$TrRecurringTableOrderingComposer get recurringId {
    final $$TrRecurringTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurringId,
      referencedTable: $db.trRecurring,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrRecurringTableOrderingComposer(
            $db: $db,
            $table: $db.trRecurring,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrBillPaymentsTableAnnotationComposer
    extends Composer<_$TreasuryDatabase, $TrBillPaymentsTable> {
  $$TrBillPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<String> get paidOn =>
      $composableBuilder(column: $table.paidOn, builder: (column) => column);

  GeneratedColumn<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  $$TrRecurringTableAnnotationComposer get recurringId {
    final $$TrRecurringTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurringId,
      referencedTable: $db.trRecurring,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrRecurringTableAnnotationComposer(
            $db: $db,
            $table: $db.trRecurring,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrBillPaymentsTableTableManager
    extends
        RootTableManager<
          _$TreasuryDatabase,
          $TrBillPaymentsTable,
          TrBillPayment,
          $$TrBillPaymentsTableFilterComposer,
          $$TrBillPaymentsTableOrderingComposer,
          $$TrBillPaymentsTableAnnotationComposer,
          $$TrBillPaymentsTableCreateCompanionBuilder,
          $$TrBillPaymentsTableUpdateCompanionBuilder,
          (TrBillPayment, $$TrBillPaymentsTableReferences),
          TrBillPayment,
          PrefetchHooks Function({bool recurringId})
        > {
  $$TrBillPaymentsTableTableManager(
    _$TreasuryDatabase db,
    $TrBillPaymentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrBillPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrBillPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrBillPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> recurringId = const Value.absent(),
                Value<String> month = const Value.absent(),
                Value<String> paidOn = const Value.absent(),
                Value<int?> transactionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrBillPaymentsCompanion(
                recurringId: recurringId,
                month: month,
                paidOn: paidOn,
                transactionId: transactionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int recurringId,
                required String month,
                required String paidOn,
                Value<int?> transactionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrBillPaymentsCompanion.insert(
                recurringId: recurringId,
                month: month,
                paidOn: paidOn,
                transactionId: transactionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TrBillPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recurringId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (recurringId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.recurringId,
                                referencedTable: $$TrBillPaymentsTableReferences
                                    ._recurringIdTable(db),
                                referencedColumn:
                                    $$TrBillPaymentsTableReferences
                                        ._recurringIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TrBillPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$TreasuryDatabase,
      $TrBillPaymentsTable,
      TrBillPayment,
      $$TrBillPaymentsTableFilterComposer,
      $$TrBillPaymentsTableOrderingComposer,
      $$TrBillPaymentsTableAnnotationComposer,
      $$TrBillPaymentsTableCreateCompanionBuilder,
      $$TrBillPaymentsTableUpdateCompanionBuilder,
      (TrBillPayment, $$TrBillPaymentsTableReferences),
      TrBillPayment,
      PrefetchHooks Function({bool recurringId})
    >;

class $TreasuryDatabaseManager {
  final _$TreasuryDatabase _db;
  $TreasuryDatabaseManager(this._db);
  $$TrCategoriesTableTableManager get trCategories =>
      $$TrCategoriesTableTableManager(_db, _db.trCategories);
  $$TrMethodsTableTableManager get trMethods =>
      $$TrMethodsTableTableManager(_db, _db.trMethods);
  $$TrTransactionsTableTableManager get trTransactions =>
      $$TrTransactionsTableTableManager(_db, _db.trTransactions);
  $$TrBudgetsTableTableManager get trBudgets =>
      $$TrBudgetsTableTableManager(_db, _db.trBudgets);
  $$TrGoalsTableTableManager get trGoals =>
      $$TrGoalsTableTableManager(_db, _db.trGoals);
  $$TrRecurringTableTableManager get trRecurring =>
      $$TrRecurringTableTableManager(_db, _db.trRecurring);
  $$TrBillPaymentsTableTableManager get trBillPayments =>
      $$TrBillPaymentsTableTableManager(_db, _db.trBillPayments);
}
