// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalMetaTable extends LocalMeta
    with TableInfo<$LocalMetaTable, LocalMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  LocalMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $LocalMetaTable createAlias(String alias) {
    return $LocalMetaTable(attachedDatabase, alias);
  }
}

class LocalMetaData extends DataClass implements Insertable<LocalMetaData> {
  final String key;
  final String value;
  const LocalMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  LocalMetaCompanion toCompanion(bool nullToAbsent) {
    return LocalMetaCompanion(key: Value(key), value: Value(value));
  }

  factory LocalMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  LocalMetaData copyWith({String? key, String? value}) =>
      LocalMetaData(key: key ?? this.key, value: value ?? this.value);
  LocalMetaData copyWithCompanion(LocalMetaCompanion data) {
    return LocalMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class LocalMetaCompanion extends UpdateCompanion<LocalMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const LocalMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<LocalMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return LocalMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CacheStateTable extends CacheState
    with TableInfo<$CacheStateTable, CacheStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CacheStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _projectedAtMeta = const VerificationMeta(
    'projectedAt',
  );
  @override
  late final GeneratedColumn<String> projectedAt = GeneratedColumn<String>(
    'projected_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rulesVersionMeta = const VerificationMeta(
    'rulesVersion',
  );
  @override
  late final GeneratedColumn<int> rulesVersion = GeneratedColumn<int>(
    'rules_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rulesJsonMeta = const VerificationMeta(
    'rulesJson',
  );
  @override
  late final GeneratedColumn<String> rulesJson = GeneratedColumn<String>(
    'rules_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acknowledgedLevelMeta = const VerificationMeta(
    'acknowledgedLevel',
  );
  @override
  late final GeneratedColumn<int> acknowledgedLevel = GeneratedColumn<int>(
    'acknowledged_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendingLevelUpJsonMeta =
      const VerificationMeta('pendingLevelUpJson');
  @override
  late final GeneratedColumn<String> pendingLevelUpJson =
      GeneratedColumn<String>(
        'pending_level_up_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerUserId,
    displayName,
    projectedAt,
    syncedAt,
    rulesVersion,
    rulesJson,
    acknowledgedLevel,
    pendingLevelUpJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cache_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<CacheStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('projected_at')) {
      context.handle(
        _projectedAtMeta,
        projectedAt.isAcceptableOrUnknown(
          data['projected_at']!,
          _projectedAtMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    if (data.containsKey('rules_version')) {
      context.handle(
        _rulesVersionMeta,
        rulesVersion.isAcceptableOrUnknown(
          data['rules_version']!,
          _rulesVersionMeta,
        ),
      );
    }
    if (data.containsKey('rules_json')) {
      context.handle(
        _rulesJsonMeta,
        rulesJson.isAcceptableOrUnknown(data['rules_json']!, _rulesJsonMeta),
      );
    }
    if (data.containsKey('acknowledged_level')) {
      context.handle(
        _acknowledgedLevelMeta,
        acknowledgedLevel.isAcceptableOrUnknown(
          data['acknowledged_level']!,
          _acknowledgedLevelMeta,
        ),
      );
    }
    if (data.containsKey('pending_level_up_json')) {
      context.handle(
        _pendingLevelUpJsonMeta,
        pendingLevelUpJson.isAcceptableOrUnknown(
          data['pending_level_up_json']!,
          _pendingLevelUpJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CacheStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CacheStateData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      projectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}projected_at'],
      ),
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_at'],
      )!,
      rulesVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rules_version'],
      ),
      rulesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rules_json'],
      ),
      acknowledgedLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}acknowledged_level'],
      ),
      pendingLevelUpJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pending_level_up_json'],
      ),
    );
  }

  @override
  $CacheStateTable createAlias(String alias) {
    return $CacheStateTable(attachedDatabase, alias);
  }
}

class CacheStateData extends DataClass implements Insertable<CacheStateData> {
  final int id;
  final String ownerUserId;
  final String? displayName;
  final String? projectedAt;
  final String syncedAt;
  final int? rulesVersion;

  /// The rules JSON at `rulesVersion` (never "latest"), so weights always match the numbers.
  final String? rulesJson;

  /// Highest character level the user has seen celebrated; null until the first sync, so the very
  /// first import never pops a level-up.
  final int? acknowledgedLevel;
  final String? pendingLevelUpJson;
  const CacheStateData({
    required this.id,
    required this.ownerUserId,
    this.displayName,
    this.projectedAt,
    required this.syncedAt,
    this.rulesVersion,
    this.rulesJson,
    this.acknowledgedLevel,
    this.pendingLevelUpJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || projectedAt != null) {
      map['projected_at'] = Variable<String>(projectedAt);
    }
    map['synced_at'] = Variable<String>(syncedAt);
    if (!nullToAbsent || rulesVersion != null) {
      map['rules_version'] = Variable<int>(rulesVersion);
    }
    if (!nullToAbsent || rulesJson != null) {
      map['rules_json'] = Variable<String>(rulesJson);
    }
    if (!nullToAbsent || acknowledgedLevel != null) {
      map['acknowledged_level'] = Variable<int>(acknowledgedLevel);
    }
    if (!nullToAbsent || pendingLevelUpJson != null) {
      map['pending_level_up_json'] = Variable<String>(pendingLevelUpJson);
    }
    return map;
  }

  CacheStateCompanion toCompanion(bool nullToAbsent) {
    return CacheStateCompanion(
      id: Value(id),
      ownerUserId: Value(ownerUserId),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      projectedAt: projectedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(projectedAt),
      syncedAt: Value(syncedAt),
      rulesVersion: rulesVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(rulesVersion),
      rulesJson: rulesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(rulesJson),
      acknowledgedLevel: acknowledgedLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(acknowledgedLevel),
      pendingLevelUpJson: pendingLevelUpJson == null && nullToAbsent
          ? const Value.absent()
          : Value(pendingLevelUpJson),
    );
  }

  factory CacheStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CacheStateData(
      id: serializer.fromJson<int>(json['id']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      projectedAt: serializer.fromJson<String?>(json['projectedAt']),
      syncedAt: serializer.fromJson<String>(json['syncedAt']),
      rulesVersion: serializer.fromJson<int?>(json['rulesVersion']),
      rulesJson: serializer.fromJson<String?>(json['rulesJson']),
      acknowledgedLevel: serializer.fromJson<int?>(json['acknowledgedLevel']),
      pendingLevelUpJson: serializer.fromJson<String?>(
        json['pendingLevelUpJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'displayName': serializer.toJson<String?>(displayName),
      'projectedAt': serializer.toJson<String?>(projectedAt),
      'syncedAt': serializer.toJson<String>(syncedAt),
      'rulesVersion': serializer.toJson<int?>(rulesVersion),
      'rulesJson': serializer.toJson<String?>(rulesJson),
      'acknowledgedLevel': serializer.toJson<int?>(acknowledgedLevel),
      'pendingLevelUpJson': serializer.toJson<String?>(pendingLevelUpJson),
    };
  }

  CacheStateData copyWith({
    int? id,
    String? ownerUserId,
    Value<String?> displayName = const Value.absent(),
    Value<String?> projectedAt = const Value.absent(),
    String? syncedAt,
    Value<int?> rulesVersion = const Value.absent(),
    Value<String?> rulesJson = const Value.absent(),
    Value<int?> acknowledgedLevel = const Value.absent(),
    Value<String?> pendingLevelUpJson = const Value.absent(),
  }) => CacheStateData(
    id: id ?? this.id,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    displayName: displayName.present ? displayName.value : this.displayName,
    projectedAt: projectedAt.present ? projectedAt.value : this.projectedAt,
    syncedAt: syncedAt ?? this.syncedAt,
    rulesVersion: rulesVersion.present ? rulesVersion.value : this.rulesVersion,
    rulesJson: rulesJson.present ? rulesJson.value : this.rulesJson,
    acknowledgedLevel: acknowledgedLevel.present
        ? acknowledgedLevel.value
        : this.acknowledgedLevel,
    pendingLevelUpJson: pendingLevelUpJson.present
        ? pendingLevelUpJson.value
        : this.pendingLevelUpJson,
  );
  CacheStateData copyWithCompanion(CacheStateCompanion data) {
    return CacheStateData(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      projectedAt: data.projectedAt.present
          ? data.projectedAt.value
          : this.projectedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      rulesVersion: data.rulesVersion.present
          ? data.rulesVersion.value
          : this.rulesVersion,
      rulesJson: data.rulesJson.present ? data.rulesJson.value : this.rulesJson,
      acknowledgedLevel: data.acknowledgedLevel.present
          ? data.acknowledgedLevel.value
          : this.acknowledgedLevel,
      pendingLevelUpJson: data.pendingLevelUpJson.present
          ? data.pendingLevelUpJson.value
          : this.pendingLevelUpJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CacheStateData(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('displayName: $displayName, ')
          ..write('projectedAt: $projectedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rulesVersion: $rulesVersion, ')
          ..write('rulesJson: $rulesJson, ')
          ..write('acknowledgedLevel: $acknowledgedLevel, ')
          ..write('pendingLevelUpJson: $pendingLevelUpJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerUserId,
    displayName,
    projectedAt,
    syncedAt,
    rulesVersion,
    rulesJson,
    acknowledgedLevel,
    pendingLevelUpJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CacheStateData &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.displayName == this.displayName &&
          other.projectedAt == this.projectedAt &&
          other.syncedAt == this.syncedAt &&
          other.rulesVersion == this.rulesVersion &&
          other.rulesJson == this.rulesJson &&
          other.acknowledgedLevel == this.acknowledgedLevel &&
          other.pendingLevelUpJson == this.pendingLevelUpJson);
}

class CacheStateCompanion extends UpdateCompanion<CacheStateData> {
  final Value<int> id;
  final Value<String> ownerUserId;
  final Value<String?> displayName;
  final Value<String?> projectedAt;
  final Value<String> syncedAt;
  final Value<int?> rulesVersion;
  final Value<String?> rulesJson;
  final Value<int?> acknowledgedLevel;
  final Value<String?> pendingLevelUpJson;
  const CacheStateCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.projectedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rulesVersion = const Value.absent(),
    this.rulesJson = const Value.absent(),
    this.acknowledgedLevel = const Value.absent(),
    this.pendingLevelUpJson = const Value.absent(),
  });
  CacheStateCompanion.insert({
    this.id = const Value.absent(),
    required String ownerUserId,
    this.displayName = const Value.absent(),
    this.projectedAt = const Value.absent(),
    required String syncedAt,
    this.rulesVersion = const Value.absent(),
    this.rulesJson = const Value.absent(),
    this.acknowledgedLevel = const Value.absent(),
    this.pendingLevelUpJson = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId),
       syncedAt = Value(syncedAt);
  static Insertable<CacheStateData> custom({
    Expression<int>? id,
    Expression<String>? ownerUserId,
    Expression<String>? displayName,
    Expression<String>? projectedAt,
    Expression<String>? syncedAt,
    Expression<int>? rulesVersion,
    Expression<String>? rulesJson,
    Expression<int>? acknowledgedLevel,
    Expression<String>? pendingLevelUpJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (displayName != null) 'display_name': displayName,
      if (projectedAt != null) 'projected_at': projectedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rulesVersion != null) 'rules_version': rulesVersion,
      if (rulesJson != null) 'rules_json': rulesJson,
      if (acknowledgedLevel != null) 'acknowledged_level': acknowledgedLevel,
      if (pendingLevelUpJson != null)
        'pending_level_up_json': pendingLevelUpJson,
    });
  }

  CacheStateCompanion copyWith({
    Value<int>? id,
    Value<String>? ownerUserId,
    Value<String?>? displayName,
    Value<String?>? projectedAt,
    Value<String>? syncedAt,
    Value<int?>? rulesVersion,
    Value<String?>? rulesJson,
    Value<int?>? acknowledgedLevel,
    Value<String?>? pendingLevelUpJson,
  }) {
    return CacheStateCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      displayName: displayName ?? this.displayName,
      projectedAt: projectedAt ?? this.projectedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rulesVersion: rulesVersion ?? this.rulesVersion,
      rulesJson: rulesJson ?? this.rulesJson,
      acknowledgedLevel: acknowledgedLevel ?? this.acknowledgedLevel,
      pendingLevelUpJson: pendingLevelUpJson ?? this.pendingLevelUpJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (projectedAt.present) {
      map['projected_at'] = Variable<String>(projectedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rulesVersion.present) {
      map['rules_version'] = Variable<int>(rulesVersion.value);
    }
    if (rulesJson.present) {
      map['rules_json'] = Variable<String>(rulesJson.value);
    }
    if (acknowledgedLevel.present) {
      map['acknowledged_level'] = Variable<int>(acknowledgedLevel.value);
    }
    if (pendingLevelUpJson.present) {
      map['pending_level_up_json'] = Variable<String>(pendingLevelUpJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CacheStateCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('displayName: $displayName, ')
          ..write('projectedAt: $projectedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rulesVersion: $rulesVersion, ')
          ..write('rulesJson: $rulesJson, ')
          ..write('acknowledgedLevel: $acknowledgedLevel, ')
          ..write('pendingLevelUpJson: $pendingLevelUpJson')
          ..write(')'))
        .toString();
  }
}

class $CachedCharacterTable extends CachedCharacter
    with TableInfo<$CachedCharacterTable, CachedCharacterData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCharacterTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalXpMeta = const VerificationMeta(
    'totalXp',
  );
  @override
  late final GeneratedColumn<double> totalXp = GeneratedColumn<double>(
    'total_xp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelFloorXpMeta = const VerificationMeta(
    'levelFloorXp',
  );
  @override
  late final GeneratedColumn<double> levelFloorXp = GeneratedColumn<double>(
    'level_floor_xp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextLevelXpMeta = const VerificationMeta(
    'nextLevelXp',
  );
  @override
  late final GeneratedColumn<double> nextLevelXp = GeneratedColumn<double>(
    'next_level_xp',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restedPoolMeta = const VerificationMeta(
    'restedPool',
  );
  @override
  late final GeneratedColumn<double> restedPool = GeneratedColumn<double>(
    'rested_pool',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskXpTodayMeta = const VerificationMeta(
    'taskXpToday',
  );
  @override
  late final GeneratedColumn<double> taskXpToday = GeneratedColumn<double>(
    'task_xp_today',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    totalXp,
    level,
    levelFloorXp,
    nextLevelXp,
    restedPool,
    taskXpToday,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_character';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedCharacterData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('total_xp')) {
      context.handle(
        _totalXpMeta,
        totalXp.isAcceptableOrUnknown(data['total_xp']!, _totalXpMeta),
      );
    } else if (isInserting) {
      context.missing(_totalXpMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('level_floor_xp')) {
      context.handle(
        _levelFloorXpMeta,
        levelFloorXp.isAcceptableOrUnknown(
          data['level_floor_xp']!,
          _levelFloorXpMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_levelFloorXpMeta);
    }
    if (data.containsKey('next_level_xp')) {
      context.handle(
        _nextLevelXpMeta,
        nextLevelXp.isAcceptableOrUnknown(
          data['next_level_xp']!,
          _nextLevelXpMeta,
        ),
      );
    }
    if (data.containsKey('rested_pool')) {
      context.handle(
        _restedPoolMeta,
        restedPool.isAcceptableOrUnknown(data['rested_pool']!, _restedPoolMeta),
      );
    } else if (isInserting) {
      context.missing(_restedPoolMeta);
    }
    if (data.containsKey('task_xp_today')) {
      context.handle(
        _taskXpTodayMeta,
        taskXpToday.isAcceptableOrUnknown(
          data['task_xp_today']!,
          _taskXpTodayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_taskXpTodayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedCharacterData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedCharacterData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      totalXp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_xp'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      levelFloorXp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}level_floor_xp'],
      )!,
      nextLevelXp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}next_level_xp'],
      ),
      restedPool: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rested_pool'],
      )!,
      taskXpToday: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}task_xp_today'],
      )!,
    );
  }

  @override
  $CachedCharacterTable createAlias(String alias) {
    return $CachedCharacterTable(attachedDatabase, alias);
  }
}

class CachedCharacterData extends DataClass
    implements Insertable<CachedCharacterData> {
  final int id;
  final double totalXp;
  final int level;
  final double levelFloorXp;
  final double? nextLevelXp;
  final double restedPool;
  final double taskXpToday;
  const CachedCharacterData({
    required this.id,
    required this.totalXp,
    required this.level,
    required this.levelFloorXp,
    this.nextLevelXp,
    required this.restedPool,
    required this.taskXpToday,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['total_xp'] = Variable<double>(totalXp);
    map['level'] = Variable<int>(level);
    map['level_floor_xp'] = Variable<double>(levelFloorXp);
    if (!nullToAbsent || nextLevelXp != null) {
      map['next_level_xp'] = Variable<double>(nextLevelXp);
    }
    map['rested_pool'] = Variable<double>(restedPool);
    map['task_xp_today'] = Variable<double>(taskXpToday);
    return map;
  }

  CachedCharacterCompanion toCompanion(bool nullToAbsent) {
    return CachedCharacterCompanion(
      id: Value(id),
      totalXp: Value(totalXp),
      level: Value(level),
      levelFloorXp: Value(levelFloorXp),
      nextLevelXp: nextLevelXp == null && nullToAbsent
          ? const Value.absent()
          : Value(nextLevelXp),
      restedPool: Value(restedPool),
      taskXpToday: Value(taskXpToday),
    );
  }

  factory CachedCharacterData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedCharacterData(
      id: serializer.fromJson<int>(json['id']),
      totalXp: serializer.fromJson<double>(json['totalXp']),
      level: serializer.fromJson<int>(json['level']),
      levelFloorXp: serializer.fromJson<double>(json['levelFloorXp']),
      nextLevelXp: serializer.fromJson<double?>(json['nextLevelXp']),
      restedPool: serializer.fromJson<double>(json['restedPool']),
      taskXpToday: serializer.fromJson<double>(json['taskXpToday']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'totalXp': serializer.toJson<double>(totalXp),
      'level': serializer.toJson<int>(level),
      'levelFloorXp': serializer.toJson<double>(levelFloorXp),
      'nextLevelXp': serializer.toJson<double?>(nextLevelXp),
      'restedPool': serializer.toJson<double>(restedPool),
      'taskXpToday': serializer.toJson<double>(taskXpToday),
    };
  }

  CachedCharacterData copyWith({
    int? id,
    double? totalXp,
    int? level,
    double? levelFloorXp,
    Value<double?> nextLevelXp = const Value.absent(),
    double? restedPool,
    double? taskXpToday,
  }) => CachedCharacterData(
    id: id ?? this.id,
    totalXp: totalXp ?? this.totalXp,
    level: level ?? this.level,
    levelFloorXp: levelFloorXp ?? this.levelFloorXp,
    nextLevelXp: nextLevelXp.present ? nextLevelXp.value : this.nextLevelXp,
    restedPool: restedPool ?? this.restedPool,
    taskXpToday: taskXpToday ?? this.taskXpToday,
  );
  CachedCharacterData copyWithCompanion(CachedCharacterCompanion data) {
    return CachedCharacterData(
      id: data.id.present ? data.id.value : this.id,
      totalXp: data.totalXp.present ? data.totalXp.value : this.totalXp,
      level: data.level.present ? data.level.value : this.level,
      levelFloorXp: data.levelFloorXp.present
          ? data.levelFloorXp.value
          : this.levelFloorXp,
      nextLevelXp: data.nextLevelXp.present
          ? data.nextLevelXp.value
          : this.nextLevelXp,
      restedPool: data.restedPool.present
          ? data.restedPool.value
          : this.restedPool,
      taskXpToday: data.taskXpToday.present
          ? data.taskXpToday.value
          : this.taskXpToday,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedCharacterData(')
          ..write('id: $id, ')
          ..write('totalXp: $totalXp, ')
          ..write('level: $level, ')
          ..write('levelFloorXp: $levelFloorXp, ')
          ..write('nextLevelXp: $nextLevelXp, ')
          ..write('restedPool: $restedPool, ')
          ..write('taskXpToday: $taskXpToday')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    totalXp,
    level,
    levelFloorXp,
    nextLevelXp,
    restedPool,
    taskXpToday,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedCharacterData &&
          other.id == this.id &&
          other.totalXp == this.totalXp &&
          other.level == this.level &&
          other.levelFloorXp == this.levelFloorXp &&
          other.nextLevelXp == this.nextLevelXp &&
          other.restedPool == this.restedPool &&
          other.taskXpToday == this.taskXpToday);
}

class CachedCharacterCompanion extends UpdateCompanion<CachedCharacterData> {
  final Value<int> id;
  final Value<double> totalXp;
  final Value<int> level;
  final Value<double> levelFloorXp;
  final Value<double?> nextLevelXp;
  final Value<double> restedPool;
  final Value<double> taskXpToday;
  const CachedCharacterCompanion({
    this.id = const Value.absent(),
    this.totalXp = const Value.absent(),
    this.level = const Value.absent(),
    this.levelFloorXp = const Value.absent(),
    this.nextLevelXp = const Value.absent(),
    this.restedPool = const Value.absent(),
    this.taskXpToday = const Value.absent(),
  });
  CachedCharacterCompanion.insert({
    this.id = const Value.absent(),
    required double totalXp,
    required int level,
    required double levelFloorXp,
    this.nextLevelXp = const Value.absent(),
    required double restedPool,
    required double taskXpToday,
  }) : totalXp = Value(totalXp),
       level = Value(level),
       levelFloorXp = Value(levelFloorXp),
       restedPool = Value(restedPool),
       taskXpToday = Value(taskXpToday);
  static Insertable<CachedCharacterData> custom({
    Expression<int>? id,
    Expression<double>? totalXp,
    Expression<int>? level,
    Expression<double>? levelFloorXp,
    Expression<double>? nextLevelXp,
    Expression<double>? restedPool,
    Expression<double>? taskXpToday,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (totalXp != null) 'total_xp': totalXp,
      if (level != null) 'level': level,
      if (levelFloorXp != null) 'level_floor_xp': levelFloorXp,
      if (nextLevelXp != null) 'next_level_xp': nextLevelXp,
      if (restedPool != null) 'rested_pool': restedPool,
      if (taskXpToday != null) 'task_xp_today': taskXpToday,
    });
  }

  CachedCharacterCompanion copyWith({
    Value<int>? id,
    Value<double>? totalXp,
    Value<int>? level,
    Value<double>? levelFloorXp,
    Value<double?>? nextLevelXp,
    Value<double>? restedPool,
    Value<double>? taskXpToday,
  }) {
    return CachedCharacterCompanion(
      id: id ?? this.id,
      totalXp: totalXp ?? this.totalXp,
      level: level ?? this.level,
      levelFloorXp: levelFloorXp ?? this.levelFloorXp,
      nextLevelXp: nextLevelXp ?? this.nextLevelXp,
      restedPool: restedPool ?? this.restedPool,
      taskXpToday: taskXpToday ?? this.taskXpToday,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (totalXp.present) {
      map['total_xp'] = Variable<double>(totalXp.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (levelFloorXp.present) {
      map['level_floor_xp'] = Variable<double>(levelFloorXp.value);
    }
    if (nextLevelXp.present) {
      map['next_level_xp'] = Variable<double>(nextLevelXp.value);
    }
    if (restedPool.present) {
      map['rested_pool'] = Variable<double>(restedPool.value);
    }
    if (taskXpToday.present) {
      map['task_xp_today'] = Variable<double>(taskXpToday.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedCharacterCompanion(')
          ..write('id: $id, ')
          ..write('totalXp: $totalXp, ')
          ..write('level: $level, ')
          ..write('levelFloorXp: $levelFloorXp, ')
          ..write('nextLevelXp: $nextLevelXp, ')
          ..write('restedPool: $restedPool, ')
          ..write('taskXpToday: $taskXpToday')
          ..write(')'))
        .toString();
  }
}

class $CachedSkillCatalogTable extends CachedSkillCatalog
    with TableInfo<$CachedSkillCatalogTable, CachedSkillCatalogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedSkillCatalogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _familyMeta = const VerificationMeta('family');
  @override
  late final GeneratedColumn<String> family = GeneratedColumn<String>(
    'family',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, family];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_skill_catalog';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedSkillCatalogData> instance, {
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
    if (data.containsKey('family')) {
      context.handle(
        _familyMeta,
        family.isAcceptableOrUnknown(data['family']!, _familyMeta),
      );
    } else if (isInserting) {
      context.missing(_familyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedSkillCatalogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedSkillCatalogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      family: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family'],
      )!,
    );
  }

  @override
  $CachedSkillCatalogTable createAlias(String alias) {
    return $CachedSkillCatalogTable(attachedDatabase, alias);
  }
}

class CachedSkillCatalogData extends DataClass
    implements Insertable<CachedSkillCatalogData> {
  final String id;
  final String name;
  final String family;
  const CachedSkillCatalogData({
    required this.id,
    required this.name,
    required this.family,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['family'] = Variable<String>(family);
    return map;
  }

  CachedSkillCatalogCompanion toCompanion(bool nullToAbsent) {
    return CachedSkillCatalogCompanion(
      id: Value(id),
      name: Value(name),
      family: Value(family),
    );
  }

  factory CachedSkillCatalogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedSkillCatalogData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      family: serializer.fromJson<String>(json['family']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'family': serializer.toJson<String>(family),
    };
  }

  CachedSkillCatalogData copyWith({String? id, String? name, String? family}) =>
      CachedSkillCatalogData(
        id: id ?? this.id,
        name: name ?? this.name,
        family: family ?? this.family,
      );
  CachedSkillCatalogData copyWithCompanion(CachedSkillCatalogCompanion data) {
    return CachedSkillCatalogData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      family: data.family.present ? data.family.value : this.family,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedSkillCatalogData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('family: $family')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, family);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedSkillCatalogData &&
          other.id == this.id &&
          other.name == this.name &&
          other.family == this.family);
}

class CachedSkillCatalogCompanion
    extends UpdateCompanion<CachedSkillCatalogData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> family;
  final Value<int> rowid;
  const CachedSkillCatalogCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.family = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedSkillCatalogCompanion.insert({
    required String id,
    required String name,
    required String family,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       family = Value(family);
  static Insertable<CachedSkillCatalogData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? family,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (family != null) 'family': family,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedSkillCatalogCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? family,
    Value<int>? rowid,
  }) {
    return CachedSkillCatalogCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      family: family ?? this.family,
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
    if (family.present) {
      map['family'] = Variable<String>(family.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedSkillCatalogCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('family: $family, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedUserSkillsTable extends CachedUserSkills
    with TableInfo<$CachedUserSkillsTable, CachedUserSkill> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedUserSkillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _skillIdMeta = const VerificationMeta(
    'skillId',
  );
  @override
  late final GeneratedColumn<String> skillId = GeneratedColumn<String>(
    'skill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalXpMeta = const VerificationMeta(
    'totalXp',
  );
  @override
  late final GeneratedColumn<double> totalXp = GeneratedColumn<double>(
    'total_xp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verifiedXpMeta = const VerificationMeta(
    'verifiedXp',
  );
  @override
  late final GeneratedColumn<double> verifiedXp = GeneratedColumn<double>(
    'verified_xp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ghostXpMeta = const VerificationMeta(
    'ghostXp',
  );
  @override
  late final GeneratedColumn<double> ghostXp = GeneratedColumn<double>(
    'ghost_xp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelFloorXpMeta = const VerificationMeta(
    'levelFloorXp',
  );
  @override
  late final GeneratedColumn<double> levelFloorXp = GeneratedColumn<double>(
    'level_floor_xp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextLevelXpMeta = const VerificationMeta(
    'nextLevelXp',
  );
  @override
  late final GeneratedColumn<double> nextLevelXp = GeneratedColumn<double>(
    'next_level_xp',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    skillId,
    totalXp,
    verifiedXp,
    ghostXp,
    level,
    levelFloorXp,
    nextLevelXp,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_user_skills';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedUserSkill> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('skill_id')) {
      context.handle(
        _skillIdMeta,
        skillId.isAcceptableOrUnknown(data['skill_id']!, _skillIdMeta),
      );
    } else if (isInserting) {
      context.missing(_skillIdMeta);
    }
    if (data.containsKey('total_xp')) {
      context.handle(
        _totalXpMeta,
        totalXp.isAcceptableOrUnknown(data['total_xp']!, _totalXpMeta),
      );
    } else if (isInserting) {
      context.missing(_totalXpMeta);
    }
    if (data.containsKey('verified_xp')) {
      context.handle(
        _verifiedXpMeta,
        verifiedXp.isAcceptableOrUnknown(data['verified_xp']!, _verifiedXpMeta),
      );
    } else if (isInserting) {
      context.missing(_verifiedXpMeta);
    }
    if (data.containsKey('ghost_xp')) {
      context.handle(
        _ghostXpMeta,
        ghostXp.isAcceptableOrUnknown(data['ghost_xp']!, _ghostXpMeta),
      );
    } else if (isInserting) {
      context.missing(_ghostXpMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('level_floor_xp')) {
      context.handle(
        _levelFloorXpMeta,
        levelFloorXp.isAcceptableOrUnknown(
          data['level_floor_xp']!,
          _levelFloorXpMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_levelFloorXpMeta);
    }
    if (data.containsKey('next_level_xp')) {
      context.handle(
        _nextLevelXpMeta,
        nextLevelXp.isAcceptableOrUnknown(
          data['next_level_xp']!,
          _nextLevelXpMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {skillId};
  @override
  CachedUserSkill map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedUserSkill(
      skillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_id'],
      )!,
      totalXp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_xp'],
      )!,
      verifiedXp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}verified_xp'],
      )!,
      ghostXp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ghost_xp'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      levelFloorXp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}level_floor_xp'],
      )!,
      nextLevelXp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}next_level_xp'],
      ),
    );
  }

  @override
  $CachedUserSkillsTable createAlias(String alias) {
    return $CachedUserSkillsTable(attachedDatabase, alias);
  }
}

class CachedUserSkill extends DataClass implements Insertable<CachedUserSkill> {
  final String skillId;
  final double totalXp;
  final double verifiedXp;
  final double ghostXp;
  final int level;
  final double levelFloorXp;
  final double? nextLevelXp;
  const CachedUserSkill({
    required this.skillId,
    required this.totalXp,
    required this.verifiedXp,
    required this.ghostXp,
    required this.level,
    required this.levelFloorXp,
    this.nextLevelXp,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['skill_id'] = Variable<String>(skillId);
    map['total_xp'] = Variable<double>(totalXp);
    map['verified_xp'] = Variable<double>(verifiedXp);
    map['ghost_xp'] = Variable<double>(ghostXp);
    map['level'] = Variable<int>(level);
    map['level_floor_xp'] = Variable<double>(levelFloorXp);
    if (!nullToAbsent || nextLevelXp != null) {
      map['next_level_xp'] = Variable<double>(nextLevelXp);
    }
    return map;
  }

  CachedUserSkillsCompanion toCompanion(bool nullToAbsent) {
    return CachedUserSkillsCompanion(
      skillId: Value(skillId),
      totalXp: Value(totalXp),
      verifiedXp: Value(verifiedXp),
      ghostXp: Value(ghostXp),
      level: Value(level),
      levelFloorXp: Value(levelFloorXp),
      nextLevelXp: nextLevelXp == null && nullToAbsent
          ? const Value.absent()
          : Value(nextLevelXp),
    );
  }

  factory CachedUserSkill.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedUserSkill(
      skillId: serializer.fromJson<String>(json['skillId']),
      totalXp: serializer.fromJson<double>(json['totalXp']),
      verifiedXp: serializer.fromJson<double>(json['verifiedXp']),
      ghostXp: serializer.fromJson<double>(json['ghostXp']),
      level: serializer.fromJson<int>(json['level']),
      levelFloorXp: serializer.fromJson<double>(json['levelFloorXp']),
      nextLevelXp: serializer.fromJson<double?>(json['nextLevelXp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'skillId': serializer.toJson<String>(skillId),
      'totalXp': serializer.toJson<double>(totalXp),
      'verifiedXp': serializer.toJson<double>(verifiedXp),
      'ghostXp': serializer.toJson<double>(ghostXp),
      'level': serializer.toJson<int>(level),
      'levelFloorXp': serializer.toJson<double>(levelFloorXp),
      'nextLevelXp': serializer.toJson<double?>(nextLevelXp),
    };
  }

  CachedUserSkill copyWith({
    String? skillId,
    double? totalXp,
    double? verifiedXp,
    double? ghostXp,
    int? level,
    double? levelFloorXp,
    Value<double?> nextLevelXp = const Value.absent(),
  }) => CachedUserSkill(
    skillId: skillId ?? this.skillId,
    totalXp: totalXp ?? this.totalXp,
    verifiedXp: verifiedXp ?? this.verifiedXp,
    ghostXp: ghostXp ?? this.ghostXp,
    level: level ?? this.level,
    levelFloorXp: levelFloorXp ?? this.levelFloorXp,
    nextLevelXp: nextLevelXp.present ? nextLevelXp.value : this.nextLevelXp,
  );
  CachedUserSkill copyWithCompanion(CachedUserSkillsCompanion data) {
    return CachedUserSkill(
      skillId: data.skillId.present ? data.skillId.value : this.skillId,
      totalXp: data.totalXp.present ? data.totalXp.value : this.totalXp,
      verifiedXp: data.verifiedXp.present
          ? data.verifiedXp.value
          : this.verifiedXp,
      ghostXp: data.ghostXp.present ? data.ghostXp.value : this.ghostXp,
      level: data.level.present ? data.level.value : this.level,
      levelFloorXp: data.levelFloorXp.present
          ? data.levelFloorXp.value
          : this.levelFloorXp,
      nextLevelXp: data.nextLevelXp.present
          ? data.nextLevelXp.value
          : this.nextLevelXp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedUserSkill(')
          ..write('skillId: $skillId, ')
          ..write('totalXp: $totalXp, ')
          ..write('verifiedXp: $verifiedXp, ')
          ..write('ghostXp: $ghostXp, ')
          ..write('level: $level, ')
          ..write('levelFloorXp: $levelFloorXp, ')
          ..write('nextLevelXp: $nextLevelXp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    skillId,
    totalXp,
    verifiedXp,
    ghostXp,
    level,
    levelFloorXp,
    nextLevelXp,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedUserSkill &&
          other.skillId == this.skillId &&
          other.totalXp == this.totalXp &&
          other.verifiedXp == this.verifiedXp &&
          other.ghostXp == this.ghostXp &&
          other.level == this.level &&
          other.levelFloorXp == this.levelFloorXp &&
          other.nextLevelXp == this.nextLevelXp);
}

class CachedUserSkillsCompanion extends UpdateCompanion<CachedUserSkill> {
  final Value<String> skillId;
  final Value<double> totalXp;
  final Value<double> verifiedXp;
  final Value<double> ghostXp;
  final Value<int> level;
  final Value<double> levelFloorXp;
  final Value<double?> nextLevelXp;
  final Value<int> rowid;
  const CachedUserSkillsCompanion({
    this.skillId = const Value.absent(),
    this.totalXp = const Value.absent(),
    this.verifiedXp = const Value.absent(),
    this.ghostXp = const Value.absent(),
    this.level = const Value.absent(),
    this.levelFloorXp = const Value.absent(),
    this.nextLevelXp = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedUserSkillsCompanion.insert({
    required String skillId,
    required double totalXp,
    required double verifiedXp,
    required double ghostXp,
    required int level,
    required double levelFloorXp,
    this.nextLevelXp = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : skillId = Value(skillId),
       totalXp = Value(totalXp),
       verifiedXp = Value(verifiedXp),
       ghostXp = Value(ghostXp),
       level = Value(level),
       levelFloorXp = Value(levelFloorXp);
  static Insertable<CachedUserSkill> custom({
    Expression<String>? skillId,
    Expression<double>? totalXp,
    Expression<double>? verifiedXp,
    Expression<double>? ghostXp,
    Expression<int>? level,
    Expression<double>? levelFloorXp,
    Expression<double>? nextLevelXp,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (skillId != null) 'skill_id': skillId,
      if (totalXp != null) 'total_xp': totalXp,
      if (verifiedXp != null) 'verified_xp': verifiedXp,
      if (ghostXp != null) 'ghost_xp': ghostXp,
      if (level != null) 'level': level,
      if (levelFloorXp != null) 'level_floor_xp': levelFloorXp,
      if (nextLevelXp != null) 'next_level_xp': nextLevelXp,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedUserSkillsCompanion copyWith({
    Value<String>? skillId,
    Value<double>? totalXp,
    Value<double>? verifiedXp,
    Value<double>? ghostXp,
    Value<int>? level,
    Value<double>? levelFloorXp,
    Value<double?>? nextLevelXp,
    Value<int>? rowid,
  }) {
    return CachedUserSkillsCompanion(
      skillId: skillId ?? this.skillId,
      totalXp: totalXp ?? this.totalXp,
      verifiedXp: verifiedXp ?? this.verifiedXp,
      ghostXp: ghostXp ?? this.ghostXp,
      level: level ?? this.level,
      levelFloorXp: levelFloorXp ?? this.levelFloorXp,
      nextLevelXp: nextLevelXp ?? this.nextLevelXp,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (skillId.present) {
      map['skill_id'] = Variable<String>(skillId.value);
    }
    if (totalXp.present) {
      map['total_xp'] = Variable<double>(totalXp.value);
    }
    if (verifiedXp.present) {
      map['verified_xp'] = Variable<double>(verifiedXp.value);
    }
    if (ghostXp.present) {
      map['ghost_xp'] = Variable<double>(ghostXp.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (levelFloorXp.present) {
      map['level_floor_xp'] = Variable<double>(levelFloorXp.value);
    }
    if (nextLevelXp.present) {
      map['next_level_xp'] = Variable<double>(nextLevelXp.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedUserSkillsCompanion(')
          ..write('skillId: $skillId, ')
          ..write('totalXp: $totalXp, ')
          ..write('verifiedXp: $verifiedXp, ')
          ..write('ghostXp: $ghostXp, ')
          ..write('level: $level, ')
          ..write('levelFloorXp: $levelFloorXp, ')
          ..write('nextLevelXp: $nextLevelXp, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedSnapshotsTable extends CachedSnapshots
    with TableInfo<$CachedSnapshotsTable, CachedSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attrMeta = const VerificationMeta('attr');
  @override
  late final GeneratedColumn<String> attr = GeneratedColumn<String>(
    'attr',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effortMeta = const VerificationMeta('effort');
  @override
  late final GeneratedColumn<double> effort = GeneratedColumn<double>(
    'effort',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capabilityMeta = const VerificationMeta(
    'capability',
  );
  @override
  late final GeneratedColumn<double> capability = GeneratedColumn<double>(
    'capability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawMeta = const VerificationMeta('raw');
  @override
  late final GeneratedColumn<double> raw = GeneratedColumn<double>(
    'raw',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shownMeta = const VerificationMeta('shown');
  @override
  late final GeneratedColumn<double> shown = GeneratedColumn<double>(
    'shown',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _peakMeta = const VerificationMeta('peak');
  @override
  late final GeneratedColumn<double> peak = GeneratedColumn<double>(
    'peak',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _floorMeta = const VerificationMeta('floor');
  @override
  late final GeneratedColumn<double> floor = GeneratedColumn<double>(
    'floor',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonJsonMeta = const VerificationMeta(
    'reasonJson',
  );
  @override
  late final GeneratedColumn<String> reasonJson = GeneratedColumn<String>(
    'reason_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    attr,
    effort,
    capability,
    raw,
    shown,
    peak,
    floor,
    reasonJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('attr')) {
      context.handle(
        _attrMeta,
        attr.isAcceptableOrUnknown(data['attr']!, _attrMeta),
      );
    } else if (isInserting) {
      context.missing(_attrMeta);
    }
    if (data.containsKey('effort')) {
      context.handle(
        _effortMeta,
        effort.isAcceptableOrUnknown(data['effort']!, _effortMeta),
      );
    }
    if (data.containsKey('capability')) {
      context.handle(
        _capabilityMeta,
        capability.isAcceptableOrUnknown(data['capability']!, _capabilityMeta),
      );
    }
    if (data.containsKey('raw')) {
      context.handle(
        _rawMeta,
        raw.isAcceptableOrUnknown(data['raw']!, _rawMeta),
      );
    } else if (isInserting) {
      context.missing(_rawMeta);
    }
    if (data.containsKey('shown')) {
      context.handle(
        _shownMeta,
        shown.isAcceptableOrUnknown(data['shown']!, _shownMeta),
      );
    } else if (isInserting) {
      context.missing(_shownMeta);
    }
    if (data.containsKey('peak')) {
      context.handle(
        _peakMeta,
        peak.isAcceptableOrUnknown(data['peak']!, _peakMeta),
      );
    } else if (isInserting) {
      context.missing(_peakMeta);
    }
    if (data.containsKey('floor')) {
      context.handle(
        _floorMeta,
        floor.isAcceptableOrUnknown(data['floor']!, _floorMeta),
      );
    }
    if (data.containsKey('reason_json')) {
      context.handle(
        _reasonJsonMeta,
        reasonJson.isAcceptableOrUnknown(data['reason_json']!, _reasonJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date, attr};
  @override
  CachedSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedSnapshot(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      attr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attr'],
      )!,
      effort: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}effort'],
      ),
      capability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}capability'],
      ),
      raw: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}raw'],
      )!,
      shown: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}shown'],
      )!,
      peak: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}peak'],
      )!,
      floor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}floor'],
      ),
      reasonJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_json'],
      )!,
    );
  }

  @override
  $CachedSnapshotsTable createAlias(String alias) {
    return $CachedSnapshotsTable(attachedDatabase, alias);
  }
}

class CachedSnapshot extends DataClass implements Insertable<CachedSnapshot> {
  final String date;
  final String attr;
  final double? effort;
  final double? capability;
  final double raw;
  final double shown;
  final double peak;
  final double? floor;
  final String reasonJson;
  const CachedSnapshot({
    required this.date,
    required this.attr,
    this.effort,
    this.capability,
    required this.raw,
    required this.shown,
    required this.peak,
    this.floor,
    required this.reasonJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['attr'] = Variable<String>(attr);
    if (!nullToAbsent || effort != null) {
      map['effort'] = Variable<double>(effort);
    }
    if (!nullToAbsent || capability != null) {
      map['capability'] = Variable<double>(capability);
    }
    map['raw'] = Variable<double>(raw);
    map['shown'] = Variable<double>(shown);
    map['peak'] = Variable<double>(peak);
    if (!nullToAbsent || floor != null) {
      map['floor'] = Variable<double>(floor);
    }
    map['reason_json'] = Variable<String>(reasonJson);
    return map;
  }

  CachedSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return CachedSnapshotsCompanion(
      date: Value(date),
      attr: Value(attr),
      effort: effort == null && nullToAbsent
          ? const Value.absent()
          : Value(effort),
      capability: capability == null && nullToAbsent
          ? const Value.absent()
          : Value(capability),
      raw: Value(raw),
      shown: Value(shown),
      peak: Value(peak),
      floor: floor == null && nullToAbsent
          ? const Value.absent()
          : Value(floor),
      reasonJson: Value(reasonJson),
    );
  }

  factory CachedSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedSnapshot(
      date: serializer.fromJson<String>(json['date']),
      attr: serializer.fromJson<String>(json['attr']),
      effort: serializer.fromJson<double?>(json['effort']),
      capability: serializer.fromJson<double?>(json['capability']),
      raw: serializer.fromJson<double>(json['raw']),
      shown: serializer.fromJson<double>(json['shown']),
      peak: serializer.fromJson<double>(json['peak']),
      floor: serializer.fromJson<double?>(json['floor']),
      reasonJson: serializer.fromJson<String>(json['reasonJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'attr': serializer.toJson<String>(attr),
      'effort': serializer.toJson<double?>(effort),
      'capability': serializer.toJson<double?>(capability),
      'raw': serializer.toJson<double>(raw),
      'shown': serializer.toJson<double>(shown),
      'peak': serializer.toJson<double>(peak),
      'floor': serializer.toJson<double?>(floor),
      'reasonJson': serializer.toJson<String>(reasonJson),
    };
  }

  CachedSnapshot copyWith({
    String? date,
    String? attr,
    Value<double?> effort = const Value.absent(),
    Value<double?> capability = const Value.absent(),
    double? raw,
    double? shown,
    double? peak,
    Value<double?> floor = const Value.absent(),
    String? reasonJson,
  }) => CachedSnapshot(
    date: date ?? this.date,
    attr: attr ?? this.attr,
    effort: effort.present ? effort.value : this.effort,
    capability: capability.present ? capability.value : this.capability,
    raw: raw ?? this.raw,
    shown: shown ?? this.shown,
    peak: peak ?? this.peak,
    floor: floor.present ? floor.value : this.floor,
    reasonJson: reasonJson ?? this.reasonJson,
  );
  CachedSnapshot copyWithCompanion(CachedSnapshotsCompanion data) {
    return CachedSnapshot(
      date: data.date.present ? data.date.value : this.date,
      attr: data.attr.present ? data.attr.value : this.attr,
      effort: data.effort.present ? data.effort.value : this.effort,
      capability: data.capability.present
          ? data.capability.value
          : this.capability,
      raw: data.raw.present ? data.raw.value : this.raw,
      shown: data.shown.present ? data.shown.value : this.shown,
      peak: data.peak.present ? data.peak.value : this.peak,
      floor: data.floor.present ? data.floor.value : this.floor,
      reasonJson: data.reasonJson.present
          ? data.reasonJson.value
          : this.reasonJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedSnapshot(')
          ..write('date: $date, ')
          ..write('attr: $attr, ')
          ..write('effort: $effort, ')
          ..write('capability: $capability, ')
          ..write('raw: $raw, ')
          ..write('shown: $shown, ')
          ..write('peak: $peak, ')
          ..write('floor: $floor, ')
          ..write('reasonJson: $reasonJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    date,
    attr,
    effort,
    capability,
    raw,
    shown,
    peak,
    floor,
    reasonJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedSnapshot &&
          other.date == this.date &&
          other.attr == this.attr &&
          other.effort == this.effort &&
          other.capability == this.capability &&
          other.raw == this.raw &&
          other.shown == this.shown &&
          other.peak == this.peak &&
          other.floor == this.floor &&
          other.reasonJson == this.reasonJson);
}

class CachedSnapshotsCompanion extends UpdateCompanion<CachedSnapshot> {
  final Value<String> date;
  final Value<String> attr;
  final Value<double?> effort;
  final Value<double?> capability;
  final Value<double> raw;
  final Value<double> shown;
  final Value<double> peak;
  final Value<double?> floor;
  final Value<String> reasonJson;
  final Value<int> rowid;
  const CachedSnapshotsCompanion({
    this.date = const Value.absent(),
    this.attr = const Value.absent(),
    this.effort = const Value.absent(),
    this.capability = const Value.absent(),
    this.raw = const Value.absent(),
    this.shown = const Value.absent(),
    this.peak = const Value.absent(),
    this.floor = const Value.absent(),
    this.reasonJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedSnapshotsCompanion.insert({
    required String date,
    required String attr,
    this.effort = const Value.absent(),
    this.capability = const Value.absent(),
    required double raw,
    required double shown,
    required double peak,
    this.floor = const Value.absent(),
    required String reasonJson,
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       attr = Value(attr),
       raw = Value(raw),
       shown = Value(shown),
       peak = Value(peak),
       reasonJson = Value(reasonJson);
  static Insertable<CachedSnapshot> custom({
    Expression<String>? date,
    Expression<String>? attr,
    Expression<double>? effort,
    Expression<double>? capability,
    Expression<double>? raw,
    Expression<double>? shown,
    Expression<double>? peak,
    Expression<double>? floor,
    Expression<String>? reasonJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (attr != null) 'attr': attr,
      if (effort != null) 'effort': effort,
      if (capability != null) 'capability': capability,
      if (raw != null) 'raw': raw,
      if (shown != null) 'shown': shown,
      if (peak != null) 'peak': peak,
      if (floor != null) 'floor': floor,
      if (reasonJson != null) 'reason_json': reasonJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedSnapshotsCompanion copyWith({
    Value<String>? date,
    Value<String>? attr,
    Value<double?>? effort,
    Value<double?>? capability,
    Value<double>? raw,
    Value<double>? shown,
    Value<double>? peak,
    Value<double?>? floor,
    Value<String>? reasonJson,
    Value<int>? rowid,
  }) {
    return CachedSnapshotsCompanion(
      date: date ?? this.date,
      attr: attr ?? this.attr,
      effort: effort ?? this.effort,
      capability: capability ?? this.capability,
      raw: raw ?? this.raw,
      shown: shown ?? this.shown,
      peak: peak ?? this.peak,
      floor: floor ?? this.floor,
      reasonJson: reasonJson ?? this.reasonJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (attr.present) {
      map['attr'] = Variable<String>(attr.value);
    }
    if (effort.present) {
      map['effort'] = Variable<double>(effort.value);
    }
    if (capability.present) {
      map['capability'] = Variable<double>(capability.value);
    }
    if (raw.present) {
      map['raw'] = Variable<double>(raw.value);
    }
    if (shown.present) {
      map['shown'] = Variable<double>(shown.value);
    }
    if (peak.present) {
      map['peak'] = Variable<double>(peak.value);
    }
    if (floor.present) {
      map['floor'] = Variable<double>(floor.value);
    }
    if (reasonJson.present) {
      map['reason_json'] = Variable<String>(reasonJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedSnapshotsCompanion(')
          ..write('date: $date, ')
          ..write('attr: $attr, ')
          ..write('effort: $effort, ')
          ..write('capability: $capability, ')
          ..write('raw: $raw, ')
          ..write('shown: $shown, ')
          ..write('peak: $peak, ')
          ..write('floor: $floor, ')
          ..write('reasonJson: $reasonJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedSignalsTable extends CachedSignals
    with TableInfo<$CachedSignalsTable, CachedSignal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedSignalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attrMeta = const VerificationMeta('attr');
  @override
  late final GeneratedColumn<String> attr = GeneratedColumn<String>(
    'attr',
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
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _percentileMeta = const VerificationMeta(
    'percentile',
  );
  @override
  late final GeneratedColumn<double> percentile = GeneratedColumn<double>(
    'percentile',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _measuredAtMeta = const VerificationMeta(
    'measuredAt',
  );
  @override
  late final GeneratedColumn<String> measuredAt = GeneratedColumn<String>(
    'measured_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    attr,
    kind,
    value,
    percentile,
    measuredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_signals';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedSignal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('attr')) {
      context.handle(
        _attrMeta,
        attr.isAcceptableOrUnknown(data['attr']!, _attrMeta),
      );
    } else if (isInserting) {
      context.missing(_attrMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('percentile')) {
      context.handle(
        _percentileMeta,
        percentile.isAcceptableOrUnknown(data['percentile']!, _percentileMeta),
      );
    } else if (isInserting) {
      context.missing(_percentileMeta);
    }
    if (data.containsKey('measured_at')) {
      context.handle(
        _measuredAtMeta,
        measuredAt.isAcceptableOrUnknown(data['measured_at']!, _measuredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_measuredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedSignal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedSignal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      attr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attr'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      percentile: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}percentile'],
      )!,
      measuredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measured_at'],
      )!,
    );
  }

  @override
  $CachedSignalsTable createAlias(String alias) {
    return $CachedSignalsTable(attachedDatabase, alias);
  }
}

class CachedSignal extends DataClass implements Insertable<CachedSignal> {
  final String id;
  final String attr;
  final String kind;
  final double value;
  final double percentile;
  final String measuredAt;
  const CachedSignal({
    required this.id,
    required this.attr,
    required this.kind,
    required this.value,
    required this.percentile,
    required this.measuredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['attr'] = Variable<String>(attr);
    map['kind'] = Variable<String>(kind);
    map['value'] = Variable<double>(value);
    map['percentile'] = Variable<double>(percentile);
    map['measured_at'] = Variable<String>(measuredAt);
    return map;
  }

  CachedSignalsCompanion toCompanion(bool nullToAbsent) {
    return CachedSignalsCompanion(
      id: Value(id),
      attr: Value(attr),
      kind: Value(kind),
      value: Value(value),
      percentile: Value(percentile),
      measuredAt: Value(measuredAt),
    );
  }

  factory CachedSignal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedSignal(
      id: serializer.fromJson<String>(json['id']),
      attr: serializer.fromJson<String>(json['attr']),
      kind: serializer.fromJson<String>(json['kind']),
      value: serializer.fromJson<double>(json['value']),
      percentile: serializer.fromJson<double>(json['percentile']),
      measuredAt: serializer.fromJson<String>(json['measuredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'attr': serializer.toJson<String>(attr),
      'kind': serializer.toJson<String>(kind),
      'value': serializer.toJson<double>(value),
      'percentile': serializer.toJson<double>(percentile),
      'measuredAt': serializer.toJson<String>(measuredAt),
    };
  }

  CachedSignal copyWith({
    String? id,
    String? attr,
    String? kind,
    double? value,
    double? percentile,
    String? measuredAt,
  }) => CachedSignal(
    id: id ?? this.id,
    attr: attr ?? this.attr,
    kind: kind ?? this.kind,
    value: value ?? this.value,
    percentile: percentile ?? this.percentile,
    measuredAt: measuredAt ?? this.measuredAt,
  );
  CachedSignal copyWithCompanion(CachedSignalsCompanion data) {
    return CachedSignal(
      id: data.id.present ? data.id.value : this.id,
      attr: data.attr.present ? data.attr.value : this.attr,
      kind: data.kind.present ? data.kind.value : this.kind,
      value: data.value.present ? data.value.value : this.value,
      percentile: data.percentile.present
          ? data.percentile.value
          : this.percentile,
      measuredAt: data.measuredAt.present
          ? data.measuredAt.value
          : this.measuredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedSignal(')
          ..write('id: $id, ')
          ..write('attr: $attr, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('percentile: $percentile, ')
          ..write('measuredAt: $measuredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, attr, kind, value, percentile, measuredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedSignal &&
          other.id == this.id &&
          other.attr == this.attr &&
          other.kind == this.kind &&
          other.value == this.value &&
          other.percentile == this.percentile &&
          other.measuredAt == this.measuredAt);
}

class CachedSignalsCompanion extends UpdateCompanion<CachedSignal> {
  final Value<String> id;
  final Value<String> attr;
  final Value<String> kind;
  final Value<double> value;
  final Value<double> percentile;
  final Value<String> measuredAt;
  final Value<int> rowid;
  const CachedSignalsCompanion({
    this.id = const Value.absent(),
    this.attr = const Value.absent(),
    this.kind = const Value.absent(),
    this.value = const Value.absent(),
    this.percentile = const Value.absent(),
    this.measuredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedSignalsCompanion.insert({
    required String id,
    required String attr,
    required String kind,
    required double value,
    required double percentile,
    required String measuredAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       attr = Value(attr),
       kind = Value(kind),
       value = Value(value),
       percentile = Value(percentile),
       measuredAt = Value(measuredAt);
  static Insertable<CachedSignal> custom({
    Expression<String>? id,
    Expression<String>? attr,
    Expression<String>? kind,
    Expression<double>? value,
    Expression<double>? percentile,
    Expression<String>? measuredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (attr != null) 'attr': attr,
      if (kind != null) 'kind': kind,
      if (value != null) 'value': value,
      if (percentile != null) 'percentile': percentile,
      if (measuredAt != null) 'measured_at': measuredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedSignalsCompanion copyWith({
    Value<String>? id,
    Value<String>? attr,
    Value<String>? kind,
    Value<double>? value,
    Value<double>? percentile,
    Value<String>? measuredAt,
    Value<int>? rowid,
  }) {
    return CachedSignalsCompanion(
      id: id ?? this.id,
      attr: attr ?? this.attr,
      kind: kind ?? this.kind,
      value: value ?? this.value,
      percentile: percentile ?? this.percentile,
      measuredAt: measuredAt ?? this.measuredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (attr.present) {
      map['attr'] = Variable<String>(attr.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (percentile.present) {
      map['percentile'] = Variable<double>(percentile.value);
    }
    if (measuredAt.present) {
      map['measured_at'] = Variable<String>(measuredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedSignalsCompanion(')
          ..write('id: $id, ')
          ..write('attr: $attr, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('percentile: $percentile, ')
          ..write('measuredAt: $measuredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedSourcesTable extends CachedSources
    with TableInfo<$CachedSourcesTable, CachedSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedSourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncAtMeta = const VerificationMeta(
    'lastSyncAt',
  );
  @override
  late final GeneratedColumn<String> lastSyncAt = GeneratedColumn<String>(
    'last_sync_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, status, lastSyncAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('last_sync_at')) {
      context.handle(
        _lastSyncAtMeta,
        lastSyncAt.isAcceptableOrUnknown(
          data['last_sync_at']!,
          _lastSyncAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedSource(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      lastSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_sync_at'],
      ),
    );
  }

  @override
  $CachedSourcesTable createAlias(String alias) {
    return $CachedSourcesTable(attachedDatabase, alias);
  }
}

class CachedSource extends DataClass implements Insertable<CachedSource> {
  final String id;
  final String kind;
  final String status;
  final String? lastSyncAt;
  const CachedSource({
    required this.id,
    required this.kind,
    required this.status,
    this.lastSyncAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<String>(lastSyncAt);
    }
    return map;
  }

  CachedSourcesCompanion toCompanion(bool nullToAbsent) {
    return CachedSourcesCompanion(
      id: Value(id),
      kind: Value(kind),
      status: Value(status),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
    );
  }

  factory CachedSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedSource(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      status: serializer.fromJson<String>(json['status']),
      lastSyncAt: serializer.fromJson<String?>(json['lastSyncAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'status': serializer.toJson<String>(status),
      'lastSyncAt': serializer.toJson<String?>(lastSyncAt),
    };
  }

  CachedSource copyWith({
    String? id,
    String? kind,
    String? status,
    Value<String?> lastSyncAt = const Value.absent(),
  }) => CachedSource(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    status: status ?? this.status,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
  );
  CachedSource copyWithCompanion(CachedSourcesCompanion data) {
    return CachedSource(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      status: data.status.present ? data.status.value : this.status,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedSource(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('status: $status, ')
          ..write('lastSyncAt: $lastSyncAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, status, lastSyncAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedSource &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.status == this.status &&
          other.lastSyncAt == this.lastSyncAt);
}

class CachedSourcesCompanion extends UpdateCompanion<CachedSource> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> status;
  final Value<String?> lastSyncAt;
  final Value<int> rowid;
  const CachedSourcesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.status = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedSourcesCompanion.insert({
    required String id,
    required String kind,
    required String status,
    this.lastSyncAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       status = Value(status);
  static Insertable<CachedSource> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? status,
    Expression<String>? lastSyncAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (status != null) 'status': status,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedSourcesCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? status,
    Value<String?>? lastSyncAt,
    Value<int>? rowid,
  }) {
    return CachedSourcesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      status: status ?? this.status,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<String>(lastSyncAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedSourcesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('status: $status, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedEventsTable extends CachedEvents
    with TableInfo<$CachedEventsTable, CachedEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _activityMeta = const VerificationMeta(
    'activity',
  );
  @override
  late final GeneratedColumn<String> activity = GeneratedColumn<String>(
    'activity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startAtMeta = const VerificationMeta(
    'startAt',
  );
  @override
  late final GeneratedColumn<String> startAt = GeneratedColumn<String>(
    'start_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtMeta = const VerificationMeta('endAt');
  @override
  late final GeneratedColumn<String> endAt = GeneratedColumn<String>(
    'end_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityJsonMeta = const VerificationMeta(
    'quantityJson',
  );
  @override
  late final GeneratedColumn<String> quantityJson = GeneratedColumn<String>(
    'quantity_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tierMeta = const VerificationMeta('tier');
  @override
  late final GeneratedColumn<String> tier = GeneratedColumn<String>(
    'tier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _holdReasonMeta = const VerificationMeta(
    'holdReason',
  );
  @override
  late final GeneratedColumn<String> holdReason = GeneratedColumn<String>(
    'hold_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mergedMeta = const VerificationMeta('merged');
  @override
  late final GeneratedColumn<bool> merged = GeneratedColumn<bool>(
    'merged',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("merged" IN (0, 1))',
    ),
  );
  static const VerificationMeta _proofRefMeta = const VerificationMeta(
    'proofRef',
  );
  @override
  late final GeneratedColumn<String> proofRef = GeneratedColumn<String>(
    'proof_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceKindMeta = const VerificationMeta(
    'sourceKind',
  );
  @override
  late final GeneratedColumn<String> sourceKind = GeneratedColumn<String>(
    'source_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    activity,
    startAt,
    endAt,
    quantityJson,
    tier,
    holdReason,
    merged,
    proofRef,
    sourceKind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('activity')) {
      context.handle(
        _activityMeta,
        activity.isAcceptableOrUnknown(data['activity']!, _activityMeta),
      );
    }
    if (data.containsKey('start_at')) {
      context.handle(
        _startAtMeta,
        startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startAtMeta);
    }
    if (data.containsKey('end_at')) {
      context.handle(
        _endAtMeta,
        endAt.isAcceptableOrUnknown(data['end_at']!, _endAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endAtMeta);
    }
    if (data.containsKey('quantity_json')) {
      context.handle(
        _quantityJsonMeta,
        quantityJson.isAcceptableOrUnknown(
          data['quantity_json']!,
          _quantityJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityJsonMeta);
    }
    if (data.containsKey('tier')) {
      context.handle(
        _tierMeta,
        tier.isAcceptableOrUnknown(data['tier']!, _tierMeta),
      );
    } else if (isInserting) {
      context.missing(_tierMeta);
    }
    if (data.containsKey('hold_reason')) {
      context.handle(
        _holdReasonMeta,
        holdReason.isAcceptableOrUnknown(data['hold_reason']!, _holdReasonMeta),
      );
    }
    if (data.containsKey('merged')) {
      context.handle(
        _mergedMeta,
        merged.isAcceptableOrUnknown(data['merged']!, _mergedMeta),
      );
    } else if (isInserting) {
      context.missing(_mergedMeta);
    }
    if (data.containsKey('proof_ref')) {
      context.handle(
        _proofRefMeta,
        proofRef.isAcceptableOrUnknown(data['proof_ref']!, _proofRefMeta),
      );
    }
    if (data.containsKey('source_kind')) {
      context.handle(
        _sourceKindMeta,
        sourceKind.isAcceptableOrUnknown(data['source_kind']!, _sourceKindMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      activity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity'],
      ),
      startAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_at'],
      )!,
      endAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_at'],
      )!,
      quantityJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_json'],
      )!,
      tier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tier'],
      )!,
      holdReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hold_reason'],
      ),
      merged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}merged'],
      )!,
      proofRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proof_ref'],
      ),
      sourceKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_kind'],
      ),
    );
  }

  @override
  $CachedEventsTable createAlias(String alias) {
    return $CachedEventsTable(attachedDatabase, alias);
  }
}

class CachedEvent extends DataClass implements Insertable<CachedEvent> {
  final String id;
  final String kind;
  final String? activity;
  final String startAt;
  final String endAt;
  final String quantityJson;
  final String tier;
  final String? holdReason;
  final bool merged;
  final String? proofRef;
  final String? sourceKind;
  const CachedEvent({
    required this.id,
    required this.kind,
    this.activity,
    required this.startAt,
    required this.endAt,
    required this.quantityJson,
    required this.tier,
    this.holdReason,
    required this.merged,
    this.proofRef,
    this.sourceKind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || activity != null) {
      map['activity'] = Variable<String>(activity);
    }
    map['start_at'] = Variable<String>(startAt);
    map['end_at'] = Variable<String>(endAt);
    map['quantity_json'] = Variable<String>(quantityJson);
    map['tier'] = Variable<String>(tier);
    if (!nullToAbsent || holdReason != null) {
      map['hold_reason'] = Variable<String>(holdReason);
    }
    map['merged'] = Variable<bool>(merged);
    if (!nullToAbsent || proofRef != null) {
      map['proof_ref'] = Variable<String>(proofRef);
    }
    if (!nullToAbsent || sourceKind != null) {
      map['source_kind'] = Variable<String>(sourceKind);
    }
    return map;
  }

  CachedEventsCompanion toCompanion(bool nullToAbsent) {
    return CachedEventsCompanion(
      id: Value(id),
      kind: Value(kind),
      activity: activity == null && nullToAbsent
          ? const Value.absent()
          : Value(activity),
      startAt: Value(startAt),
      endAt: Value(endAt),
      quantityJson: Value(quantityJson),
      tier: Value(tier),
      holdReason: holdReason == null && nullToAbsent
          ? const Value.absent()
          : Value(holdReason),
      merged: Value(merged),
      proofRef: proofRef == null && nullToAbsent
          ? const Value.absent()
          : Value(proofRef),
      sourceKind: sourceKind == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceKind),
    );
  }

  factory CachedEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedEvent(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      activity: serializer.fromJson<String?>(json['activity']),
      startAt: serializer.fromJson<String>(json['startAt']),
      endAt: serializer.fromJson<String>(json['endAt']),
      quantityJson: serializer.fromJson<String>(json['quantityJson']),
      tier: serializer.fromJson<String>(json['tier']),
      holdReason: serializer.fromJson<String?>(json['holdReason']),
      merged: serializer.fromJson<bool>(json['merged']),
      proofRef: serializer.fromJson<String?>(json['proofRef']),
      sourceKind: serializer.fromJson<String?>(json['sourceKind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'activity': serializer.toJson<String?>(activity),
      'startAt': serializer.toJson<String>(startAt),
      'endAt': serializer.toJson<String>(endAt),
      'quantityJson': serializer.toJson<String>(quantityJson),
      'tier': serializer.toJson<String>(tier),
      'holdReason': serializer.toJson<String?>(holdReason),
      'merged': serializer.toJson<bool>(merged),
      'proofRef': serializer.toJson<String?>(proofRef),
      'sourceKind': serializer.toJson<String?>(sourceKind),
    };
  }

  CachedEvent copyWith({
    String? id,
    String? kind,
    Value<String?> activity = const Value.absent(),
    String? startAt,
    String? endAt,
    String? quantityJson,
    String? tier,
    Value<String?> holdReason = const Value.absent(),
    bool? merged,
    Value<String?> proofRef = const Value.absent(),
    Value<String?> sourceKind = const Value.absent(),
  }) => CachedEvent(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    activity: activity.present ? activity.value : this.activity,
    startAt: startAt ?? this.startAt,
    endAt: endAt ?? this.endAt,
    quantityJson: quantityJson ?? this.quantityJson,
    tier: tier ?? this.tier,
    holdReason: holdReason.present ? holdReason.value : this.holdReason,
    merged: merged ?? this.merged,
    proofRef: proofRef.present ? proofRef.value : this.proofRef,
    sourceKind: sourceKind.present ? sourceKind.value : this.sourceKind,
  );
  CachedEvent copyWithCompanion(CachedEventsCompanion data) {
    return CachedEvent(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      activity: data.activity.present ? data.activity.value : this.activity,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      endAt: data.endAt.present ? data.endAt.value : this.endAt,
      quantityJson: data.quantityJson.present
          ? data.quantityJson.value
          : this.quantityJson,
      tier: data.tier.present ? data.tier.value : this.tier,
      holdReason: data.holdReason.present
          ? data.holdReason.value
          : this.holdReason,
      merged: data.merged.present ? data.merged.value : this.merged,
      proofRef: data.proofRef.present ? data.proofRef.value : this.proofRef,
      sourceKind: data.sourceKind.present
          ? data.sourceKind.value
          : this.sourceKind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedEvent(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('activity: $activity, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('quantityJson: $quantityJson, ')
          ..write('tier: $tier, ')
          ..write('holdReason: $holdReason, ')
          ..write('merged: $merged, ')
          ..write('proofRef: $proofRef, ')
          ..write('sourceKind: $sourceKind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    activity,
    startAt,
    endAt,
    quantityJson,
    tier,
    holdReason,
    merged,
    proofRef,
    sourceKind,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedEvent &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.activity == this.activity &&
          other.startAt == this.startAt &&
          other.endAt == this.endAt &&
          other.quantityJson == this.quantityJson &&
          other.tier == this.tier &&
          other.holdReason == this.holdReason &&
          other.merged == this.merged &&
          other.proofRef == this.proofRef &&
          other.sourceKind == this.sourceKind);
}

class CachedEventsCompanion extends UpdateCompanion<CachedEvent> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String?> activity;
  final Value<String> startAt;
  final Value<String> endAt;
  final Value<String> quantityJson;
  final Value<String> tier;
  final Value<String?> holdReason;
  final Value<bool> merged;
  final Value<String?> proofRef;
  final Value<String?> sourceKind;
  final Value<int> rowid;
  const CachedEventsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.activity = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
    this.quantityJson = const Value.absent(),
    this.tier = const Value.absent(),
    this.holdReason = const Value.absent(),
    this.merged = const Value.absent(),
    this.proofRef = const Value.absent(),
    this.sourceKind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedEventsCompanion.insert({
    required String id,
    required String kind,
    this.activity = const Value.absent(),
    required String startAt,
    required String endAt,
    required String quantityJson,
    required String tier,
    this.holdReason = const Value.absent(),
    required bool merged,
    this.proofRef = const Value.absent(),
    this.sourceKind = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       startAt = Value(startAt),
       endAt = Value(endAt),
       quantityJson = Value(quantityJson),
       tier = Value(tier),
       merged = Value(merged);
  static Insertable<CachedEvent> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? activity,
    Expression<String>? startAt,
    Expression<String>? endAt,
    Expression<String>? quantityJson,
    Expression<String>? tier,
    Expression<String>? holdReason,
    Expression<bool>? merged,
    Expression<String>? proofRef,
    Expression<String>? sourceKind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (activity != null) 'activity': activity,
      if (startAt != null) 'start_at': startAt,
      if (endAt != null) 'end_at': endAt,
      if (quantityJson != null) 'quantity_json': quantityJson,
      if (tier != null) 'tier': tier,
      if (holdReason != null) 'hold_reason': holdReason,
      if (merged != null) 'merged': merged,
      if (proofRef != null) 'proof_ref': proofRef,
      if (sourceKind != null) 'source_kind': sourceKind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String?>? activity,
    Value<String>? startAt,
    Value<String>? endAt,
    Value<String>? quantityJson,
    Value<String>? tier,
    Value<String?>? holdReason,
    Value<bool>? merged,
    Value<String?>? proofRef,
    Value<String?>? sourceKind,
    Value<int>? rowid,
  }) {
    return CachedEventsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      activity: activity ?? this.activity,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      quantityJson: quantityJson ?? this.quantityJson,
      tier: tier ?? this.tier,
      holdReason: holdReason ?? this.holdReason,
      merged: merged ?? this.merged,
      proofRef: proofRef ?? this.proofRef,
      sourceKind: sourceKind ?? this.sourceKind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (activity.present) {
      map['activity'] = Variable<String>(activity.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<String>(startAt.value);
    }
    if (endAt.present) {
      map['end_at'] = Variable<String>(endAt.value);
    }
    if (quantityJson.present) {
      map['quantity_json'] = Variable<String>(quantityJson.value);
    }
    if (tier.present) {
      map['tier'] = Variable<String>(tier.value);
    }
    if (holdReason.present) {
      map['hold_reason'] = Variable<String>(holdReason.value);
    }
    if (merged.present) {
      map['merged'] = Variable<bool>(merged.value);
    }
    if (proofRef.present) {
      map['proof_ref'] = Variable<String>(proofRef.value);
    }
    if (sourceKind.present) {
      map['source_kind'] = Variable<String>(sourceKind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedEventsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('activity: $activity, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('quantityJson: $quantityJson, ')
          ..write('tier: $tier, ')
          ..write('holdReason: $holdReason, ')
          ..write('merged: $merged, ')
          ..write('proofRef: $proofRef, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedLedgerTable extends CachedLedger
    with TableInfo<$CachedLedgerTable, CachedLedgerData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedLedgerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<int> rowId = GeneratedColumn<int>(
    'row_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skillIdMeta = const VerificationMeta(
    'skillId',
  );
  @override
  late final GeneratedColumn<String> skillId = GeneratedColumn<String>(
    'skill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effXpMeta = const VerificationMeta('effXp');
  @override
  late final GeneratedColumn<double> effXp = GeneratedColumn<double>(
    'eff_xp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _awardedXpMeta = const VerificationMeta(
    'awardedXp',
  );
  @override
  late final GeneratedColumn<double> awardedXp = GeneratedColumn<double>(
    'awarded_xp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ghostXpMeta = const VerificationMeta(
    'ghostXp',
  );
  @override
  late final GeneratedColumn<double> ghostXp = GeneratedColumn<double>(
    'ghost_xp',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    rowId,
    eventId,
    skillId,
    day,
    effXp,
    awardedXp,
    ghostXp,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_ledger';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedLedgerData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('skill_id')) {
      context.handle(
        _skillIdMeta,
        skillId.isAcceptableOrUnknown(data['skill_id']!, _skillIdMeta),
      );
    } else if (isInserting) {
      context.missing(_skillIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('eff_xp')) {
      context.handle(
        _effXpMeta,
        effXp.isAcceptableOrUnknown(data['eff_xp']!, _effXpMeta),
      );
    } else if (isInserting) {
      context.missing(_effXpMeta);
    }
    if (data.containsKey('awarded_xp')) {
      context.handle(
        _awardedXpMeta,
        awardedXp.isAcceptableOrUnknown(data['awarded_xp']!, _awardedXpMeta),
      );
    } else if (isInserting) {
      context.missing(_awardedXpMeta);
    }
    if (data.containsKey('ghost_xp')) {
      context.handle(
        _ghostXpMeta,
        ghostXp.isAcceptableOrUnknown(data['ghost_xp']!, _ghostXpMeta),
      );
    } else if (isInserting) {
      context.missing(_ghostXpMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rowId};
  @override
  CachedLedgerData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedLedgerData(
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
      skillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      effXp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}eff_xp'],
      )!,
      awardedXp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}awarded_xp'],
      )!,
      ghostXp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ghost_xp'],
      )!,
    );
  }

  @override
  $CachedLedgerTable createAlias(String alias) {
    return $CachedLedgerTable(attachedDatabase, alias);
  }
}

class CachedLedgerData extends DataClass
    implements Insertable<CachedLedgerData> {
  final int rowId;
  final String? eventId;
  final String skillId;
  final String day;
  final double effXp;
  final double awardedXp;
  final double ghostXp;
  const CachedLedgerData({
    required this.rowId,
    this.eventId,
    required this.skillId,
    required this.day,
    required this.effXp,
    required this.awardedXp,
    required this.ghostXp,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['row_id'] = Variable<int>(rowId);
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    map['skill_id'] = Variable<String>(skillId);
    map['day'] = Variable<String>(day);
    map['eff_xp'] = Variable<double>(effXp);
    map['awarded_xp'] = Variable<double>(awardedXp);
    map['ghost_xp'] = Variable<double>(ghostXp);
    return map;
  }

  CachedLedgerCompanion toCompanion(bool nullToAbsent) {
    return CachedLedgerCompanion(
      rowId: Value(rowId),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      skillId: Value(skillId),
      day: Value(day),
      effXp: Value(effXp),
      awardedXp: Value(awardedXp),
      ghostXp: Value(ghostXp),
    );
  }

  factory CachedLedgerData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedLedgerData(
      rowId: serializer.fromJson<int>(json['rowId']),
      eventId: serializer.fromJson<String?>(json['eventId']),
      skillId: serializer.fromJson<String>(json['skillId']),
      day: serializer.fromJson<String>(json['day']),
      effXp: serializer.fromJson<double>(json['effXp']),
      awardedXp: serializer.fromJson<double>(json['awardedXp']),
      ghostXp: serializer.fromJson<double>(json['ghostXp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rowId': serializer.toJson<int>(rowId),
      'eventId': serializer.toJson<String?>(eventId),
      'skillId': serializer.toJson<String>(skillId),
      'day': serializer.toJson<String>(day),
      'effXp': serializer.toJson<double>(effXp),
      'awardedXp': serializer.toJson<double>(awardedXp),
      'ghostXp': serializer.toJson<double>(ghostXp),
    };
  }

  CachedLedgerData copyWith({
    int? rowId,
    Value<String?> eventId = const Value.absent(),
    String? skillId,
    String? day,
    double? effXp,
    double? awardedXp,
    double? ghostXp,
  }) => CachedLedgerData(
    rowId: rowId ?? this.rowId,
    eventId: eventId.present ? eventId.value : this.eventId,
    skillId: skillId ?? this.skillId,
    day: day ?? this.day,
    effXp: effXp ?? this.effXp,
    awardedXp: awardedXp ?? this.awardedXp,
    ghostXp: ghostXp ?? this.ghostXp,
  );
  CachedLedgerData copyWithCompanion(CachedLedgerCompanion data) {
    return CachedLedgerData(
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      skillId: data.skillId.present ? data.skillId.value : this.skillId,
      day: data.day.present ? data.day.value : this.day,
      effXp: data.effXp.present ? data.effXp.value : this.effXp,
      awardedXp: data.awardedXp.present ? data.awardedXp.value : this.awardedXp,
      ghostXp: data.ghostXp.present ? data.ghostXp.value : this.ghostXp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedLedgerData(')
          ..write('rowId: $rowId, ')
          ..write('eventId: $eventId, ')
          ..write('skillId: $skillId, ')
          ..write('day: $day, ')
          ..write('effXp: $effXp, ')
          ..write('awardedXp: $awardedXp, ')
          ..write('ghostXp: $ghostXp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(rowId, eventId, skillId, day, effXp, awardedXp, ghostXp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedLedgerData &&
          other.rowId == this.rowId &&
          other.eventId == this.eventId &&
          other.skillId == this.skillId &&
          other.day == this.day &&
          other.effXp == this.effXp &&
          other.awardedXp == this.awardedXp &&
          other.ghostXp == this.ghostXp);
}

class CachedLedgerCompanion extends UpdateCompanion<CachedLedgerData> {
  final Value<int> rowId;
  final Value<String?> eventId;
  final Value<String> skillId;
  final Value<String> day;
  final Value<double> effXp;
  final Value<double> awardedXp;
  final Value<double> ghostXp;
  const CachedLedgerCompanion({
    this.rowId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.skillId = const Value.absent(),
    this.day = const Value.absent(),
    this.effXp = const Value.absent(),
    this.awardedXp = const Value.absent(),
    this.ghostXp = const Value.absent(),
  });
  CachedLedgerCompanion.insert({
    this.rowId = const Value.absent(),
    this.eventId = const Value.absent(),
    required String skillId,
    required String day,
    required double effXp,
    required double awardedXp,
    required double ghostXp,
  }) : skillId = Value(skillId),
       day = Value(day),
       effXp = Value(effXp),
       awardedXp = Value(awardedXp),
       ghostXp = Value(ghostXp);
  static Insertable<CachedLedgerData> custom({
    Expression<int>? rowId,
    Expression<String>? eventId,
    Expression<String>? skillId,
    Expression<String>? day,
    Expression<double>? effXp,
    Expression<double>? awardedXp,
    Expression<double>? ghostXp,
  }) {
    return RawValuesInsertable({
      if (rowId != null) 'row_id': rowId,
      if (eventId != null) 'event_id': eventId,
      if (skillId != null) 'skill_id': skillId,
      if (day != null) 'day': day,
      if (effXp != null) 'eff_xp': effXp,
      if (awardedXp != null) 'awarded_xp': awardedXp,
      if (ghostXp != null) 'ghost_xp': ghostXp,
    });
  }

  CachedLedgerCompanion copyWith({
    Value<int>? rowId,
    Value<String?>? eventId,
    Value<String>? skillId,
    Value<String>? day,
    Value<double>? effXp,
    Value<double>? awardedXp,
    Value<double>? ghostXp,
  }) {
    return CachedLedgerCompanion(
      rowId: rowId ?? this.rowId,
      eventId: eventId ?? this.eventId,
      skillId: skillId ?? this.skillId,
      day: day ?? this.day,
      effXp: effXp ?? this.effXp,
      awardedXp: awardedXp ?? this.awardedXp,
      ghostXp: ghostXp ?? this.ghostXp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rowId.present) {
      map['row_id'] = Variable<int>(rowId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (skillId.present) {
      map['skill_id'] = Variable<String>(skillId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (effXp.present) {
      map['eff_xp'] = Variable<double>(effXp.value);
    }
    if (awardedXp.present) {
      map['awarded_xp'] = Variable<double>(awardedXp.value);
    }
    if (ghostXp.present) {
      map['ghost_xp'] = Variable<double>(ghostXp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedLedgerCompanion(')
          ..write('rowId: $rowId, ')
          ..write('eventId: $eventId, ')
          ..write('skillId: $skillId, ')
          ..write('day: $day, ')
          ..write('effXp: $effXp, ')
          ..write('awardedXp: $awardedXp, ')
          ..write('ghostXp: $ghostXp')
          ..write(')'))
        .toString();
  }
}

class $CachedHabitsTable extends CachedHabits
    with TableInfo<$CachedHabitsTable, CachedHabit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedHabitsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _verifiedMeta = const VerificationMeta(
    'verified',
  );
  @override
  late final GeneratedColumn<bool> verified = GeneratedColumn<bool>(
    'verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("verified" IN (0, 1))',
    ),
  );
  static const VerificationMeta _ruleJsonMeta = const VerificationMeta(
    'ruleJson',
  );
  @override
  late final GeneratedColumn<String> ruleJson = GeneratedColumn<String>(
    'rule_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekdaysJsonMeta = const VerificationMeta(
    'weekdaysJson',
  );
  @override
  late final GeneratedColumn<String> weekdaysJson = GeneratedColumn<String>(
    'weekdays_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    verified,
    ruleJson,
    weekdaysJson,
    createdOn,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_habits';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedHabit> instance, {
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
    if (data.containsKey('verified')) {
      context.handle(
        _verifiedMeta,
        verified.isAcceptableOrUnknown(data['verified']!, _verifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_verifiedMeta);
    }
    if (data.containsKey('rule_json')) {
      context.handle(
        _ruleJsonMeta,
        ruleJson.isAcceptableOrUnknown(data['rule_json']!, _ruleJsonMeta),
      );
    }
    if (data.containsKey('weekdays_json')) {
      context.handle(
        _weekdaysJsonMeta,
        weekdaysJson.isAcceptableOrUnknown(
          data['weekdays_json']!,
          _weekdaysJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weekdaysJsonMeta);
    }
    if (data.containsKey('created_on')) {
      context.handle(
        _createdOnMeta,
        createdOn.isAcceptableOrUnknown(data['created_on']!, _createdOnMeta),
      );
    } else if (isInserting) {
      context.missing(_createdOnMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    } else if (isInserting) {
      context.missing(_archivedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedHabit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedHabit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      verified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}verified'],
      )!,
      ruleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_json'],
      ),
      weekdaysJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weekdays_json'],
      )!,
      createdOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_on'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $CachedHabitsTable createAlias(String alias) {
    return $CachedHabitsTable(attachedDatabase, alias);
  }
}

class CachedHabit extends DataClass implements Insertable<CachedHabit> {
  final String id;
  final String name;
  final bool verified;
  final String? ruleJson;
  final String weekdaysJson;
  final String createdOn;
  final bool archived;
  const CachedHabit({
    required this.id,
    required this.name,
    required this.verified,
    this.ruleJson,
    required this.weekdaysJson,
    required this.createdOn,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['verified'] = Variable<bool>(verified);
    if (!nullToAbsent || ruleJson != null) {
      map['rule_json'] = Variable<String>(ruleJson);
    }
    map['weekdays_json'] = Variable<String>(weekdaysJson);
    map['created_on'] = Variable<String>(createdOn);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  CachedHabitsCompanion toCompanion(bool nullToAbsent) {
    return CachedHabitsCompanion(
      id: Value(id),
      name: Value(name),
      verified: Value(verified),
      ruleJson: ruleJson == null && nullToAbsent
          ? const Value.absent()
          : Value(ruleJson),
      weekdaysJson: Value(weekdaysJson),
      createdOn: Value(createdOn),
      archived: Value(archived),
    );
  }

  factory CachedHabit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedHabit(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      verified: serializer.fromJson<bool>(json['verified']),
      ruleJson: serializer.fromJson<String?>(json['ruleJson']),
      weekdaysJson: serializer.fromJson<String>(json['weekdaysJson']),
      createdOn: serializer.fromJson<String>(json['createdOn']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'verified': serializer.toJson<bool>(verified),
      'ruleJson': serializer.toJson<String?>(ruleJson),
      'weekdaysJson': serializer.toJson<String>(weekdaysJson),
      'createdOn': serializer.toJson<String>(createdOn),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  CachedHabit copyWith({
    String? id,
    String? name,
    bool? verified,
    Value<String?> ruleJson = const Value.absent(),
    String? weekdaysJson,
    String? createdOn,
    bool? archived,
  }) => CachedHabit(
    id: id ?? this.id,
    name: name ?? this.name,
    verified: verified ?? this.verified,
    ruleJson: ruleJson.present ? ruleJson.value : this.ruleJson,
    weekdaysJson: weekdaysJson ?? this.weekdaysJson,
    createdOn: createdOn ?? this.createdOn,
    archived: archived ?? this.archived,
  );
  CachedHabit copyWithCompanion(CachedHabitsCompanion data) {
    return CachedHabit(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      verified: data.verified.present ? data.verified.value : this.verified,
      ruleJson: data.ruleJson.present ? data.ruleJson.value : this.ruleJson,
      weekdaysJson: data.weekdaysJson.present
          ? data.weekdaysJson.value
          : this.weekdaysJson,
      createdOn: data.createdOn.present ? data.createdOn.value : this.createdOn,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedHabit(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('verified: $verified, ')
          ..write('ruleJson: $ruleJson, ')
          ..write('weekdaysJson: $weekdaysJson, ')
          ..write('createdOn: $createdOn, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    verified,
    ruleJson,
    weekdaysJson,
    createdOn,
    archived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedHabit &&
          other.id == this.id &&
          other.name == this.name &&
          other.verified == this.verified &&
          other.ruleJson == this.ruleJson &&
          other.weekdaysJson == this.weekdaysJson &&
          other.createdOn == this.createdOn &&
          other.archived == this.archived);
}

class CachedHabitsCompanion extends UpdateCompanion<CachedHabit> {
  final Value<String> id;
  final Value<String> name;
  final Value<bool> verified;
  final Value<String?> ruleJson;
  final Value<String> weekdaysJson;
  final Value<String> createdOn;
  final Value<bool> archived;
  final Value<int> rowid;
  const CachedHabitsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.verified = const Value.absent(),
    this.ruleJson = const Value.absent(),
    this.weekdaysJson = const Value.absent(),
    this.createdOn = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedHabitsCompanion.insert({
    required String id,
    required String name,
    required bool verified,
    this.ruleJson = const Value.absent(),
    required String weekdaysJson,
    required String createdOn,
    required bool archived,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       verified = Value(verified),
       weekdaysJson = Value(weekdaysJson),
       createdOn = Value(createdOn),
       archived = Value(archived);
  static Insertable<CachedHabit> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? verified,
    Expression<String>? ruleJson,
    Expression<String>? weekdaysJson,
    Expression<String>? createdOn,
    Expression<bool>? archived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (verified != null) 'verified': verified,
      if (ruleJson != null) 'rule_json': ruleJson,
      if (weekdaysJson != null) 'weekdays_json': weekdaysJson,
      if (createdOn != null) 'created_on': createdOn,
      if (archived != null) 'archived': archived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedHabitsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<bool>? verified,
    Value<String?>? ruleJson,
    Value<String>? weekdaysJson,
    Value<String>? createdOn,
    Value<bool>? archived,
    Value<int>? rowid,
  }) {
    return CachedHabitsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      verified: verified ?? this.verified,
      ruleJson: ruleJson ?? this.ruleJson,
      weekdaysJson: weekdaysJson ?? this.weekdaysJson,
      createdOn: createdOn ?? this.createdOn,
      archived: archived ?? this.archived,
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
    if (verified.present) {
      map['verified'] = Variable<bool>(verified.value);
    }
    if (ruleJson.present) {
      map['rule_json'] = Variable<String>(ruleJson.value);
    }
    if (weekdaysJson.present) {
      map['weekdays_json'] = Variable<String>(weekdaysJson.value);
    }
    if (createdOn.present) {
      map['created_on'] = Variable<String>(createdOn.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedHabitsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('verified: $verified, ')
          ..write('ruleJson: $ruleJson, ')
          ..write('weekdaysJson: $weekdaysJson, ')
          ..write('createdOn: $createdOn, ')
          ..write('archived: $archived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedHabitChecksTable extends CachedHabitChecks
    with TableInfo<$CachedHabitChecksTable, CachedHabitCheck> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedHabitChecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passedMeta = const VerificationMeta('passed');
  @override
  late final GeneratedColumn<bool> passed = GeneratedColumn<bool>(
    'passed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("passed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [habitId, date, passed, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_habit_checks';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedHabitCheck> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('passed')) {
      context.handle(
        _passedMeta,
        passed.isAcceptableOrUnknown(data['passed']!, _passedMeta),
      );
    } else if (isInserting) {
      context.missing(_passedMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {habitId, date};
  @override
  CachedHabitCheck map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedHabitCheck(
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habit_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      passed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}passed'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $CachedHabitChecksTable createAlias(String alias) {
    return $CachedHabitChecksTable(attachedDatabase, alias);
  }
}

class CachedHabitCheck extends DataClass
    implements Insertable<CachedHabitCheck> {
  final String habitId;
  final String date;
  final bool passed;
  final String source;
  const CachedHabitCheck({
    required this.habitId,
    required this.date,
    required this.passed,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['habit_id'] = Variable<String>(habitId);
    map['date'] = Variable<String>(date);
    map['passed'] = Variable<bool>(passed);
    map['source'] = Variable<String>(source);
    return map;
  }

  CachedHabitChecksCompanion toCompanion(bool nullToAbsent) {
    return CachedHabitChecksCompanion(
      habitId: Value(habitId),
      date: Value(date),
      passed: Value(passed),
      source: Value(source),
    );
  }

  factory CachedHabitCheck.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedHabitCheck(
      habitId: serializer.fromJson<String>(json['habitId']),
      date: serializer.fromJson<String>(json['date']),
      passed: serializer.fromJson<bool>(json['passed']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'habitId': serializer.toJson<String>(habitId),
      'date': serializer.toJson<String>(date),
      'passed': serializer.toJson<bool>(passed),
      'source': serializer.toJson<String>(source),
    };
  }

  CachedHabitCheck copyWith({
    String? habitId,
    String? date,
    bool? passed,
    String? source,
  }) => CachedHabitCheck(
    habitId: habitId ?? this.habitId,
    date: date ?? this.date,
    passed: passed ?? this.passed,
    source: source ?? this.source,
  );
  CachedHabitCheck copyWithCompanion(CachedHabitChecksCompanion data) {
    return CachedHabitCheck(
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      date: data.date.present ? data.date.value : this.date,
      passed: data.passed.present ? data.passed.value : this.passed,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedHabitCheck(')
          ..write('habitId: $habitId, ')
          ..write('date: $date, ')
          ..write('passed: $passed, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(habitId, date, passed, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedHabitCheck &&
          other.habitId == this.habitId &&
          other.date == this.date &&
          other.passed == this.passed &&
          other.source == this.source);
}

class CachedHabitChecksCompanion extends UpdateCompanion<CachedHabitCheck> {
  final Value<String> habitId;
  final Value<String> date;
  final Value<bool> passed;
  final Value<String> source;
  final Value<int> rowid;
  const CachedHabitChecksCompanion({
    this.habitId = const Value.absent(),
    this.date = const Value.absent(),
    this.passed = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedHabitChecksCompanion.insert({
    required String habitId,
    required String date,
    required bool passed,
    required String source,
    this.rowid = const Value.absent(),
  }) : habitId = Value(habitId),
       date = Value(date),
       passed = Value(passed),
       source = Value(source);
  static Insertable<CachedHabitCheck> custom({
    Expression<String>? habitId,
    Expression<String>? date,
    Expression<bool>? passed,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (habitId != null) 'habit_id': habitId,
      if (date != null) 'date': date,
      if (passed != null) 'passed': passed,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedHabitChecksCompanion copyWith({
    Value<String>? habitId,
    Value<String>? date,
    Value<bool>? passed,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return CachedHabitChecksCompanion(
      habitId: habitId ?? this.habitId,
      date: date ?? this.date,
      passed: passed ?? this.passed,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (passed.present) {
      map['passed'] = Variable<bool>(passed.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedHabitChecksCompanion(')
          ..write('habitId: $habitId, ')
          ..write('date: $date, ')
          ..write('passed: $passed, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedQuestsTable extends CachedQuests
    with TableInfo<$CachedQuestsTable, CachedQuest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedQuestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<String> periodStart = GeneratedColumn<String>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<String> periodEnd = GeneratedColumn<String>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paramsJsonMeta = const VerificationMeta(
    'paramsJson',
  );
  @override
  late final GeneratedColumn<String> paramsJson = GeneratedColumn<String>(
    'params_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<double> target = GeneratedColumn<double>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedOnMeta = const VerificationMeta(
    'completedOn',
  );
  @override
  late final GeneratedColumn<String> completedOn = GeneratedColumn<String>(
    'completed_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scope,
    periodStart,
    periodEnd,
    slot,
    type,
    title,
    paramsJson,
    target,
    progress,
    status,
    completedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_quests';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedQuest> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('params_json')) {
      context.handle(
        _paramsJsonMeta,
        paramsJson.isAcceptableOrUnknown(data['params_json']!, _paramsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_paramsJsonMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    } else if (isInserting) {
      context.missing(_progressMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('completed_on')) {
      context.handle(
        _completedOnMeta,
        completedOn.isAcceptableOrUnknown(
          data['completed_on']!,
          _completedOnMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedQuest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedQuest(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_end'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      paramsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}params_json'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      completedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_on'],
      ),
    );
  }

  @override
  $CachedQuestsTable createAlias(String alias) {
    return $CachedQuestsTable(attachedDatabase, alias);
  }
}

class CachedQuest extends DataClass implements Insertable<CachedQuest> {
  final String id;
  final String scope;
  final String periodStart;
  final String periodEnd;
  final int slot;
  final String type;
  final String title;
  final String paramsJson;
  final double target;
  final double progress;
  final String status;
  final String? completedOn;
  const CachedQuest({
    required this.id,
    required this.scope,
    required this.periodStart,
    required this.periodEnd,
    required this.slot,
    required this.type,
    required this.title,
    required this.paramsJson,
    required this.target,
    required this.progress,
    required this.status,
    this.completedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['scope'] = Variable<String>(scope);
    map['period_start'] = Variable<String>(periodStart);
    map['period_end'] = Variable<String>(periodEnd);
    map['slot'] = Variable<int>(slot);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    map['params_json'] = Variable<String>(paramsJson);
    map['target'] = Variable<double>(target);
    map['progress'] = Variable<double>(progress);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || completedOn != null) {
      map['completed_on'] = Variable<String>(completedOn);
    }
    return map;
  }

  CachedQuestsCompanion toCompanion(bool nullToAbsent) {
    return CachedQuestsCompanion(
      id: Value(id),
      scope: Value(scope),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      slot: Value(slot),
      type: Value(type),
      title: Value(title),
      paramsJson: Value(paramsJson),
      target: Value(target),
      progress: Value(progress),
      status: Value(status),
      completedOn: completedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(completedOn),
    );
  }

  factory CachedQuest.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedQuest(
      id: serializer.fromJson<String>(json['id']),
      scope: serializer.fromJson<String>(json['scope']),
      periodStart: serializer.fromJson<String>(json['periodStart']),
      periodEnd: serializer.fromJson<String>(json['periodEnd']),
      slot: serializer.fromJson<int>(json['slot']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      paramsJson: serializer.fromJson<String>(json['paramsJson']),
      target: serializer.fromJson<double>(json['target']),
      progress: serializer.fromJson<double>(json['progress']),
      status: serializer.fromJson<String>(json['status']),
      completedOn: serializer.fromJson<String?>(json['completedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scope': serializer.toJson<String>(scope),
      'periodStart': serializer.toJson<String>(periodStart),
      'periodEnd': serializer.toJson<String>(periodEnd),
      'slot': serializer.toJson<int>(slot),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'paramsJson': serializer.toJson<String>(paramsJson),
      'target': serializer.toJson<double>(target),
      'progress': serializer.toJson<double>(progress),
      'status': serializer.toJson<String>(status),
      'completedOn': serializer.toJson<String?>(completedOn),
    };
  }

  CachedQuest copyWith({
    String? id,
    String? scope,
    String? periodStart,
    String? periodEnd,
    int? slot,
    String? type,
    String? title,
    String? paramsJson,
    double? target,
    double? progress,
    String? status,
    Value<String?> completedOn = const Value.absent(),
  }) => CachedQuest(
    id: id ?? this.id,
    scope: scope ?? this.scope,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    slot: slot ?? this.slot,
    type: type ?? this.type,
    title: title ?? this.title,
    paramsJson: paramsJson ?? this.paramsJson,
    target: target ?? this.target,
    progress: progress ?? this.progress,
    status: status ?? this.status,
    completedOn: completedOn.present ? completedOn.value : this.completedOn,
  );
  CachedQuest copyWithCompanion(CachedQuestsCompanion data) {
    return CachedQuest(
      id: data.id.present ? data.id.value : this.id,
      scope: data.scope.present ? data.scope.value : this.scope,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      slot: data.slot.present ? data.slot.value : this.slot,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      paramsJson: data.paramsJson.present
          ? data.paramsJson.value
          : this.paramsJson,
      target: data.target.present ? data.target.value : this.target,
      progress: data.progress.present ? data.progress.value : this.progress,
      status: data.status.present ? data.status.value : this.status,
      completedOn: data.completedOn.present
          ? data.completedOn.value
          : this.completedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedQuest(')
          ..write('id: $id, ')
          ..write('scope: $scope, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('slot: $slot, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('paramsJson: $paramsJson, ')
          ..write('target: $target, ')
          ..write('progress: $progress, ')
          ..write('status: $status, ')
          ..write('completedOn: $completedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scope,
    periodStart,
    periodEnd,
    slot,
    type,
    title,
    paramsJson,
    target,
    progress,
    status,
    completedOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedQuest &&
          other.id == this.id &&
          other.scope == this.scope &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.slot == this.slot &&
          other.type == this.type &&
          other.title == this.title &&
          other.paramsJson == this.paramsJson &&
          other.target == this.target &&
          other.progress == this.progress &&
          other.status == this.status &&
          other.completedOn == this.completedOn);
}

class CachedQuestsCompanion extends UpdateCompanion<CachedQuest> {
  final Value<String> id;
  final Value<String> scope;
  final Value<String> periodStart;
  final Value<String> periodEnd;
  final Value<int> slot;
  final Value<String> type;
  final Value<String> title;
  final Value<String> paramsJson;
  final Value<double> target;
  final Value<double> progress;
  final Value<String> status;
  final Value<String?> completedOn;
  final Value<int> rowid;
  const CachedQuestsCompanion({
    this.id = const Value.absent(),
    this.scope = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.slot = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.paramsJson = const Value.absent(),
    this.target = const Value.absent(),
    this.progress = const Value.absent(),
    this.status = const Value.absent(),
    this.completedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedQuestsCompanion.insert({
    required String id,
    required String scope,
    required String periodStart,
    required String periodEnd,
    required int slot,
    required String type,
    required String title,
    required String paramsJson,
    required double target,
    required double progress,
    required String status,
    this.completedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       scope = Value(scope),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd),
       slot = Value(slot),
       type = Value(type),
       title = Value(title),
       paramsJson = Value(paramsJson),
       target = Value(target),
       progress = Value(progress),
       status = Value(status);
  static Insertable<CachedQuest> custom({
    Expression<String>? id,
    Expression<String>? scope,
    Expression<String>? periodStart,
    Expression<String>? periodEnd,
    Expression<int>? slot,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? paramsJson,
    Expression<double>? target,
    Expression<double>? progress,
    Expression<String>? status,
    Expression<String>? completedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scope != null) 'scope': scope,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (slot != null) 'slot': slot,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (paramsJson != null) 'params_json': paramsJson,
      if (target != null) 'target': target,
      if (progress != null) 'progress': progress,
      if (status != null) 'status': status,
      if (completedOn != null) 'completed_on': completedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedQuestsCompanion copyWith({
    Value<String>? id,
    Value<String>? scope,
    Value<String>? periodStart,
    Value<String>? periodEnd,
    Value<int>? slot,
    Value<String>? type,
    Value<String>? title,
    Value<String>? paramsJson,
    Value<double>? target,
    Value<double>? progress,
    Value<String>? status,
    Value<String?>? completedOn,
    Value<int>? rowid,
  }) {
    return CachedQuestsCompanion(
      id: id ?? this.id,
      scope: scope ?? this.scope,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      slot: slot ?? this.slot,
      type: type ?? this.type,
      title: title ?? this.title,
      paramsJson: paramsJson ?? this.paramsJson,
      target: target ?? this.target,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      completedOn: completedOn ?? this.completedOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<String>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<String>(periodEnd.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (paramsJson.present) {
      map['params_json'] = Variable<String>(paramsJson.value);
    }
    if (target.present) {
      map['target'] = Variable<double>(target.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedOn.present) {
      map['completed_on'] = Variable<String>(completedOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedQuestsCompanion(')
          ..write('id: $id, ')
          ..write('scope: $scope, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('slot: $slot, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('paramsJson: $paramsJson, ')
          ..write('target: $target, ')
          ..write('progress: $progress, ')
          ..write('status: $status, ')
          ..write('completedOn: $completedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedTodosTable extends CachedTodos
    with TableInfo<$CachedTodosTable, CachedTodo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedTodosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<String> size = GeneratedColumn<String>(
    'size',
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
  static const VerificationMeta _skillIdMeta = const VerificationMeta(
    'skillId',
  );
  @override
  late final GeneratedColumn<String> skillId = GeneratedColumn<String>(
    'skill_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkRuleJsonMeta = const VerificationMeta(
    'linkRuleJson',
  );
  @override
  late final GeneratedColumn<String> linkRuleJson = GeneratedColumn<String>(
    'link_rule_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueOnMeta = const VerificationMeta('dueOn');
  @override
  late final GeneratedColumn<String> dueOn = GeneratedColumn<String>(
    'due_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneAtMeta = const VerificationMeta('doneAt');
  @override
  late final GeneratedColumn<String> doneAt = GeneratedColumn<String>(
    'done_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
    title,
    category,
    size,
    kind,
    skillId,
    linkRuleJson,
    dueOn,
    doneAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_todos';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedTodo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('skill_id')) {
      context.handle(
        _skillIdMeta,
        skillId.isAcceptableOrUnknown(data['skill_id']!, _skillIdMeta),
      );
    }
    if (data.containsKey('link_rule_json')) {
      context.handle(
        _linkRuleJsonMeta,
        linkRuleJson.isAcceptableOrUnknown(
          data['link_rule_json']!,
          _linkRuleJsonMeta,
        ),
      );
    }
    if (data.containsKey('due_on')) {
      context.handle(
        _dueOnMeta,
        dueOn.isAcceptableOrUnknown(data['due_on']!, _dueOnMeta),
      );
    }
    if (data.containsKey('done_at')) {
      context.handle(
        _doneAtMeta,
        doneAt.isAcceptableOrUnknown(data['done_at']!, _doneAtMeta),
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
  CachedTodo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedTodo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}size'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      skillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_id'],
      ),
      linkRuleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link_rule_json'],
      ),
      dueOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_on'],
      ),
      doneAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}done_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CachedTodosTable createAlias(String alias) {
    return $CachedTodosTable(attachedDatabase, alias);
  }
}

class CachedTodo extends DataClass implements Insertable<CachedTodo> {
  final String id;
  final String title;
  final String category;
  final String size;
  final String kind;
  final String? skillId;
  final String? linkRuleJson;
  final String? dueOn;
  final String? doneAt;
  final String createdAt;
  const CachedTodo({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.kind,
    this.skillId,
    this.linkRuleJson,
    this.dueOn,
    this.doneAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['size'] = Variable<String>(size);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || skillId != null) {
      map['skill_id'] = Variable<String>(skillId);
    }
    if (!nullToAbsent || linkRuleJson != null) {
      map['link_rule_json'] = Variable<String>(linkRuleJson);
    }
    if (!nullToAbsent || dueOn != null) {
      map['due_on'] = Variable<String>(dueOn);
    }
    if (!nullToAbsent || doneAt != null) {
      map['done_at'] = Variable<String>(doneAt);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  CachedTodosCompanion toCompanion(bool nullToAbsent) {
    return CachedTodosCompanion(
      id: Value(id),
      title: Value(title),
      category: Value(category),
      size: Value(size),
      kind: Value(kind),
      skillId: skillId == null && nullToAbsent
          ? const Value.absent()
          : Value(skillId),
      linkRuleJson: linkRuleJson == null && nullToAbsent
          ? const Value.absent()
          : Value(linkRuleJson),
      dueOn: dueOn == null && nullToAbsent
          ? const Value.absent()
          : Value(dueOn),
      doneAt: doneAt == null && nullToAbsent
          ? const Value.absent()
          : Value(doneAt),
      createdAt: Value(createdAt),
    );
  }

  factory CachedTodo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedTodo(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      size: serializer.fromJson<String>(json['size']),
      kind: serializer.fromJson<String>(json['kind']),
      skillId: serializer.fromJson<String?>(json['skillId']),
      linkRuleJson: serializer.fromJson<String?>(json['linkRuleJson']),
      dueOn: serializer.fromJson<String?>(json['dueOn']),
      doneAt: serializer.fromJson<String?>(json['doneAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'size': serializer.toJson<String>(size),
      'kind': serializer.toJson<String>(kind),
      'skillId': serializer.toJson<String?>(skillId),
      'linkRuleJson': serializer.toJson<String?>(linkRuleJson),
      'dueOn': serializer.toJson<String?>(dueOn),
      'doneAt': serializer.toJson<String?>(doneAt),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  CachedTodo copyWith({
    String? id,
    String? title,
    String? category,
    String? size,
    String? kind,
    Value<String?> skillId = const Value.absent(),
    Value<String?> linkRuleJson = const Value.absent(),
    Value<String?> dueOn = const Value.absent(),
    Value<String?> doneAt = const Value.absent(),
    String? createdAt,
  }) => CachedTodo(
    id: id ?? this.id,
    title: title ?? this.title,
    category: category ?? this.category,
    size: size ?? this.size,
    kind: kind ?? this.kind,
    skillId: skillId.present ? skillId.value : this.skillId,
    linkRuleJson: linkRuleJson.present ? linkRuleJson.value : this.linkRuleJson,
    dueOn: dueOn.present ? dueOn.value : this.dueOn,
    doneAt: doneAt.present ? doneAt.value : this.doneAt,
    createdAt: createdAt ?? this.createdAt,
  );
  CachedTodo copyWithCompanion(CachedTodosCompanion data) {
    return CachedTodo(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      size: data.size.present ? data.size.value : this.size,
      kind: data.kind.present ? data.kind.value : this.kind,
      skillId: data.skillId.present ? data.skillId.value : this.skillId,
      linkRuleJson: data.linkRuleJson.present
          ? data.linkRuleJson.value
          : this.linkRuleJson,
      dueOn: data.dueOn.present ? data.dueOn.value : this.dueOn,
      doneAt: data.doneAt.present ? data.doneAt.value : this.doneAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedTodo(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('size: $size, ')
          ..write('kind: $kind, ')
          ..write('skillId: $skillId, ')
          ..write('linkRuleJson: $linkRuleJson, ')
          ..write('dueOn: $dueOn, ')
          ..write('doneAt: $doneAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    category,
    size,
    kind,
    skillId,
    linkRuleJson,
    dueOn,
    doneAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedTodo &&
          other.id == this.id &&
          other.title == this.title &&
          other.category == this.category &&
          other.size == this.size &&
          other.kind == this.kind &&
          other.skillId == this.skillId &&
          other.linkRuleJson == this.linkRuleJson &&
          other.dueOn == this.dueOn &&
          other.doneAt == this.doneAt &&
          other.createdAt == this.createdAt);
}

class CachedTodosCompanion extends UpdateCompanion<CachedTodo> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> category;
  final Value<String> size;
  final Value<String> kind;
  final Value<String?> skillId;
  final Value<String?> linkRuleJson;
  final Value<String?> dueOn;
  final Value<String?> doneAt;
  final Value<String> createdAt;
  final Value<int> rowid;
  const CachedTodosCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.size = const Value.absent(),
    this.kind = const Value.absent(),
    this.skillId = const Value.absent(),
    this.linkRuleJson = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedTodosCompanion.insert({
    required String id,
    required String title,
    required String category,
    required String size,
    required String kind,
    this.skillId = const Value.absent(),
    this.linkRuleJson = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.doneAt = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       category = Value(category),
       size = Value(size),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<CachedTodo> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? category,
    Expression<String>? size,
    Expression<String>? kind,
    Expression<String>? skillId,
    Expression<String>? linkRuleJson,
    Expression<String>? dueOn,
    Expression<String>? doneAt,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (size != null) 'size': size,
      if (kind != null) 'kind': kind,
      if (skillId != null) 'skill_id': skillId,
      if (linkRuleJson != null) 'link_rule_json': linkRuleJson,
      if (dueOn != null) 'due_on': dueOn,
      if (doneAt != null) 'done_at': doneAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedTodosCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? category,
    Value<String>? size,
    Value<String>? kind,
    Value<String?>? skillId,
    Value<String?>? linkRuleJson,
    Value<String?>? dueOn,
    Value<String?>? doneAt,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return CachedTodosCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      size: size ?? this.size,
      kind: kind ?? this.kind,
      skillId: skillId ?? this.skillId,
      linkRuleJson: linkRuleJson ?? this.linkRuleJson,
      dueOn: dueOn ?? this.dueOn,
      doneAt: doneAt ?? this.doneAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (size.present) {
      map['size'] = Variable<String>(size.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (skillId.present) {
      map['skill_id'] = Variable<String>(skillId.value);
    }
    if (linkRuleJson.present) {
      map['link_rule_json'] = Variable<String>(linkRuleJson.value);
    }
    if (dueOn.present) {
      map['due_on'] = Variable<String>(dueOn.value);
    }
    if (doneAt.present) {
      map['done_at'] = Variable<String>(doneAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedTodosCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('size: $size, ')
          ..write('kind: $kind, ')
          ..write('skillId: $skillId, ')
          ..write('linkRuleJson: $linkRuleJson, ')
          ..write('dueOn: $dueOn, ')
          ..write('doneAt: $doneAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedOnboardingTable extends CachedOnboarding
    with TableInfo<$CachedOnboardingTable, CachedOnboardingData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedOnboardingTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarJsonMeta = const VerificationMeta(
    'avatarJson',
  );
  @override
  late final GeneratedColumn<String> avatarJson = GeneratedColumn<String>(
    'avatar_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusGoalsJsonMeta = const VerificationMeta(
    'focusGoalsJson',
  );
  @override
  late final GeneratedColumn<String> focusGoalsJson = GeneratedColumn<String>(
    'focus_goals_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetClassIdMeta = const VerificationMeta(
    'targetClassId',
  );
  @override
  late final GeneratedColumn<String> targetClassId = GeneratedColumn<String>(
    'target_class_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prologueCompletedAtMeta =
      const VerificationMeta('prologueCompletedAt');
  @override
  late final GeneratedColumn<String> prologueCompletedAt =
      GeneratedColumn<String>(
        'prologue_completed_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _trainingStartedAtMeta = const VerificationMeta(
    'trainingStartedAt',
  );
  @override
  late final GeneratedColumn<String> trainingStartedAt =
      GeneratedColumn<String>(
        'training_started_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _trainingBeforeJsonMeta =
      const VerificationMeta('trainingBeforeJson');
  @override
  late final GeneratedColumn<String> trainingBeforeJson =
      GeneratedColumn<String>(
        'training_before_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _trainingFinishedAtMeta =
      const VerificationMeta('trainingFinishedAt');
  @override
  late final GeneratedColumn<String> trainingFinishedAt =
      GeneratedColumn<String>(
        'training_finished_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _trainingDismissedAtMeta =
      const VerificationMeta('trainingDismissedAt');
  @override
  late final GeneratedColumn<String> trainingDismissedAt =
      GeneratedColumn<String>(
        'training_dismissed_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _classesJsonMeta = const VerificationMeta(
    'classesJson',
  );
  @override
  late final GeneratedColumn<String> classesJson = GeneratedColumn<String>(
    'classes_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mainClassIdMeta = const VerificationMeta(
    'mainClassId',
  );
  @override
  late final GeneratedColumn<String> mainClassId = GeneratedColumn<String>(
    'main_class_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayedTitleMeta = const VerificationMeta(
    'displayedTitle',
  );
  @override
  late final GeneratedColumn<String> displayedTitle = GeneratedColumn<String>(
    'displayed_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    avatarJson,
    focusGoalsJson,
    targetClassId,
    prologueCompletedAt,
    trainingStartedAt,
    trainingBeforeJson,
    trainingFinishedAt,
    trainingDismissedAt,
    classesJson,
    mainClassId,
    displayedTitle,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_onboarding';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedOnboardingData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('avatar_json')) {
      context.handle(
        _avatarJsonMeta,
        avatarJson.isAcceptableOrUnknown(data['avatar_json']!, _avatarJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_avatarJsonMeta);
    }
    if (data.containsKey('focus_goals_json')) {
      context.handle(
        _focusGoalsJsonMeta,
        focusGoalsJson.isAcceptableOrUnknown(
          data['focus_goals_json']!,
          _focusGoalsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_focusGoalsJsonMeta);
    }
    if (data.containsKey('target_class_id')) {
      context.handle(
        _targetClassIdMeta,
        targetClassId.isAcceptableOrUnknown(
          data['target_class_id']!,
          _targetClassIdMeta,
        ),
      );
    }
    if (data.containsKey('prologue_completed_at')) {
      context.handle(
        _prologueCompletedAtMeta,
        prologueCompletedAt.isAcceptableOrUnknown(
          data['prologue_completed_at']!,
          _prologueCompletedAtMeta,
        ),
      );
    }
    if (data.containsKey('training_started_at')) {
      context.handle(
        _trainingStartedAtMeta,
        trainingStartedAt.isAcceptableOrUnknown(
          data['training_started_at']!,
          _trainingStartedAtMeta,
        ),
      );
    }
    if (data.containsKey('training_before_json')) {
      context.handle(
        _trainingBeforeJsonMeta,
        trainingBeforeJson.isAcceptableOrUnknown(
          data['training_before_json']!,
          _trainingBeforeJsonMeta,
        ),
      );
    }
    if (data.containsKey('training_finished_at')) {
      context.handle(
        _trainingFinishedAtMeta,
        trainingFinishedAt.isAcceptableOrUnknown(
          data['training_finished_at']!,
          _trainingFinishedAtMeta,
        ),
      );
    }
    if (data.containsKey('training_dismissed_at')) {
      context.handle(
        _trainingDismissedAtMeta,
        trainingDismissedAt.isAcceptableOrUnknown(
          data['training_dismissed_at']!,
          _trainingDismissedAtMeta,
        ),
      );
    }
    if (data.containsKey('classes_json')) {
      context.handle(
        _classesJsonMeta,
        classesJson.isAcceptableOrUnknown(
          data['classes_json']!,
          _classesJsonMeta,
        ),
      );
    }
    if (data.containsKey('main_class_id')) {
      context.handle(
        _mainClassIdMeta,
        mainClassId.isAcceptableOrUnknown(
          data['main_class_id']!,
          _mainClassIdMeta,
        ),
      );
    }
    if (data.containsKey('displayed_title')) {
      context.handle(
        _displayedTitleMeta,
        displayedTitle.isAcceptableOrUnknown(
          data['displayed_title']!,
          _displayedTitleMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedOnboardingData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedOnboardingData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      avatarJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_json'],
      )!,
      focusGoalsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus_goals_json'],
      )!,
      targetClassId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_class_id'],
      ),
      prologueCompletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prologue_completed_at'],
      ),
      trainingStartedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}training_started_at'],
      ),
      trainingBeforeJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}training_before_json'],
      ),
      trainingFinishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}training_finished_at'],
      ),
      trainingDismissedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}training_dismissed_at'],
      ),
      classesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}classes_json'],
      ),
      mainClassId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}main_class_id'],
      ),
      displayedTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}displayed_title'],
      ),
    );
  }

  @override
  $CachedOnboardingTable createAlias(String alias) {
    return $CachedOnboardingTable(attachedDatabase, alias);
  }
}

class CachedOnboardingData extends DataClass
    implements Insertable<CachedOnboardingData> {
  final int id;
  final String? displayName;
  final String avatarJson;
  final String focusGoalsJson;
  final String? targetClassId;
  final String? prologueCompletedAt;
  final String? trainingStartedAt;
  final String? trainingBeforeJson;
  final String? trainingFinishedAt;
  final String? trainingDismissedAt;
  final String? classesJson;
  final String? mainClassId;
  final String? displayedTitle;
  const CachedOnboardingData({
    required this.id,
    this.displayName,
    required this.avatarJson,
    required this.focusGoalsJson,
    this.targetClassId,
    this.prologueCompletedAt,
    this.trainingStartedAt,
    this.trainingBeforeJson,
    this.trainingFinishedAt,
    this.trainingDismissedAt,
    this.classesJson,
    this.mainClassId,
    this.displayedTitle,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['avatar_json'] = Variable<String>(avatarJson);
    map['focus_goals_json'] = Variable<String>(focusGoalsJson);
    if (!nullToAbsent || targetClassId != null) {
      map['target_class_id'] = Variable<String>(targetClassId);
    }
    if (!nullToAbsent || prologueCompletedAt != null) {
      map['prologue_completed_at'] = Variable<String>(prologueCompletedAt);
    }
    if (!nullToAbsent || trainingStartedAt != null) {
      map['training_started_at'] = Variable<String>(trainingStartedAt);
    }
    if (!nullToAbsent || trainingBeforeJson != null) {
      map['training_before_json'] = Variable<String>(trainingBeforeJson);
    }
    if (!nullToAbsent || trainingFinishedAt != null) {
      map['training_finished_at'] = Variable<String>(trainingFinishedAt);
    }
    if (!nullToAbsent || trainingDismissedAt != null) {
      map['training_dismissed_at'] = Variable<String>(trainingDismissedAt);
    }
    if (!nullToAbsent || classesJson != null) {
      map['classes_json'] = Variable<String>(classesJson);
    }
    if (!nullToAbsent || mainClassId != null) {
      map['main_class_id'] = Variable<String>(mainClassId);
    }
    if (!nullToAbsent || displayedTitle != null) {
      map['displayed_title'] = Variable<String>(displayedTitle);
    }
    return map;
  }

  CachedOnboardingCompanion toCompanion(bool nullToAbsent) {
    return CachedOnboardingCompanion(
      id: Value(id),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatarJson: Value(avatarJson),
      focusGoalsJson: Value(focusGoalsJson),
      targetClassId: targetClassId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetClassId),
      prologueCompletedAt: prologueCompletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(prologueCompletedAt),
      trainingStartedAt: trainingStartedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(trainingStartedAt),
      trainingBeforeJson: trainingBeforeJson == null && nullToAbsent
          ? const Value.absent()
          : Value(trainingBeforeJson),
      trainingFinishedAt: trainingFinishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(trainingFinishedAt),
      trainingDismissedAt: trainingDismissedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(trainingDismissedAt),
      classesJson: classesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(classesJson),
      mainClassId: mainClassId == null && nullToAbsent
          ? const Value.absent()
          : Value(mainClassId),
      displayedTitle: displayedTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(displayedTitle),
    );
  }

  factory CachedOnboardingData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedOnboardingData(
      id: serializer.fromJson<int>(json['id']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatarJson: serializer.fromJson<String>(json['avatarJson']),
      focusGoalsJson: serializer.fromJson<String>(json['focusGoalsJson']),
      targetClassId: serializer.fromJson<String?>(json['targetClassId']),
      prologueCompletedAt: serializer.fromJson<String?>(
        json['prologueCompletedAt'],
      ),
      trainingStartedAt: serializer.fromJson<String?>(
        json['trainingStartedAt'],
      ),
      trainingBeforeJson: serializer.fromJson<String?>(
        json['trainingBeforeJson'],
      ),
      trainingFinishedAt: serializer.fromJson<String?>(
        json['trainingFinishedAt'],
      ),
      trainingDismissedAt: serializer.fromJson<String?>(
        json['trainingDismissedAt'],
      ),
      classesJson: serializer.fromJson<String?>(json['classesJson']),
      mainClassId: serializer.fromJson<String?>(json['mainClassId']),
      displayedTitle: serializer.fromJson<String?>(json['displayedTitle']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'displayName': serializer.toJson<String?>(displayName),
      'avatarJson': serializer.toJson<String>(avatarJson),
      'focusGoalsJson': serializer.toJson<String>(focusGoalsJson),
      'targetClassId': serializer.toJson<String?>(targetClassId),
      'prologueCompletedAt': serializer.toJson<String?>(prologueCompletedAt),
      'trainingStartedAt': serializer.toJson<String?>(trainingStartedAt),
      'trainingBeforeJson': serializer.toJson<String?>(trainingBeforeJson),
      'trainingFinishedAt': serializer.toJson<String?>(trainingFinishedAt),
      'trainingDismissedAt': serializer.toJson<String?>(trainingDismissedAt),
      'classesJson': serializer.toJson<String?>(classesJson),
      'mainClassId': serializer.toJson<String?>(mainClassId),
      'displayedTitle': serializer.toJson<String?>(displayedTitle),
    };
  }

  CachedOnboardingData copyWith({
    int? id,
    Value<String?> displayName = const Value.absent(),
    String? avatarJson,
    String? focusGoalsJson,
    Value<String?> targetClassId = const Value.absent(),
    Value<String?> prologueCompletedAt = const Value.absent(),
    Value<String?> trainingStartedAt = const Value.absent(),
    Value<String?> trainingBeforeJson = const Value.absent(),
    Value<String?> trainingFinishedAt = const Value.absent(),
    Value<String?> trainingDismissedAt = const Value.absent(),
    Value<String?> classesJson = const Value.absent(),
    Value<String?> mainClassId = const Value.absent(),
    Value<String?> displayedTitle = const Value.absent(),
  }) => CachedOnboardingData(
    id: id ?? this.id,
    displayName: displayName.present ? displayName.value : this.displayName,
    avatarJson: avatarJson ?? this.avatarJson,
    focusGoalsJson: focusGoalsJson ?? this.focusGoalsJson,
    targetClassId: targetClassId.present
        ? targetClassId.value
        : this.targetClassId,
    prologueCompletedAt: prologueCompletedAt.present
        ? prologueCompletedAt.value
        : this.prologueCompletedAt,
    trainingStartedAt: trainingStartedAt.present
        ? trainingStartedAt.value
        : this.trainingStartedAt,
    trainingBeforeJson: trainingBeforeJson.present
        ? trainingBeforeJson.value
        : this.trainingBeforeJson,
    trainingFinishedAt: trainingFinishedAt.present
        ? trainingFinishedAt.value
        : this.trainingFinishedAt,
    trainingDismissedAt: trainingDismissedAt.present
        ? trainingDismissedAt.value
        : this.trainingDismissedAt,
    classesJson: classesJson.present ? classesJson.value : this.classesJson,
    mainClassId: mainClassId.present ? mainClassId.value : this.mainClassId,
    displayedTitle: displayedTitle.present
        ? displayedTitle.value
        : this.displayedTitle,
  );
  CachedOnboardingData copyWithCompanion(CachedOnboardingCompanion data) {
    return CachedOnboardingData(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarJson: data.avatarJson.present
          ? data.avatarJson.value
          : this.avatarJson,
      focusGoalsJson: data.focusGoalsJson.present
          ? data.focusGoalsJson.value
          : this.focusGoalsJson,
      targetClassId: data.targetClassId.present
          ? data.targetClassId.value
          : this.targetClassId,
      prologueCompletedAt: data.prologueCompletedAt.present
          ? data.prologueCompletedAt.value
          : this.prologueCompletedAt,
      trainingStartedAt: data.trainingStartedAt.present
          ? data.trainingStartedAt.value
          : this.trainingStartedAt,
      trainingBeforeJson: data.trainingBeforeJson.present
          ? data.trainingBeforeJson.value
          : this.trainingBeforeJson,
      trainingFinishedAt: data.trainingFinishedAt.present
          ? data.trainingFinishedAt.value
          : this.trainingFinishedAt,
      trainingDismissedAt: data.trainingDismissedAt.present
          ? data.trainingDismissedAt.value
          : this.trainingDismissedAt,
      classesJson: data.classesJson.present
          ? data.classesJson.value
          : this.classesJson,
      mainClassId: data.mainClassId.present
          ? data.mainClassId.value
          : this.mainClassId,
      displayedTitle: data.displayedTitle.present
          ? data.displayedTitle.value
          : this.displayedTitle,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedOnboardingData(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('avatarJson: $avatarJson, ')
          ..write('focusGoalsJson: $focusGoalsJson, ')
          ..write('targetClassId: $targetClassId, ')
          ..write('prologueCompletedAt: $prologueCompletedAt, ')
          ..write('trainingStartedAt: $trainingStartedAt, ')
          ..write('trainingBeforeJson: $trainingBeforeJson, ')
          ..write('trainingFinishedAt: $trainingFinishedAt, ')
          ..write('trainingDismissedAt: $trainingDismissedAt, ')
          ..write('classesJson: $classesJson, ')
          ..write('mainClassId: $mainClassId, ')
          ..write('displayedTitle: $displayedTitle')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    avatarJson,
    focusGoalsJson,
    targetClassId,
    prologueCompletedAt,
    trainingStartedAt,
    trainingBeforeJson,
    trainingFinishedAt,
    trainingDismissedAt,
    classesJson,
    mainClassId,
    displayedTitle,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedOnboardingData &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.avatarJson == this.avatarJson &&
          other.focusGoalsJson == this.focusGoalsJson &&
          other.targetClassId == this.targetClassId &&
          other.prologueCompletedAt == this.prologueCompletedAt &&
          other.trainingStartedAt == this.trainingStartedAt &&
          other.trainingBeforeJson == this.trainingBeforeJson &&
          other.trainingFinishedAt == this.trainingFinishedAt &&
          other.trainingDismissedAt == this.trainingDismissedAt &&
          other.classesJson == this.classesJson &&
          other.mainClassId == this.mainClassId &&
          other.displayedTitle == this.displayedTitle);
}

class CachedOnboardingCompanion extends UpdateCompanion<CachedOnboardingData> {
  final Value<int> id;
  final Value<String?> displayName;
  final Value<String> avatarJson;
  final Value<String> focusGoalsJson;
  final Value<String?> targetClassId;
  final Value<String?> prologueCompletedAt;
  final Value<String?> trainingStartedAt;
  final Value<String?> trainingBeforeJson;
  final Value<String?> trainingFinishedAt;
  final Value<String?> trainingDismissedAt;
  final Value<String?> classesJson;
  final Value<String?> mainClassId;
  final Value<String?> displayedTitle;
  const CachedOnboardingCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarJson = const Value.absent(),
    this.focusGoalsJson = const Value.absent(),
    this.targetClassId = const Value.absent(),
    this.prologueCompletedAt = const Value.absent(),
    this.trainingStartedAt = const Value.absent(),
    this.trainingBeforeJson = const Value.absent(),
    this.trainingFinishedAt = const Value.absent(),
    this.trainingDismissedAt = const Value.absent(),
    this.classesJson = const Value.absent(),
    this.mainClassId = const Value.absent(),
    this.displayedTitle = const Value.absent(),
  });
  CachedOnboardingCompanion.insert({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    required String avatarJson,
    required String focusGoalsJson,
    this.targetClassId = const Value.absent(),
    this.prologueCompletedAt = const Value.absent(),
    this.trainingStartedAt = const Value.absent(),
    this.trainingBeforeJson = const Value.absent(),
    this.trainingFinishedAt = const Value.absent(),
    this.trainingDismissedAt = const Value.absent(),
    this.classesJson = const Value.absent(),
    this.mainClassId = const Value.absent(),
    this.displayedTitle = const Value.absent(),
  }) : avatarJson = Value(avatarJson),
       focusGoalsJson = Value(focusGoalsJson);
  static Insertable<CachedOnboardingData> custom({
    Expression<int>? id,
    Expression<String>? displayName,
    Expression<String>? avatarJson,
    Expression<String>? focusGoalsJson,
    Expression<String>? targetClassId,
    Expression<String>? prologueCompletedAt,
    Expression<String>? trainingStartedAt,
    Expression<String>? trainingBeforeJson,
    Expression<String>? trainingFinishedAt,
    Expression<String>? trainingDismissedAt,
    Expression<String>? classesJson,
    Expression<String>? mainClassId,
    Expression<String>? displayedTitle,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (avatarJson != null) 'avatar_json': avatarJson,
      if (focusGoalsJson != null) 'focus_goals_json': focusGoalsJson,
      if (targetClassId != null) 'target_class_id': targetClassId,
      if (prologueCompletedAt != null)
        'prologue_completed_at': prologueCompletedAt,
      if (trainingStartedAt != null) 'training_started_at': trainingStartedAt,
      if (trainingBeforeJson != null)
        'training_before_json': trainingBeforeJson,
      if (trainingFinishedAt != null)
        'training_finished_at': trainingFinishedAt,
      if (trainingDismissedAt != null)
        'training_dismissed_at': trainingDismissedAt,
      if (classesJson != null) 'classes_json': classesJson,
      if (mainClassId != null) 'main_class_id': mainClassId,
      if (displayedTitle != null) 'displayed_title': displayedTitle,
    });
  }

  CachedOnboardingCompanion copyWith({
    Value<int>? id,
    Value<String?>? displayName,
    Value<String>? avatarJson,
    Value<String>? focusGoalsJson,
    Value<String?>? targetClassId,
    Value<String?>? prologueCompletedAt,
    Value<String?>? trainingStartedAt,
    Value<String?>? trainingBeforeJson,
    Value<String?>? trainingFinishedAt,
    Value<String?>? trainingDismissedAt,
    Value<String?>? classesJson,
    Value<String?>? mainClassId,
    Value<String?>? displayedTitle,
  }) {
    return CachedOnboardingCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatarJson: avatarJson ?? this.avatarJson,
      focusGoalsJson: focusGoalsJson ?? this.focusGoalsJson,
      targetClassId: targetClassId ?? this.targetClassId,
      prologueCompletedAt: prologueCompletedAt ?? this.prologueCompletedAt,
      trainingStartedAt: trainingStartedAt ?? this.trainingStartedAt,
      trainingBeforeJson: trainingBeforeJson ?? this.trainingBeforeJson,
      trainingFinishedAt: trainingFinishedAt ?? this.trainingFinishedAt,
      trainingDismissedAt: trainingDismissedAt ?? this.trainingDismissedAt,
      classesJson: classesJson ?? this.classesJson,
      mainClassId: mainClassId ?? this.mainClassId,
      displayedTitle: displayedTitle ?? this.displayedTitle,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarJson.present) {
      map['avatar_json'] = Variable<String>(avatarJson.value);
    }
    if (focusGoalsJson.present) {
      map['focus_goals_json'] = Variable<String>(focusGoalsJson.value);
    }
    if (targetClassId.present) {
      map['target_class_id'] = Variable<String>(targetClassId.value);
    }
    if (prologueCompletedAt.present) {
      map['prologue_completed_at'] = Variable<String>(
        prologueCompletedAt.value,
      );
    }
    if (trainingStartedAt.present) {
      map['training_started_at'] = Variable<String>(trainingStartedAt.value);
    }
    if (trainingBeforeJson.present) {
      map['training_before_json'] = Variable<String>(trainingBeforeJson.value);
    }
    if (trainingFinishedAt.present) {
      map['training_finished_at'] = Variable<String>(trainingFinishedAt.value);
    }
    if (trainingDismissedAt.present) {
      map['training_dismissed_at'] = Variable<String>(
        trainingDismissedAt.value,
      );
    }
    if (classesJson.present) {
      map['classes_json'] = Variable<String>(classesJson.value);
    }
    if (mainClassId.present) {
      map['main_class_id'] = Variable<String>(mainClassId.value);
    }
    if (displayedTitle.present) {
      map['displayed_title'] = Variable<String>(displayedTitle.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedOnboardingCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('avatarJson: $avatarJson, ')
          ..write('focusGoalsJson: $focusGoalsJson, ')
          ..write('targetClassId: $targetClassId, ')
          ..write('prologueCompletedAt: $prologueCompletedAt, ')
          ..write('trainingStartedAt: $trainingStartedAt, ')
          ..write('trainingBeforeJson: $trainingBeforeJson, ')
          ..write('trainingFinishedAt: $trainingFinishedAt, ')
          ..write('trainingDismissedAt: $trainingDismissedAt, ')
          ..write('classesJson: $classesJson, ')
          ..write('mainClassId: $mainClassId, ')
          ..write('displayedTitle: $displayedTitle')
          ..write(')'))
        .toString();
  }
}

class $CachedTrainingProgressTable extends CachedTrainingProgress
    with TableInfo<$CachedTrainingProgressTable, CachedTrainingProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedTrainingProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
    'chapter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [chapter, status];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_training_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedTrainingProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chapter};
  @override
  CachedTrainingProgressData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedTrainingProgressData(
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $CachedTrainingProgressTable createAlias(String alias) {
    return $CachedTrainingProgressTable(attachedDatabase, alias);
  }
}

class CachedTrainingProgressData extends DataClass
    implements Insertable<CachedTrainingProgressData> {
  final int chapter;
  final String status;
  const CachedTrainingProgressData({
    required this.chapter,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chapter'] = Variable<int>(chapter);
    map['status'] = Variable<String>(status);
    return map;
  }

  CachedTrainingProgressCompanion toCompanion(bool nullToAbsent) {
    return CachedTrainingProgressCompanion(
      chapter: Value(chapter),
      status: Value(status),
    );
  }

  factory CachedTrainingProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedTrainingProgressData(
      chapter: serializer.fromJson<int>(json['chapter']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chapter': serializer.toJson<int>(chapter),
      'status': serializer.toJson<String>(status),
    };
  }

  CachedTrainingProgressData copyWith({int? chapter, String? status}) =>
      CachedTrainingProgressData(
        chapter: chapter ?? this.chapter,
        status: status ?? this.status,
      );
  CachedTrainingProgressData copyWithCompanion(
    CachedTrainingProgressCompanion data,
  ) {
    return CachedTrainingProgressData(
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedTrainingProgressData(')
          ..write('chapter: $chapter, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(chapter, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedTrainingProgressData &&
          other.chapter == this.chapter &&
          other.status == this.status);
}

class CachedTrainingProgressCompanion
    extends UpdateCompanion<CachedTrainingProgressData> {
  final Value<int> chapter;
  final Value<String> status;
  const CachedTrainingProgressCompanion({
    this.chapter = const Value.absent(),
    this.status = const Value.absent(),
  });
  CachedTrainingProgressCompanion.insert({
    this.chapter = const Value.absent(),
    required String status,
  }) : status = Value(status);
  static Insertable<CachedTrainingProgressData> custom({
    Expression<int>? chapter,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (chapter != null) 'chapter': chapter,
      if (status != null) 'status': status,
    });
  }

  CachedTrainingProgressCompanion copyWith({
    Value<int>? chapter,
    Value<String>? status,
  }) {
    return CachedTrainingProgressCompanion(
      chapter: chapter ?? this.chapter,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedTrainingProgressCompanion(')
          ..write('chapter: $chapter, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $CachedCosmeticsTable extends CachedCosmetics
    with TableInfo<$CachedCosmeticsTable, CachedCosmetic> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCosmeticsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  @override
  List<GeneratedColumn> get $columns => [id, kind];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_cosmetics';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedCosmetic> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedCosmetic map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedCosmetic(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $CachedCosmeticsTable createAlias(String alias) {
    return $CachedCosmeticsTable(attachedDatabase, alias);
  }
}

class CachedCosmetic extends DataClass implements Insertable<CachedCosmetic> {
  final String id;
  final String kind;
  const CachedCosmetic({required this.id, required this.kind});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  CachedCosmeticsCompanion toCompanion(bool nullToAbsent) {
    return CachedCosmeticsCompanion(id: Value(id), kind: Value(kind));
  }

  factory CachedCosmetic.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedCosmetic(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
    };
  }

  CachedCosmetic copyWith({String? id, String? kind}) =>
      CachedCosmetic(id: id ?? this.id, kind: kind ?? this.kind);
  CachedCosmetic copyWithCompanion(CachedCosmeticsCompanion data) {
    return CachedCosmetic(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedCosmetic(')
          ..write('id: $id, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedCosmetic &&
          other.id == this.id &&
          other.kind == this.kind);
}

class CachedCosmeticsCompanion extends UpdateCompanion<CachedCosmetic> {
  final Value<String> id;
  final Value<String> kind;
  final Value<int> rowid;
  const CachedCosmeticsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedCosmeticsCompanion.insert({
    required String id,
    required String kind,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind);
  static Insertable<CachedCosmetic> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedCosmeticsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return CachedCosmeticsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedCosmeticsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedTrialResultsTable extends CachedTrialResults
    with TableInfo<$CachedTrialResultsTable, CachedTrialResult> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedTrialResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trialMeta = const VerificationMeta('trial');
  @override
  late final GeneratedColumn<String> trial = GeneratedColumn<String>(
    'trial',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSMeta = const VerificationMeta(
    'durationS',
  );
  @override
  late final GeneratedColumn<int> durationS = GeneratedColumn<int>(
    'duration_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vo2maxMeta = const VerificationMeta('vo2max');
  @override
  late final GeneratedColumn<double> vo2max = GeneratedColumn<double>(
    'vo2max',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _percentileMeta = const VerificationMeta(
    'percentile',
  );
  @override
  late final GeneratedColumn<double> percentile = GeneratedColumn<double>(
    'percentile',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<String> takenAt = GeneratedColumn<String>(
    'taken_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    trial,
    value,
    durationS,
    vo2max,
    percentile,
    takenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_trial_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedTrialResult> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trial')) {
      context.handle(
        _trialMeta,
        trial.isAcceptableOrUnknown(data['trial']!, _trialMeta),
      );
    } else if (isInserting) {
      context.missing(_trialMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('duration_s')) {
      context.handle(
        _durationSMeta,
        durationS.isAcceptableOrUnknown(data['duration_s']!, _durationSMeta),
      );
    } else if (isInserting) {
      context.missing(_durationSMeta);
    }
    if (data.containsKey('vo2max')) {
      context.handle(
        _vo2maxMeta,
        vo2max.isAcceptableOrUnknown(data['vo2max']!, _vo2maxMeta),
      );
    }
    if (data.containsKey('percentile')) {
      context.handle(
        _percentileMeta,
        percentile.isAcceptableOrUnknown(data['percentile']!, _percentileMeta),
      );
    } else if (isInserting) {
      context.missing(_percentileMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedTrialResult map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedTrialResult(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      trial: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trial'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      durationS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_s'],
      )!,
      vo2max: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vo2max'],
      ),
      percentile: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}percentile'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taken_at'],
      )!,
    );
  }

  @override
  $CachedTrialResultsTable createAlias(String alias) {
    return $CachedTrialResultsTable(attachedDatabase, alias);
  }
}

class CachedTrialResult extends DataClass
    implements Insertable<CachedTrialResult> {
  final String id;
  final String trial;
  final double value;
  final int durationS;
  final double? vo2max;
  final double percentile;
  final String takenAt;
  const CachedTrialResult({
    required this.id,
    required this.trial,
    required this.value,
    required this.durationS,
    this.vo2max,
    required this.percentile,
    required this.takenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trial'] = Variable<String>(trial);
    map['value'] = Variable<double>(value);
    map['duration_s'] = Variable<int>(durationS);
    if (!nullToAbsent || vo2max != null) {
      map['vo2max'] = Variable<double>(vo2max);
    }
    map['percentile'] = Variable<double>(percentile);
    map['taken_at'] = Variable<String>(takenAt);
    return map;
  }

  CachedTrialResultsCompanion toCompanion(bool nullToAbsent) {
    return CachedTrialResultsCompanion(
      id: Value(id),
      trial: Value(trial),
      value: Value(value),
      durationS: Value(durationS),
      vo2max: vo2max == null && nullToAbsent
          ? const Value.absent()
          : Value(vo2max),
      percentile: Value(percentile),
      takenAt: Value(takenAt),
    );
  }

  factory CachedTrialResult.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedTrialResult(
      id: serializer.fromJson<String>(json['id']),
      trial: serializer.fromJson<String>(json['trial']),
      value: serializer.fromJson<double>(json['value']),
      durationS: serializer.fromJson<int>(json['durationS']),
      vo2max: serializer.fromJson<double?>(json['vo2max']),
      percentile: serializer.fromJson<double>(json['percentile']),
      takenAt: serializer.fromJson<String>(json['takenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'trial': serializer.toJson<String>(trial),
      'value': serializer.toJson<double>(value),
      'durationS': serializer.toJson<int>(durationS),
      'vo2max': serializer.toJson<double?>(vo2max),
      'percentile': serializer.toJson<double>(percentile),
      'takenAt': serializer.toJson<String>(takenAt),
    };
  }

  CachedTrialResult copyWith({
    String? id,
    String? trial,
    double? value,
    int? durationS,
    Value<double?> vo2max = const Value.absent(),
    double? percentile,
    String? takenAt,
  }) => CachedTrialResult(
    id: id ?? this.id,
    trial: trial ?? this.trial,
    value: value ?? this.value,
    durationS: durationS ?? this.durationS,
    vo2max: vo2max.present ? vo2max.value : this.vo2max,
    percentile: percentile ?? this.percentile,
    takenAt: takenAt ?? this.takenAt,
  );
  CachedTrialResult copyWithCompanion(CachedTrialResultsCompanion data) {
    return CachedTrialResult(
      id: data.id.present ? data.id.value : this.id,
      trial: data.trial.present ? data.trial.value : this.trial,
      value: data.value.present ? data.value.value : this.value,
      durationS: data.durationS.present ? data.durationS.value : this.durationS,
      vo2max: data.vo2max.present ? data.vo2max.value : this.vo2max,
      percentile: data.percentile.present
          ? data.percentile.value
          : this.percentile,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedTrialResult(')
          ..write('id: $id, ')
          ..write('trial: $trial, ')
          ..write('value: $value, ')
          ..write('durationS: $durationS, ')
          ..write('vo2max: $vo2max, ')
          ..write('percentile: $percentile, ')
          ..write('takenAt: $takenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, trial, value, durationS, vo2max, percentile, takenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedTrialResult &&
          other.id == this.id &&
          other.trial == this.trial &&
          other.value == this.value &&
          other.durationS == this.durationS &&
          other.vo2max == this.vo2max &&
          other.percentile == this.percentile &&
          other.takenAt == this.takenAt);
}

class CachedTrialResultsCompanion extends UpdateCompanion<CachedTrialResult> {
  final Value<String> id;
  final Value<String> trial;
  final Value<double> value;
  final Value<int> durationS;
  final Value<double?> vo2max;
  final Value<double> percentile;
  final Value<String> takenAt;
  final Value<int> rowid;
  const CachedTrialResultsCompanion({
    this.id = const Value.absent(),
    this.trial = const Value.absent(),
    this.value = const Value.absent(),
    this.durationS = const Value.absent(),
    this.vo2max = const Value.absent(),
    this.percentile = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedTrialResultsCompanion.insert({
    required String id,
    required String trial,
    required double value,
    required int durationS,
    this.vo2max = const Value.absent(),
    required double percentile,
    required String takenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       trial = Value(trial),
       value = Value(value),
       durationS = Value(durationS),
       percentile = Value(percentile),
       takenAt = Value(takenAt);
  static Insertable<CachedTrialResult> custom({
    Expression<String>? id,
    Expression<String>? trial,
    Expression<double>? value,
    Expression<int>? durationS,
    Expression<double>? vo2max,
    Expression<double>? percentile,
    Expression<String>? takenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trial != null) 'trial': trial,
      if (value != null) 'value': value,
      if (durationS != null) 'duration_s': durationS,
      if (vo2max != null) 'vo2max': vo2max,
      if (percentile != null) 'percentile': percentile,
      if (takenAt != null) 'taken_at': takenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedTrialResultsCompanion copyWith({
    Value<String>? id,
    Value<String>? trial,
    Value<double>? value,
    Value<int>? durationS,
    Value<double?>? vo2max,
    Value<double>? percentile,
    Value<String>? takenAt,
    Value<int>? rowid,
  }) {
    return CachedTrialResultsCompanion(
      id: id ?? this.id,
      trial: trial ?? this.trial,
      value: value ?? this.value,
      durationS: durationS ?? this.durationS,
      vo2max: vo2max ?? this.vo2max,
      percentile: percentile ?? this.percentile,
      takenAt: takenAt ?? this.takenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (trial.present) {
      map['trial'] = Variable<String>(trial.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (durationS.present) {
      map['duration_s'] = Variable<int>(durationS.value);
    }
    if (vo2max.present) {
      map['vo2max'] = Variable<double>(vo2max.value);
    }
    if (percentile.present) {
      map['percentile'] = Variable<double>(percentile.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<String>(takenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedTrialResultsCompanion(')
          ..write('id: $id, ')
          ..write('trial: $trial, ')
          ..write('value: $value, ')
          ..write('durationS: $durationS, ')
          ..write('vo2max: $vo2max, ')
          ..write('percentile: $percentile, ')
          ..write('takenAt: $takenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedFocusSessionsTable extends CachedFocusSessions
    with TableInfo<$CachedFocusSessionsTable, CachedFocusSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedFocusSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skillIdMeta = const VerificationMeta(
    'skillId',
  );
  @override
  late final GeneratedColumn<String> skillId = GeneratedColumn<String>(
    'skill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualMinMeta = const VerificationMeta(
    'actualMin',
  );
  @override
  late final GeneratedColumn<double> actualMin = GeneratedColumn<double>(
    'actual_min',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<String> startedAt = GeneratedColumn<String>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<String> endedAt = GeneratedColumn<String>(
    'ended_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verifiedMeta = const VerificationMeta(
    'verified',
  );
  @override
  late final GeneratedColumn<bool> verified = GeneratedColumn<bool>(
    'verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("verified" IN (0, 1))',
    ),
  );
  static const VerificationMeta _unverifiedReasonMeta = const VerificationMeta(
    'unverifiedReason',
  );
  @override
  late final GeneratedColumn<String> unverifiedReason = GeneratedColumn<String>(
    'unverified_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tag,
    skillId,
    actualMin,
    startedAt,
    endedAt,
    verified,
    unverifiedReason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_focus_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedFocusSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    } else if (isInserting) {
      context.missing(_tagMeta);
    }
    if (data.containsKey('skill_id')) {
      context.handle(
        _skillIdMeta,
        skillId.isAcceptableOrUnknown(data['skill_id']!, _skillIdMeta),
      );
    } else if (isInserting) {
      context.missing(_skillIdMeta);
    }
    if (data.containsKey('actual_min')) {
      context.handle(
        _actualMinMeta,
        actualMin.isAcceptableOrUnknown(data['actual_min']!, _actualMinMeta),
      );
    } else if (isInserting) {
      context.missing(_actualMinMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endedAtMeta);
    }
    if (data.containsKey('verified')) {
      context.handle(
        _verifiedMeta,
        verified.isAcceptableOrUnknown(data['verified']!, _verifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_verifiedMeta);
    }
    if (data.containsKey('unverified_reason')) {
      context.handle(
        _unverifiedReasonMeta,
        unverifiedReason.isAcceptableOrUnknown(
          data['unverified_reason']!,
          _unverifiedReasonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedFocusSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedFocusSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      )!,
      skillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_id'],
      )!,
      actualMin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}actual_min'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ended_at'],
      )!,
      verified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}verified'],
      )!,
      unverifiedReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unverified_reason'],
      ),
    );
  }

  @override
  $CachedFocusSessionsTable createAlias(String alias) {
    return $CachedFocusSessionsTable(attachedDatabase, alias);
  }
}

class CachedFocusSession extends DataClass
    implements Insertable<CachedFocusSession> {
  final String id;
  final String tag;
  final String skillId;
  final double actualMin;
  final String startedAt;
  final String endedAt;
  final bool verified;
  final String? unverifiedReason;
  const CachedFocusSession({
    required this.id,
    required this.tag,
    required this.skillId,
    required this.actualMin,
    required this.startedAt,
    required this.endedAt,
    required this.verified,
    this.unverifiedReason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tag'] = Variable<String>(tag);
    map['skill_id'] = Variable<String>(skillId);
    map['actual_min'] = Variable<double>(actualMin);
    map['started_at'] = Variable<String>(startedAt);
    map['ended_at'] = Variable<String>(endedAt);
    map['verified'] = Variable<bool>(verified);
    if (!nullToAbsent || unverifiedReason != null) {
      map['unverified_reason'] = Variable<String>(unverifiedReason);
    }
    return map;
  }

  CachedFocusSessionsCompanion toCompanion(bool nullToAbsent) {
    return CachedFocusSessionsCompanion(
      id: Value(id),
      tag: Value(tag),
      skillId: Value(skillId),
      actualMin: Value(actualMin),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      verified: Value(verified),
      unverifiedReason: unverifiedReason == null && nullToAbsent
          ? const Value.absent()
          : Value(unverifiedReason),
    );
  }

  factory CachedFocusSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedFocusSession(
      id: serializer.fromJson<String>(json['id']),
      tag: serializer.fromJson<String>(json['tag']),
      skillId: serializer.fromJson<String>(json['skillId']),
      actualMin: serializer.fromJson<double>(json['actualMin']),
      startedAt: serializer.fromJson<String>(json['startedAt']),
      endedAt: serializer.fromJson<String>(json['endedAt']),
      verified: serializer.fromJson<bool>(json['verified']),
      unverifiedReason: serializer.fromJson<String?>(json['unverifiedReason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tag': serializer.toJson<String>(tag),
      'skillId': serializer.toJson<String>(skillId),
      'actualMin': serializer.toJson<double>(actualMin),
      'startedAt': serializer.toJson<String>(startedAt),
      'endedAt': serializer.toJson<String>(endedAt),
      'verified': serializer.toJson<bool>(verified),
      'unverifiedReason': serializer.toJson<String?>(unverifiedReason),
    };
  }

  CachedFocusSession copyWith({
    String? id,
    String? tag,
    String? skillId,
    double? actualMin,
    String? startedAt,
    String? endedAt,
    bool? verified,
    Value<String?> unverifiedReason = const Value.absent(),
  }) => CachedFocusSession(
    id: id ?? this.id,
    tag: tag ?? this.tag,
    skillId: skillId ?? this.skillId,
    actualMin: actualMin ?? this.actualMin,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    verified: verified ?? this.verified,
    unverifiedReason: unverifiedReason.present
        ? unverifiedReason.value
        : this.unverifiedReason,
  );
  CachedFocusSession copyWithCompanion(CachedFocusSessionsCompanion data) {
    return CachedFocusSession(
      id: data.id.present ? data.id.value : this.id,
      tag: data.tag.present ? data.tag.value : this.tag,
      skillId: data.skillId.present ? data.skillId.value : this.skillId,
      actualMin: data.actualMin.present ? data.actualMin.value : this.actualMin,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      verified: data.verified.present ? data.verified.value : this.verified,
      unverifiedReason: data.unverifiedReason.present
          ? data.unverifiedReason.value
          : this.unverifiedReason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedFocusSession(')
          ..write('id: $id, ')
          ..write('tag: $tag, ')
          ..write('skillId: $skillId, ')
          ..write('actualMin: $actualMin, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('verified: $verified, ')
          ..write('unverifiedReason: $unverifiedReason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tag,
    skillId,
    actualMin,
    startedAt,
    endedAt,
    verified,
    unverifiedReason,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedFocusSession &&
          other.id == this.id &&
          other.tag == this.tag &&
          other.skillId == this.skillId &&
          other.actualMin == this.actualMin &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.verified == this.verified &&
          other.unverifiedReason == this.unverifiedReason);
}

class CachedFocusSessionsCompanion extends UpdateCompanion<CachedFocusSession> {
  final Value<String> id;
  final Value<String> tag;
  final Value<String> skillId;
  final Value<double> actualMin;
  final Value<String> startedAt;
  final Value<String> endedAt;
  final Value<bool> verified;
  final Value<String?> unverifiedReason;
  final Value<int> rowid;
  const CachedFocusSessionsCompanion({
    this.id = const Value.absent(),
    this.tag = const Value.absent(),
    this.skillId = const Value.absent(),
    this.actualMin = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.verified = const Value.absent(),
    this.unverifiedReason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedFocusSessionsCompanion.insert({
    required String id,
    required String tag,
    required String skillId,
    required double actualMin,
    required String startedAt,
    required String endedAt,
    required bool verified,
    this.unverifiedReason = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tag = Value(tag),
       skillId = Value(skillId),
       actualMin = Value(actualMin),
       startedAt = Value(startedAt),
       endedAt = Value(endedAt),
       verified = Value(verified);
  static Insertable<CachedFocusSession> custom({
    Expression<String>? id,
    Expression<String>? tag,
    Expression<String>? skillId,
    Expression<double>? actualMin,
    Expression<String>? startedAt,
    Expression<String>? endedAt,
    Expression<bool>? verified,
    Expression<String>? unverifiedReason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tag != null) 'tag': tag,
      if (skillId != null) 'skill_id': skillId,
      if (actualMin != null) 'actual_min': actualMin,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (verified != null) 'verified': verified,
      if (unverifiedReason != null) 'unverified_reason': unverifiedReason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedFocusSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? tag,
    Value<String>? skillId,
    Value<double>? actualMin,
    Value<String>? startedAt,
    Value<String>? endedAt,
    Value<bool>? verified,
    Value<String?>? unverifiedReason,
    Value<int>? rowid,
  }) {
    return CachedFocusSessionsCompanion(
      id: id ?? this.id,
      tag: tag ?? this.tag,
      skillId: skillId ?? this.skillId,
      actualMin: actualMin ?? this.actualMin,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      verified: verified ?? this.verified,
      unverifiedReason: unverifiedReason ?? this.unverifiedReason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (skillId.present) {
      map['skill_id'] = Variable<String>(skillId.value);
    }
    if (actualMin.present) {
      map['actual_min'] = Variable<double>(actualMin.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<String>(endedAt.value);
    }
    if (verified.present) {
      map['verified'] = Variable<bool>(verified.value);
    }
    if (unverifiedReason.present) {
      map['unverified_reason'] = Variable<String>(unverifiedReason.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedFocusSessionsCompanion(')
          ..write('id: $id, ')
          ..write('tag: $tag, ')
          ..write('skillId: $skillId, ')
          ..write('actualMin: $actualMin, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('verified: $verified, ')
          ..write('unverifiedReason: $unverifiedReason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedUserClassesTable extends CachedUserClasses
    with TableInfo<$CachedUserClassesTable, CachedUserClassesData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedUserClassesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _classIdMeta = const VerificationMeta(
    'classId',
  );
  @override
  late final GeneratedColumn<String> classId = GeneratedColumn<String>(
    'class_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyMeta = const VerificationMeta('family');
  @override
  late final GeneratedColumn<String> family = GeneratedColumn<String>(
    'family',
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
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dormantMeta = const VerificationMeta(
    'dormant',
  );
  @override
  late final GeneratedColumn<bool> dormant = GeneratedColumn<bool>(
    'dormant',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dormant" IN (0, 1))',
    ),
  );
  static const VerificationMeta _dormantSinceMeta = const VerificationMeta(
    'dormantSince',
  );
  @override
  late final GeneratedColumn<String> dormantSince = GeneratedColumn<String>(
    'dormant_since',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heldSinceMeta = const VerificationMeta(
    'heldSince',
  );
  @override
  late final GeneratedColumn<String> heldSince = GeneratedColumn<String>(
    'held_since',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rankSinceMeta = const VerificationMeta(
    'rankSince',
  );
  @override
  late final GeneratedColumn<String> rankSince = GeneratedColumn<String>(
    'rank_since',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _historyJsonMeta = const VerificationMeta(
    'historyJson',
  );
  @override
  late final GeneratedColumn<String> historyJson = GeneratedColumn<String>(
    'history_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    classId,
    family,
    kind,
    rank,
    dormant,
    dormantSince,
    heldSince,
    rankSince,
    historyJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_user_classes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedUserClassesData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('class_id')) {
      context.handle(
        _classIdMeta,
        classId.isAcceptableOrUnknown(data['class_id']!, _classIdMeta),
      );
    } else if (isInserting) {
      context.missing(_classIdMeta);
    }
    if (data.containsKey('family')) {
      context.handle(
        _familyMeta,
        family.isAcceptableOrUnknown(data['family']!, _familyMeta),
      );
    } else if (isInserting) {
      context.missing(_familyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('dormant')) {
      context.handle(
        _dormantMeta,
        dormant.isAcceptableOrUnknown(data['dormant']!, _dormantMeta),
      );
    } else if (isInserting) {
      context.missing(_dormantMeta);
    }
    if (data.containsKey('dormant_since')) {
      context.handle(
        _dormantSinceMeta,
        dormantSince.isAcceptableOrUnknown(
          data['dormant_since']!,
          _dormantSinceMeta,
        ),
      );
    }
    if (data.containsKey('held_since')) {
      context.handle(
        _heldSinceMeta,
        heldSince.isAcceptableOrUnknown(data['held_since']!, _heldSinceMeta),
      );
    }
    if (data.containsKey('rank_since')) {
      context.handle(
        _rankSinceMeta,
        rankSince.isAcceptableOrUnknown(data['rank_since']!, _rankSinceMeta),
      );
    }
    if (data.containsKey('history_json')) {
      context.handle(
        _historyJsonMeta,
        historyJson.isAcceptableOrUnknown(
          data['history_json']!,
          _historyJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_historyJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {classId};
  @override
  CachedUserClassesData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedUserClassesData(
      classId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_id'],
      )!,
      family: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      dormant: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dormant'],
      )!,
      dormantSince: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dormant_since'],
      ),
      heldSince: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}held_since'],
      ),
      rankSince: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rank_since'],
      ),
      historyJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}history_json'],
      )!,
    );
  }

  @override
  $CachedUserClassesTable createAlias(String alias) {
    return $CachedUserClassesTable(attachedDatabase, alias);
  }
}

class CachedUserClassesData extends DataClass
    implements Insertable<CachedUserClassesData> {
  final String classId;
  final String family;
  final String kind;
  final int rank;
  final bool dormant;
  final String? dormantSince;
  final String? heldSince;
  final String? rankSince;
  final String historyJson;
  const CachedUserClassesData({
    required this.classId,
    required this.family,
    required this.kind,
    required this.rank,
    required this.dormant,
    this.dormantSince,
    this.heldSince,
    this.rankSince,
    required this.historyJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['class_id'] = Variable<String>(classId);
    map['family'] = Variable<String>(family);
    map['kind'] = Variable<String>(kind);
    map['rank'] = Variable<int>(rank);
    map['dormant'] = Variable<bool>(dormant);
    if (!nullToAbsent || dormantSince != null) {
      map['dormant_since'] = Variable<String>(dormantSince);
    }
    if (!nullToAbsent || heldSince != null) {
      map['held_since'] = Variable<String>(heldSince);
    }
    if (!nullToAbsent || rankSince != null) {
      map['rank_since'] = Variable<String>(rankSince);
    }
    map['history_json'] = Variable<String>(historyJson);
    return map;
  }

  CachedUserClassesCompanion toCompanion(bool nullToAbsent) {
    return CachedUserClassesCompanion(
      classId: Value(classId),
      family: Value(family),
      kind: Value(kind),
      rank: Value(rank),
      dormant: Value(dormant),
      dormantSince: dormantSince == null && nullToAbsent
          ? const Value.absent()
          : Value(dormantSince),
      heldSince: heldSince == null && nullToAbsent
          ? const Value.absent()
          : Value(heldSince),
      rankSince: rankSince == null && nullToAbsent
          ? const Value.absent()
          : Value(rankSince),
      historyJson: Value(historyJson),
    );
  }

  factory CachedUserClassesData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedUserClassesData(
      classId: serializer.fromJson<String>(json['classId']),
      family: serializer.fromJson<String>(json['family']),
      kind: serializer.fromJson<String>(json['kind']),
      rank: serializer.fromJson<int>(json['rank']),
      dormant: serializer.fromJson<bool>(json['dormant']),
      dormantSince: serializer.fromJson<String?>(json['dormantSince']),
      heldSince: serializer.fromJson<String?>(json['heldSince']),
      rankSince: serializer.fromJson<String?>(json['rankSince']),
      historyJson: serializer.fromJson<String>(json['historyJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'classId': serializer.toJson<String>(classId),
      'family': serializer.toJson<String>(family),
      'kind': serializer.toJson<String>(kind),
      'rank': serializer.toJson<int>(rank),
      'dormant': serializer.toJson<bool>(dormant),
      'dormantSince': serializer.toJson<String?>(dormantSince),
      'heldSince': serializer.toJson<String?>(heldSince),
      'rankSince': serializer.toJson<String?>(rankSince),
      'historyJson': serializer.toJson<String>(historyJson),
    };
  }

  CachedUserClassesData copyWith({
    String? classId,
    String? family,
    String? kind,
    int? rank,
    bool? dormant,
    Value<String?> dormantSince = const Value.absent(),
    Value<String?> heldSince = const Value.absent(),
    Value<String?> rankSince = const Value.absent(),
    String? historyJson,
  }) => CachedUserClassesData(
    classId: classId ?? this.classId,
    family: family ?? this.family,
    kind: kind ?? this.kind,
    rank: rank ?? this.rank,
    dormant: dormant ?? this.dormant,
    dormantSince: dormantSince.present ? dormantSince.value : this.dormantSince,
    heldSince: heldSince.present ? heldSince.value : this.heldSince,
    rankSince: rankSince.present ? rankSince.value : this.rankSince,
    historyJson: historyJson ?? this.historyJson,
  );
  CachedUserClassesData copyWithCompanion(CachedUserClassesCompanion data) {
    return CachedUserClassesData(
      classId: data.classId.present ? data.classId.value : this.classId,
      family: data.family.present ? data.family.value : this.family,
      kind: data.kind.present ? data.kind.value : this.kind,
      rank: data.rank.present ? data.rank.value : this.rank,
      dormant: data.dormant.present ? data.dormant.value : this.dormant,
      dormantSince: data.dormantSince.present
          ? data.dormantSince.value
          : this.dormantSince,
      heldSince: data.heldSince.present ? data.heldSince.value : this.heldSince,
      rankSince: data.rankSince.present ? data.rankSince.value : this.rankSince,
      historyJson: data.historyJson.present
          ? data.historyJson.value
          : this.historyJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedUserClassesData(')
          ..write('classId: $classId, ')
          ..write('family: $family, ')
          ..write('kind: $kind, ')
          ..write('rank: $rank, ')
          ..write('dormant: $dormant, ')
          ..write('dormantSince: $dormantSince, ')
          ..write('heldSince: $heldSince, ')
          ..write('rankSince: $rankSince, ')
          ..write('historyJson: $historyJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    classId,
    family,
    kind,
    rank,
    dormant,
    dormantSince,
    heldSince,
    rankSince,
    historyJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedUserClassesData &&
          other.classId == this.classId &&
          other.family == this.family &&
          other.kind == this.kind &&
          other.rank == this.rank &&
          other.dormant == this.dormant &&
          other.dormantSince == this.dormantSince &&
          other.heldSince == this.heldSince &&
          other.rankSince == this.rankSince &&
          other.historyJson == this.historyJson);
}

class CachedUserClassesCompanion
    extends UpdateCompanion<CachedUserClassesData> {
  final Value<String> classId;
  final Value<String> family;
  final Value<String> kind;
  final Value<int> rank;
  final Value<bool> dormant;
  final Value<String?> dormantSince;
  final Value<String?> heldSince;
  final Value<String?> rankSince;
  final Value<String> historyJson;
  final Value<int> rowid;
  const CachedUserClassesCompanion({
    this.classId = const Value.absent(),
    this.family = const Value.absent(),
    this.kind = const Value.absent(),
    this.rank = const Value.absent(),
    this.dormant = const Value.absent(),
    this.dormantSince = const Value.absent(),
    this.heldSince = const Value.absent(),
    this.rankSince = const Value.absent(),
    this.historyJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedUserClassesCompanion.insert({
    required String classId,
    required String family,
    required String kind,
    required int rank,
    required bool dormant,
    this.dormantSince = const Value.absent(),
    this.heldSince = const Value.absent(),
    this.rankSince = const Value.absent(),
    required String historyJson,
    this.rowid = const Value.absent(),
  }) : classId = Value(classId),
       family = Value(family),
       kind = Value(kind),
       rank = Value(rank),
       dormant = Value(dormant),
       historyJson = Value(historyJson);
  static Insertable<CachedUserClassesData> custom({
    Expression<String>? classId,
    Expression<String>? family,
    Expression<String>? kind,
    Expression<int>? rank,
    Expression<bool>? dormant,
    Expression<String>? dormantSince,
    Expression<String>? heldSince,
    Expression<String>? rankSince,
    Expression<String>? historyJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (classId != null) 'class_id': classId,
      if (family != null) 'family': family,
      if (kind != null) 'kind': kind,
      if (rank != null) 'rank': rank,
      if (dormant != null) 'dormant': dormant,
      if (dormantSince != null) 'dormant_since': dormantSince,
      if (heldSince != null) 'held_since': heldSince,
      if (rankSince != null) 'rank_since': rankSince,
      if (historyJson != null) 'history_json': historyJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedUserClassesCompanion copyWith({
    Value<String>? classId,
    Value<String>? family,
    Value<String>? kind,
    Value<int>? rank,
    Value<bool>? dormant,
    Value<String?>? dormantSince,
    Value<String?>? heldSince,
    Value<String?>? rankSince,
    Value<String>? historyJson,
    Value<int>? rowid,
  }) {
    return CachedUserClassesCompanion(
      classId: classId ?? this.classId,
      family: family ?? this.family,
      kind: kind ?? this.kind,
      rank: rank ?? this.rank,
      dormant: dormant ?? this.dormant,
      dormantSince: dormantSince ?? this.dormantSince,
      heldSince: heldSince ?? this.heldSince,
      rankSince: rankSince ?? this.rankSince,
      historyJson: historyJson ?? this.historyJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (classId.present) {
      map['class_id'] = Variable<String>(classId.value);
    }
    if (family.present) {
      map['family'] = Variable<String>(family.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (dormant.present) {
      map['dormant'] = Variable<bool>(dormant.value);
    }
    if (dormantSince.present) {
      map['dormant_since'] = Variable<String>(dormantSince.value);
    }
    if (heldSince.present) {
      map['held_since'] = Variable<String>(heldSince.value);
    }
    if (rankSince.present) {
      map['rank_since'] = Variable<String>(rankSince.value);
    }
    if (historyJson.present) {
      map['history_json'] = Variable<String>(historyJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedUserClassesCompanion(')
          ..write('classId: $classId, ')
          ..write('family: $family, ')
          ..write('kind: $kind, ')
          ..write('rank: $rank, ')
          ..write('dormant: $dormant, ')
          ..write('dormantSince: $dormantSince, ')
          ..write('heldSince: $heldSince, ')
          ..write('rankSince: $rankSince, ')
          ..write('historyJson: $historyJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedAchievementsTable extends CachedAchievements
    with TableInfo<$CachedAchievementsTable, CachedAchievement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedAchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedOnMeta = const VerificationMeta(
    'unlockedOn',
  );
  @override
  late final GeneratedColumn<String> unlockedOn = GeneratedColumn<String>(
    'unlocked_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, unlockedOn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedAchievement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('unlocked_on')) {
      context.handle(
        _unlockedOnMeta,
        unlockedOn.isAcceptableOrUnknown(data['unlocked_on']!, _unlockedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedOnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedAchievement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedAchievement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      unlockedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unlocked_on'],
      )!,
    );
  }

  @override
  $CachedAchievementsTable createAlias(String alias) {
    return $CachedAchievementsTable(attachedDatabase, alias);
  }
}

class CachedAchievement extends DataClass
    implements Insertable<CachedAchievement> {
  final String id;
  final String unlockedOn;
  const CachedAchievement({required this.id, required this.unlockedOn});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['unlocked_on'] = Variable<String>(unlockedOn);
    return map;
  }

  CachedAchievementsCompanion toCompanion(bool nullToAbsent) {
    return CachedAchievementsCompanion(
      id: Value(id),
      unlockedOn: Value(unlockedOn),
    );
  }

  factory CachedAchievement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedAchievement(
      id: serializer.fromJson<String>(json['id']),
      unlockedOn: serializer.fromJson<String>(json['unlockedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'unlockedOn': serializer.toJson<String>(unlockedOn),
    };
  }

  CachedAchievement copyWith({String? id, String? unlockedOn}) =>
      CachedAchievement(
        id: id ?? this.id,
        unlockedOn: unlockedOn ?? this.unlockedOn,
      );
  CachedAchievement copyWithCompanion(CachedAchievementsCompanion data) {
    return CachedAchievement(
      id: data.id.present ? data.id.value : this.id,
      unlockedOn: data.unlockedOn.present
          ? data.unlockedOn.value
          : this.unlockedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedAchievement(')
          ..write('id: $id, ')
          ..write('unlockedOn: $unlockedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, unlockedOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedAchievement &&
          other.id == this.id &&
          other.unlockedOn == this.unlockedOn);
}

class CachedAchievementsCompanion extends UpdateCompanion<CachedAchievement> {
  final Value<String> id;
  final Value<String> unlockedOn;
  final Value<int> rowid;
  const CachedAchievementsCompanion({
    this.id = const Value.absent(),
    this.unlockedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedAchievementsCompanion.insert({
    required String id,
    required String unlockedOn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       unlockedOn = Value(unlockedOn);
  static Insertable<CachedAchievement> custom({
    Expression<String>? id,
    Expression<String>? unlockedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (unlockedOn != null) 'unlocked_on': unlockedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedAchievementsCompanion copyWith({
    Value<String>? id,
    Value<String>? unlockedOn,
    Value<int>? rowid,
  }) {
    return CachedAchievementsCompanion(
      id: id ?? this.id,
      unlockedOn: unlockedOn ?? this.unlockedOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (unlockedOn.present) {
      map['unlocked_on'] = Variable<String>(unlockedOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedAchievementsCompanion(')
          ..write('id: $id, ')
          ..write('unlockedOn: $unlockedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedPatchNotesTable extends CachedPatchNotes
    with TableInfo<$CachedPatchNotesTable, CachedPatchNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedPatchNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<String> weekStart = GeneratedColumn<String>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<String> openedAt = GeneratedColumn<String>(
    'opened_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [weekStart, json, openedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_patch_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedPatchNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {weekStart};
  @override
  CachedPatchNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedPatchNote(
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}week_start'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opened_at'],
      ),
    );
  }

  @override
  $CachedPatchNotesTable createAlias(String alias) {
    return $CachedPatchNotesTable(attachedDatabase, alias);
  }
}

class CachedPatchNote extends DataClass implements Insertable<CachedPatchNote> {
  final String weekStart;
  final String json;
  final String? openedAt;
  const CachedPatchNote({
    required this.weekStart,
    required this.json,
    this.openedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['week_start'] = Variable<String>(weekStart);
    map['json'] = Variable<String>(json);
    if (!nullToAbsent || openedAt != null) {
      map['opened_at'] = Variable<String>(openedAt);
    }
    return map;
  }

  CachedPatchNotesCompanion toCompanion(bool nullToAbsent) {
    return CachedPatchNotesCompanion(
      weekStart: Value(weekStart),
      json: Value(json),
      openedAt: openedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(openedAt),
    );
  }

  factory CachedPatchNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedPatchNote(
      weekStart: serializer.fromJson<String>(json['weekStart']),
      json: serializer.fromJson<String>(json['json']),
      openedAt: serializer.fromJson<String?>(json['openedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weekStart': serializer.toJson<String>(weekStart),
      'json': serializer.toJson<String>(json),
      'openedAt': serializer.toJson<String?>(openedAt),
    };
  }

  CachedPatchNote copyWith({
    String? weekStart,
    String? json,
    Value<String?> openedAt = const Value.absent(),
  }) => CachedPatchNote(
    weekStart: weekStart ?? this.weekStart,
    json: json ?? this.json,
    openedAt: openedAt.present ? openedAt.value : this.openedAt,
  );
  CachedPatchNote copyWithCompanion(CachedPatchNotesCompanion data) {
    return CachedPatchNote(
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      json: data.json.present ? data.json.value : this.json,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedPatchNote(')
          ..write('weekStart: $weekStart, ')
          ..write('json: $json, ')
          ..write('openedAt: $openedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(weekStart, json, openedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedPatchNote &&
          other.weekStart == this.weekStart &&
          other.json == this.json &&
          other.openedAt == this.openedAt);
}

class CachedPatchNotesCompanion extends UpdateCompanion<CachedPatchNote> {
  final Value<String> weekStart;
  final Value<String> json;
  final Value<String?> openedAt;
  final Value<int> rowid;
  const CachedPatchNotesCompanion({
    this.weekStart = const Value.absent(),
    this.json = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedPatchNotesCompanion.insert({
    required String weekStart,
    required String json,
    this.openedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : weekStart = Value(weekStart),
       json = Value(json);
  static Insertable<CachedPatchNote> custom({
    Expression<String>? weekStart,
    Expression<String>? json,
    Expression<String>? openedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (weekStart != null) 'week_start': weekStart,
      if (json != null) 'json': json,
      if (openedAt != null) 'opened_at': openedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedPatchNotesCompanion copyWith({
    Value<String>? weekStart,
    Value<String>? json,
    Value<String?>? openedAt,
    Value<int>? rowid,
  }) {
    return CachedPatchNotesCompanion(
      weekStart: weekStart ?? this.weekStart,
      json: json ?? this.json,
      openedAt: openedAt ?? this.openedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weekStart.present) {
      map['week_start'] = Variable<String>(weekStart.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<String>(openedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedPatchNotesCompanion(')
          ..write('weekStart: $weekStart, ')
          ..write('json: $json, ')
          ..write('openedAt: $openedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedCatalogsTable extends CachedCatalogs
    with TableInfo<$CachedCatalogsTable, CachedCatalog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCatalogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, json];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_catalogs';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedCatalog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  CachedCatalog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedCatalog(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  $CachedCatalogsTable createAlias(String alias) {
    return $CachedCatalogsTable(attachedDatabase, alias);
  }
}

class CachedCatalog extends DataClass implements Insertable<CachedCatalog> {
  final String name;
  final String json;
  const CachedCatalog({required this.name, required this.json});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['json'] = Variable<String>(json);
    return map;
  }

  CachedCatalogsCompanion toCompanion(bool nullToAbsent) {
    return CachedCatalogsCompanion(name: Value(name), json: Value(json));
  }

  factory CachedCatalog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedCatalog(
      name: serializer.fromJson<String>(json['name']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'json': serializer.toJson<String>(json),
    };
  }

  CachedCatalog copyWith({String? name, String? json}) =>
      CachedCatalog(name: name ?? this.name, json: json ?? this.json);
  CachedCatalog copyWithCompanion(CachedCatalogsCompanion data) {
    return CachedCatalog(
      name: data.name.present ? data.name.value : this.name,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedCatalog(')
          ..write('name: $name, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, json);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedCatalog &&
          other.name == this.name &&
          other.json == this.json);
}

class CachedCatalogsCompanion extends UpdateCompanion<CachedCatalog> {
  final Value<String> name;
  final Value<String> json;
  final Value<int> rowid;
  const CachedCatalogsCompanion({
    this.name = const Value.absent(),
    this.json = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedCatalogsCompanion.insert({
    required String name,
    required String json,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       json = Value(json);
  static Insertable<CachedCatalog> custom({
    Expression<String>? name,
    Expression<String>? json,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (json != null) 'json': json,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedCatalogsCompanion copyWith({
    Value<String>? name,
    Value<String>? json,
    Value<int>? rowid,
  }) {
    return CachedCatalogsCompanion(
      name: name ?? this.name,
      json: json ?? this.json,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedCatalogsCompanion(')
          ..write('name: $name, ')
          ..write('json: $json, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedInnStaysTable extends CachedInnStays
    with TableInfo<$CachedInnStaysTable, CachedInnStay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedInnStaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, startDate, endDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_inn_stays';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedInnStay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedInnStay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedInnStay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      )!,
    );
  }

  @override
  $CachedInnStaysTable createAlias(String alias) {
    return $CachedInnStaysTable(attachedDatabase, alias);
  }
}

class CachedInnStay extends DataClass implements Insertable<CachedInnStay> {
  final String id;
  final String startDate;
  final String endDate;
  const CachedInnStay({
    required this.id,
    required this.startDate,
    required this.endDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['start_date'] = Variable<String>(startDate);
    map['end_date'] = Variable<String>(endDate);
    return map;
  }

  CachedInnStaysCompanion toCompanion(bool nullToAbsent) {
    return CachedInnStaysCompanion(
      id: Value(id),
      startDate: Value(startDate),
      endDate: Value(endDate),
    );
  }

  factory CachedInnStay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedInnStay(
      id: serializer.fromJson<String>(json['id']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String>(json['endDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String>(endDate),
    };
  }

  CachedInnStay copyWith({String? id, String? startDate, String? endDate}) =>
      CachedInnStay(
        id: id ?? this.id,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
      );
  CachedInnStay copyWithCompanion(CachedInnStaysCompanion data) {
    return CachedInnStay(
      id: data.id.present ? data.id.value : this.id,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedInnStay(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, startDate, endDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedInnStay &&
          other.id == this.id &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate);
}

class CachedInnStaysCompanion extends UpdateCompanion<CachedInnStay> {
  final Value<String> id;
  final Value<String> startDate;
  final Value<String> endDate;
  final Value<int> rowid;
  const CachedInnStaysCompanion({
    this.id = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedInnStaysCompanion.insert({
    required String id,
    required String startDate,
    required String endDate,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startDate = Value(startDate),
       endDate = Value(endDate);
  static Insertable<CachedInnStay> custom({
    Expression<String>? id,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedInnStaysCompanion copyWith({
    Value<String>? id,
    Value<String>? startDate,
    Value<String>? endDate,
    Value<int>? rowid,
  }) {
    return CachedInnStaysCompanion(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedInnStaysCompanion(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalMetaTable localMeta = $LocalMetaTable(this);
  late final $CacheStateTable cacheState = $CacheStateTable(this);
  late final $CachedCharacterTable cachedCharacter = $CachedCharacterTable(
    this,
  );
  late final $CachedSkillCatalogTable cachedSkillCatalog =
      $CachedSkillCatalogTable(this);
  late final $CachedUserSkillsTable cachedUserSkills = $CachedUserSkillsTable(
    this,
  );
  late final $CachedSnapshotsTable cachedSnapshots = $CachedSnapshotsTable(
    this,
  );
  late final $CachedSignalsTable cachedSignals = $CachedSignalsTable(this);
  late final $CachedSourcesTable cachedSources = $CachedSourcesTable(this);
  late final $CachedEventsTable cachedEvents = $CachedEventsTable(this);
  late final $CachedLedgerTable cachedLedger = $CachedLedgerTable(this);
  late final $CachedHabitsTable cachedHabits = $CachedHabitsTable(this);
  late final $CachedHabitChecksTable cachedHabitChecks =
      $CachedHabitChecksTable(this);
  late final $CachedQuestsTable cachedQuests = $CachedQuestsTable(this);
  late final $CachedTodosTable cachedTodos = $CachedTodosTable(this);
  late final $CachedOnboardingTable cachedOnboarding = $CachedOnboardingTable(
    this,
  );
  late final $CachedTrainingProgressTable cachedTrainingProgress =
      $CachedTrainingProgressTable(this);
  late final $CachedCosmeticsTable cachedCosmetics = $CachedCosmeticsTable(
    this,
  );
  late final $CachedTrialResultsTable cachedTrialResults =
      $CachedTrialResultsTable(this);
  late final $CachedFocusSessionsTable cachedFocusSessions =
      $CachedFocusSessionsTable(this);
  late final $CachedUserClassesTable cachedUserClasses =
      $CachedUserClassesTable(this);
  late final $CachedAchievementsTable cachedAchievements =
      $CachedAchievementsTable(this);
  late final $CachedPatchNotesTable cachedPatchNotes = $CachedPatchNotesTable(
    this,
  );
  late final $CachedCatalogsTable cachedCatalogs = $CachedCatalogsTable(this);
  late final $CachedInnStaysTable cachedInnStays = $CachedInnStaysTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localMeta,
    cacheState,
    cachedCharacter,
    cachedSkillCatalog,
    cachedUserSkills,
    cachedSnapshots,
    cachedSignals,
    cachedSources,
    cachedEvents,
    cachedLedger,
    cachedHabits,
    cachedHabitChecks,
    cachedQuests,
    cachedTodos,
    cachedOnboarding,
    cachedTrainingProgress,
    cachedCosmetics,
    cachedTrialResults,
    cachedFocusSessions,
    cachedUserClasses,
    cachedAchievements,
    cachedPatchNotes,
    cachedCatalogs,
    cachedInnStays,
  ];
}

typedef $$LocalMetaTableCreateCompanionBuilder =
    LocalMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$LocalMetaTableUpdateCompanionBuilder =
    LocalMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$LocalMetaTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMetaTable> {
  $$LocalMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMetaTable> {
  $$LocalMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMetaTable> {
  $$LocalMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$LocalMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMetaTable,
          LocalMetaData,
          $$LocalMetaTableFilterComposer,
          $$LocalMetaTableOrderingComposer,
          $$LocalMetaTableAnnotationComposer,
          $$LocalMetaTableCreateCompanionBuilder,
          $$LocalMetaTableUpdateCompanionBuilder,
          (
            LocalMetaData,
            BaseReferences<_$AppDatabase, $LocalMetaTable, LocalMetaData>,
          ),
          LocalMetaData,
          PrefetchHooks Function()
        > {
  $$LocalMetaTableTableManager(_$AppDatabase db, $LocalMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => LocalMetaCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMetaTable,
      LocalMetaData,
      $$LocalMetaTableFilterComposer,
      $$LocalMetaTableOrderingComposer,
      $$LocalMetaTableAnnotationComposer,
      $$LocalMetaTableCreateCompanionBuilder,
      $$LocalMetaTableUpdateCompanionBuilder,
      (
        LocalMetaData,
        BaseReferences<_$AppDatabase, $LocalMetaTable, LocalMetaData>,
      ),
      LocalMetaData,
      PrefetchHooks Function()
    >;
typedef $$CacheStateTableCreateCompanionBuilder =
    CacheStateCompanion Function({
      Value<int> id,
      required String ownerUserId,
      Value<String?> displayName,
      Value<String?> projectedAt,
      required String syncedAt,
      Value<int?> rulesVersion,
      Value<String?> rulesJson,
      Value<int?> acknowledgedLevel,
      Value<String?> pendingLevelUpJson,
    });
typedef $$CacheStateTableUpdateCompanionBuilder =
    CacheStateCompanion Function({
      Value<int> id,
      Value<String> ownerUserId,
      Value<String?> displayName,
      Value<String?> projectedAt,
      Value<String> syncedAt,
      Value<int?> rulesVersion,
      Value<String?> rulesJson,
      Value<int?> acknowledgedLevel,
      Value<String?> pendingLevelUpJson,
    });

class $$CacheStateTableFilterComposer
    extends Composer<_$AppDatabase, $CacheStateTable> {
  $$CacheStateTableFilterComposer({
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

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectedAt => $composableBuilder(
    column: $table.projectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rulesJson => $composableBuilder(
    column: $table.rulesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get acknowledgedLevel => $composableBuilder(
    column: $table.acknowledgedLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pendingLevelUpJson => $composableBuilder(
    column: $table.pendingLevelUpJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CacheStateTableOrderingComposer
    extends Composer<_$AppDatabase, $CacheStateTable> {
  $$CacheStateTableOrderingComposer({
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

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectedAt => $composableBuilder(
    column: $table.projectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rulesJson => $composableBuilder(
    column: $table.rulesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get acknowledgedLevel => $composableBuilder(
    column: $table.acknowledgedLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pendingLevelUpJson => $composableBuilder(
    column: $table.pendingLevelUpJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CacheStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $CacheStateTable> {
  $$CacheStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get projectedAt => $composableBuilder(
    column: $table.projectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<int> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rulesJson =>
      $composableBuilder(column: $table.rulesJson, builder: (column) => column);

  GeneratedColumn<int> get acknowledgedLevel => $composableBuilder(
    column: $table.acknowledgedLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pendingLevelUpJson => $composableBuilder(
    column: $table.pendingLevelUpJson,
    builder: (column) => column,
  );
}

class $$CacheStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CacheStateTable,
          CacheStateData,
          $$CacheStateTableFilterComposer,
          $$CacheStateTableOrderingComposer,
          $$CacheStateTableAnnotationComposer,
          $$CacheStateTableCreateCompanionBuilder,
          $$CacheStateTableUpdateCompanionBuilder,
          (
            CacheStateData,
            BaseReferences<_$AppDatabase, $CacheStateTable, CacheStateData>,
          ),
          CacheStateData,
          PrefetchHooks Function()
        > {
  $$CacheStateTableTableManager(_$AppDatabase db, $CacheStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CacheStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CacheStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CacheStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> projectedAt = const Value.absent(),
                Value<String> syncedAt = const Value.absent(),
                Value<int?> rulesVersion = const Value.absent(),
                Value<String?> rulesJson = const Value.absent(),
                Value<int?> acknowledgedLevel = const Value.absent(),
                Value<String?> pendingLevelUpJson = const Value.absent(),
              }) => CacheStateCompanion(
                id: id,
                ownerUserId: ownerUserId,
                displayName: displayName,
                projectedAt: projectedAt,
                syncedAt: syncedAt,
                rulesVersion: rulesVersion,
                rulesJson: rulesJson,
                acknowledgedLevel: acknowledgedLevel,
                pendingLevelUpJson: pendingLevelUpJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ownerUserId,
                Value<String?> displayName = const Value.absent(),
                Value<String?> projectedAt = const Value.absent(),
                required String syncedAt,
                Value<int?> rulesVersion = const Value.absent(),
                Value<String?> rulesJson = const Value.absent(),
                Value<int?> acknowledgedLevel = const Value.absent(),
                Value<String?> pendingLevelUpJson = const Value.absent(),
              }) => CacheStateCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                displayName: displayName,
                projectedAt: projectedAt,
                syncedAt: syncedAt,
                rulesVersion: rulesVersion,
                rulesJson: rulesJson,
                acknowledgedLevel: acknowledgedLevel,
                pendingLevelUpJson: pendingLevelUpJson,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CacheStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CacheStateTable,
      CacheStateData,
      $$CacheStateTableFilterComposer,
      $$CacheStateTableOrderingComposer,
      $$CacheStateTableAnnotationComposer,
      $$CacheStateTableCreateCompanionBuilder,
      $$CacheStateTableUpdateCompanionBuilder,
      (
        CacheStateData,
        BaseReferences<_$AppDatabase, $CacheStateTable, CacheStateData>,
      ),
      CacheStateData,
      PrefetchHooks Function()
    >;
typedef $$CachedCharacterTableCreateCompanionBuilder =
    CachedCharacterCompanion Function({
      Value<int> id,
      required double totalXp,
      required int level,
      required double levelFloorXp,
      Value<double?> nextLevelXp,
      required double restedPool,
      required double taskXpToday,
    });
typedef $$CachedCharacterTableUpdateCompanionBuilder =
    CachedCharacterCompanion Function({
      Value<int> id,
      Value<double> totalXp,
      Value<int> level,
      Value<double> levelFloorXp,
      Value<double?> nextLevelXp,
      Value<double> restedPool,
      Value<double> taskXpToday,
    });

class $$CachedCharacterTableFilterComposer
    extends Composer<_$AppDatabase, $CachedCharacterTable> {
  $$CachedCharacterTableFilterComposer({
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

  ColumnFilters<double> get totalXp => $composableBuilder(
    column: $table.totalXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get levelFloorXp => $composableBuilder(
    column: $table.levelFloorXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get nextLevelXp => $composableBuilder(
    column: $table.nextLevelXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get restedPool => $composableBuilder(
    column: $table.restedPool,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get taskXpToday => $composableBuilder(
    column: $table.taskXpToday,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedCharacterTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedCharacterTable> {
  $$CachedCharacterTableOrderingComposer({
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

  ColumnOrderings<double> get totalXp => $composableBuilder(
    column: $table.totalXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get levelFloorXp => $composableBuilder(
    column: $table.levelFloorXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get nextLevelXp => $composableBuilder(
    column: $table.nextLevelXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get restedPool => $composableBuilder(
    column: $table.restedPool,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get taskXpToday => $composableBuilder(
    column: $table.taskXpToday,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedCharacterTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedCharacterTable> {
  $$CachedCharacterTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get totalXp =>
      $composableBuilder(column: $table.totalXp, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<double> get levelFloorXp => $composableBuilder(
    column: $table.levelFloorXp,
    builder: (column) => column,
  );

  GeneratedColumn<double> get nextLevelXp => $composableBuilder(
    column: $table.nextLevelXp,
    builder: (column) => column,
  );

  GeneratedColumn<double> get restedPool => $composableBuilder(
    column: $table.restedPool,
    builder: (column) => column,
  );

  GeneratedColumn<double> get taskXpToday => $composableBuilder(
    column: $table.taskXpToday,
    builder: (column) => column,
  );
}

class $$CachedCharacterTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedCharacterTable,
          CachedCharacterData,
          $$CachedCharacterTableFilterComposer,
          $$CachedCharacterTableOrderingComposer,
          $$CachedCharacterTableAnnotationComposer,
          $$CachedCharacterTableCreateCompanionBuilder,
          $$CachedCharacterTableUpdateCompanionBuilder,
          (
            CachedCharacterData,
            BaseReferences<
              _$AppDatabase,
              $CachedCharacterTable,
              CachedCharacterData
            >,
          ),
          CachedCharacterData,
          PrefetchHooks Function()
        > {
  $$CachedCharacterTableTableManager(
    _$AppDatabase db,
    $CachedCharacterTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedCharacterTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedCharacterTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedCharacterTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> totalXp = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<double> levelFloorXp = const Value.absent(),
                Value<double?> nextLevelXp = const Value.absent(),
                Value<double> restedPool = const Value.absent(),
                Value<double> taskXpToday = const Value.absent(),
              }) => CachedCharacterCompanion(
                id: id,
                totalXp: totalXp,
                level: level,
                levelFloorXp: levelFloorXp,
                nextLevelXp: nextLevelXp,
                restedPool: restedPool,
                taskXpToday: taskXpToday,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double totalXp,
                required int level,
                required double levelFloorXp,
                Value<double?> nextLevelXp = const Value.absent(),
                required double restedPool,
                required double taskXpToday,
              }) => CachedCharacterCompanion.insert(
                id: id,
                totalXp: totalXp,
                level: level,
                levelFloorXp: levelFloorXp,
                nextLevelXp: nextLevelXp,
                restedPool: restedPool,
                taskXpToday: taskXpToday,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedCharacterTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedCharacterTable,
      CachedCharacterData,
      $$CachedCharacterTableFilterComposer,
      $$CachedCharacterTableOrderingComposer,
      $$CachedCharacterTableAnnotationComposer,
      $$CachedCharacterTableCreateCompanionBuilder,
      $$CachedCharacterTableUpdateCompanionBuilder,
      (
        CachedCharacterData,
        BaseReferences<
          _$AppDatabase,
          $CachedCharacterTable,
          CachedCharacterData
        >,
      ),
      CachedCharacterData,
      PrefetchHooks Function()
    >;
typedef $$CachedSkillCatalogTableCreateCompanionBuilder =
    CachedSkillCatalogCompanion Function({
      required String id,
      required String name,
      required String family,
      Value<int> rowid,
    });
typedef $$CachedSkillCatalogTableUpdateCompanionBuilder =
    CachedSkillCatalogCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> family,
      Value<int> rowid,
    });

class $$CachedSkillCatalogTableFilterComposer
    extends Composer<_$AppDatabase, $CachedSkillCatalogTable> {
  $$CachedSkillCatalogTableFilterComposer({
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

  ColumnFilters<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedSkillCatalogTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedSkillCatalogTable> {
  $$CachedSkillCatalogTableOrderingComposer({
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

  ColumnOrderings<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedSkillCatalogTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedSkillCatalogTable> {
  $$CachedSkillCatalogTableAnnotationComposer({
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

  GeneratedColumn<String> get family =>
      $composableBuilder(column: $table.family, builder: (column) => column);
}

class $$CachedSkillCatalogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedSkillCatalogTable,
          CachedSkillCatalogData,
          $$CachedSkillCatalogTableFilterComposer,
          $$CachedSkillCatalogTableOrderingComposer,
          $$CachedSkillCatalogTableAnnotationComposer,
          $$CachedSkillCatalogTableCreateCompanionBuilder,
          $$CachedSkillCatalogTableUpdateCompanionBuilder,
          (
            CachedSkillCatalogData,
            BaseReferences<
              _$AppDatabase,
              $CachedSkillCatalogTable,
              CachedSkillCatalogData
            >,
          ),
          CachedSkillCatalogData,
          PrefetchHooks Function()
        > {
  $$CachedSkillCatalogTableTableManager(
    _$AppDatabase db,
    $CachedSkillCatalogTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedSkillCatalogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedSkillCatalogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedSkillCatalogTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> family = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedSkillCatalogCompanion(
                id: id,
                name: name,
                family: family,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String family,
                Value<int> rowid = const Value.absent(),
              }) => CachedSkillCatalogCompanion.insert(
                id: id,
                name: name,
                family: family,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedSkillCatalogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedSkillCatalogTable,
      CachedSkillCatalogData,
      $$CachedSkillCatalogTableFilterComposer,
      $$CachedSkillCatalogTableOrderingComposer,
      $$CachedSkillCatalogTableAnnotationComposer,
      $$CachedSkillCatalogTableCreateCompanionBuilder,
      $$CachedSkillCatalogTableUpdateCompanionBuilder,
      (
        CachedSkillCatalogData,
        BaseReferences<
          _$AppDatabase,
          $CachedSkillCatalogTable,
          CachedSkillCatalogData
        >,
      ),
      CachedSkillCatalogData,
      PrefetchHooks Function()
    >;
typedef $$CachedUserSkillsTableCreateCompanionBuilder =
    CachedUserSkillsCompanion Function({
      required String skillId,
      required double totalXp,
      required double verifiedXp,
      required double ghostXp,
      required int level,
      required double levelFloorXp,
      Value<double?> nextLevelXp,
      Value<int> rowid,
    });
typedef $$CachedUserSkillsTableUpdateCompanionBuilder =
    CachedUserSkillsCompanion Function({
      Value<String> skillId,
      Value<double> totalXp,
      Value<double> verifiedXp,
      Value<double> ghostXp,
      Value<int> level,
      Value<double> levelFloorXp,
      Value<double?> nextLevelXp,
      Value<int> rowid,
    });

class $$CachedUserSkillsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedUserSkillsTable> {
  $$CachedUserSkillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalXp => $composableBuilder(
    column: $table.totalXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get verifiedXp => $composableBuilder(
    column: $table.verifiedXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ghostXp => $composableBuilder(
    column: $table.ghostXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get levelFloorXp => $composableBuilder(
    column: $table.levelFloorXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get nextLevelXp => $composableBuilder(
    column: $table.nextLevelXp,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedUserSkillsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedUserSkillsTable> {
  $$CachedUserSkillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalXp => $composableBuilder(
    column: $table.totalXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get verifiedXp => $composableBuilder(
    column: $table.verifiedXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ghostXp => $composableBuilder(
    column: $table.ghostXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get levelFloorXp => $composableBuilder(
    column: $table.levelFloorXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get nextLevelXp => $composableBuilder(
    column: $table.nextLevelXp,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedUserSkillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedUserSkillsTable> {
  $$CachedUserSkillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get skillId =>
      $composableBuilder(column: $table.skillId, builder: (column) => column);

  GeneratedColumn<double> get totalXp =>
      $composableBuilder(column: $table.totalXp, builder: (column) => column);

  GeneratedColumn<double> get verifiedXp => $composableBuilder(
    column: $table.verifiedXp,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ghostXp =>
      $composableBuilder(column: $table.ghostXp, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<double> get levelFloorXp => $composableBuilder(
    column: $table.levelFloorXp,
    builder: (column) => column,
  );

  GeneratedColumn<double> get nextLevelXp => $composableBuilder(
    column: $table.nextLevelXp,
    builder: (column) => column,
  );
}

class $$CachedUserSkillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedUserSkillsTable,
          CachedUserSkill,
          $$CachedUserSkillsTableFilterComposer,
          $$CachedUserSkillsTableOrderingComposer,
          $$CachedUserSkillsTableAnnotationComposer,
          $$CachedUserSkillsTableCreateCompanionBuilder,
          $$CachedUserSkillsTableUpdateCompanionBuilder,
          (
            CachedUserSkill,
            BaseReferences<
              _$AppDatabase,
              $CachedUserSkillsTable,
              CachedUserSkill
            >,
          ),
          CachedUserSkill,
          PrefetchHooks Function()
        > {
  $$CachedUserSkillsTableTableManager(
    _$AppDatabase db,
    $CachedUserSkillsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedUserSkillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedUserSkillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedUserSkillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> skillId = const Value.absent(),
                Value<double> totalXp = const Value.absent(),
                Value<double> verifiedXp = const Value.absent(),
                Value<double> ghostXp = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<double> levelFloorXp = const Value.absent(),
                Value<double?> nextLevelXp = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedUserSkillsCompanion(
                skillId: skillId,
                totalXp: totalXp,
                verifiedXp: verifiedXp,
                ghostXp: ghostXp,
                level: level,
                levelFloorXp: levelFloorXp,
                nextLevelXp: nextLevelXp,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String skillId,
                required double totalXp,
                required double verifiedXp,
                required double ghostXp,
                required int level,
                required double levelFloorXp,
                Value<double?> nextLevelXp = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedUserSkillsCompanion.insert(
                skillId: skillId,
                totalXp: totalXp,
                verifiedXp: verifiedXp,
                ghostXp: ghostXp,
                level: level,
                levelFloorXp: levelFloorXp,
                nextLevelXp: nextLevelXp,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedUserSkillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedUserSkillsTable,
      CachedUserSkill,
      $$CachedUserSkillsTableFilterComposer,
      $$CachedUserSkillsTableOrderingComposer,
      $$CachedUserSkillsTableAnnotationComposer,
      $$CachedUserSkillsTableCreateCompanionBuilder,
      $$CachedUserSkillsTableUpdateCompanionBuilder,
      (
        CachedUserSkill,
        BaseReferences<_$AppDatabase, $CachedUserSkillsTable, CachedUserSkill>,
      ),
      CachedUserSkill,
      PrefetchHooks Function()
    >;
typedef $$CachedSnapshotsTableCreateCompanionBuilder =
    CachedSnapshotsCompanion Function({
      required String date,
      required String attr,
      Value<double?> effort,
      Value<double?> capability,
      required double raw,
      required double shown,
      required double peak,
      Value<double?> floor,
      required String reasonJson,
      Value<int> rowid,
    });
typedef $$CachedSnapshotsTableUpdateCompanionBuilder =
    CachedSnapshotsCompanion Function({
      Value<String> date,
      Value<String> attr,
      Value<double?> effort,
      Value<double?> capability,
      Value<double> raw,
      Value<double> shown,
      Value<double> peak,
      Value<double?> floor,
      Value<String> reasonJson,
      Value<int> rowid,
    });

class $$CachedSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedSnapshotsTable> {
  $$CachedSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attr => $composableBuilder(
    column: $table.attr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get capability => $composableBuilder(
    column: $table.capability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get raw => $composableBuilder(
    column: $table.raw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get shown => $composableBuilder(
    column: $table.shown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get peak => $composableBuilder(
    column: $table.peak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get floor => $composableBuilder(
    column: $table.floor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonJson => $composableBuilder(
    column: $table.reasonJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedSnapshotsTable> {
  $$CachedSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attr => $composableBuilder(
    column: $table.attr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get capability => $composableBuilder(
    column: $table.capability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get raw => $composableBuilder(
    column: $table.raw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get shown => $composableBuilder(
    column: $table.shown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get peak => $composableBuilder(
    column: $table.peak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get floor => $composableBuilder(
    column: $table.floor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonJson => $composableBuilder(
    column: $table.reasonJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedSnapshotsTable> {
  $$CachedSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get attr =>
      $composableBuilder(column: $table.attr, builder: (column) => column);

  GeneratedColumn<double> get effort =>
      $composableBuilder(column: $table.effort, builder: (column) => column);

  GeneratedColumn<double> get capability => $composableBuilder(
    column: $table.capability,
    builder: (column) => column,
  );

  GeneratedColumn<double> get raw =>
      $composableBuilder(column: $table.raw, builder: (column) => column);

  GeneratedColumn<double> get shown =>
      $composableBuilder(column: $table.shown, builder: (column) => column);

  GeneratedColumn<double> get peak =>
      $composableBuilder(column: $table.peak, builder: (column) => column);

  GeneratedColumn<double> get floor =>
      $composableBuilder(column: $table.floor, builder: (column) => column);

  GeneratedColumn<String> get reasonJson => $composableBuilder(
    column: $table.reasonJson,
    builder: (column) => column,
  );
}

class $$CachedSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedSnapshotsTable,
          CachedSnapshot,
          $$CachedSnapshotsTableFilterComposer,
          $$CachedSnapshotsTableOrderingComposer,
          $$CachedSnapshotsTableAnnotationComposer,
          $$CachedSnapshotsTableCreateCompanionBuilder,
          $$CachedSnapshotsTableUpdateCompanionBuilder,
          (
            CachedSnapshot,
            BaseReferences<
              _$AppDatabase,
              $CachedSnapshotsTable,
              CachedSnapshot
            >,
          ),
          CachedSnapshot,
          PrefetchHooks Function()
        > {
  $$CachedSnapshotsTableTableManager(
    _$AppDatabase db,
    $CachedSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<String> attr = const Value.absent(),
                Value<double?> effort = const Value.absent(),
                Value<double?> capability = const Value.absent(),
                Value<double> raw = const Value.absent(),
                Value<double> shown = const Value.absent(),
                Value<double> peak = const Value.absent(),
                Value<double?> floor = const Value.absent(),
                Value<String> reasonJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedSnapshotsCompanion(
                date: date,
                attr: attr,
                effort: effort,
                capability: capability,
                raw: raw,
                shown: shown,
                peak: peak,
                floor: floor,
                reasonJson: reasonJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                required String attr,
                Value<double?> effort = const Value.absent(),
                Value<double?> capability = const Value.absent(),
                required double raw,
                required double shown,
                required double peak,
                Value<double?> floor = const Value.absent(),
                required String reasonJson,
                Value<int> rowid = const Value.absent(),
              }) => CachedSnapshotsCompanion.insert(
                date: date,
                attr: attr,
                effort: effort,
                capability: capability,
                raw: raw,
                shown: shown,
                peak: peak,
                floor: floor,
                reasonJson: reasonJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedSnapshotsTable,
      CachedSnapshot,
      $$CachedSnapshotsTableFilterComposer,
      $$CachedSnapshotsTableOrderingComposer,
      $$CachedSnapshotsTableAnnotationComposer,
      $$CachedSnapshotsTableCreateCompanionBuilder,
      $$CachedSnapshotsTableUpdateCompanionBuilder,
      (
        CachedSnapshot,
        BaseReferences<_$AppDatabase, $CachedSnapshotsTable, CachedSnapshot>,
      ),
      CachedSnapshot,
      PrefetchHooks Function()
    >;
typedef $$CachedSignalsTableCreateCompanionBuilder =
    CachedSignalsCompanion Function({
      required String id,
      required String attr,
      required String kind,
      required double value,
      required double percentile,
      required String measuredAt,
      Value<int> rowid,
    });
typedef $$CachedSignalsTableUpdateCompanionBuilder =
    CachedSignalsCompanion Function({
      Value<String> id,
      Value<String> attr,
      Value<String> kind,
      Value<double> value,
      Value<double> percentile,
      Value<String> measuredAt,
      Value<int> rowid,
    });

class $$CachedSignalsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedSignalsTable> {
  $$CachedSignalsTableFilterComposer({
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

  ColumnFilters<String> get attr => $composableBuilder(
    column: $table.attr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get percentile => $composableBuilder(
    column: $table.percentile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedSignalsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedSignalsTable> {
  $$CachedSignalsTableOrderingComposer({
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

  ColumnOrderings<String> get attr => $composableBuilder(
    column: $table.attr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get percentile => $composableBuilder(
    column: $table.percentile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedSignalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedSignalsTable> {
  $$CachedSignalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get attr =>
      $composableBuilder(column: $table.attr, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<double> get percentile => $composableBuilder(
    column: $table.percentile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get measuredAt => $composableBuilder(
    column: $table.measuredAt,
    builder: (column) => column,
  );
}

class $$CachedSignalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedSignalsTable,
          CachedSignal,
          $$CachedSignalsTableFilterComposer,
          $$CachedSignalsTableOrderingComposer,
          $$CachedSignalsTableAnnotationComposer,
          $$CachedSignalsTableCreateCompanionBuilder,
          $$CachedSignalsTableUpdateCompanionBuilder,
          (
            CachedSignal,
            BaseReferences<_$AppDatabase, $CachedSignalsTable, CachedSignal>,
          ),
          CachedSignal,
          PrefetchHooks Function()
        > {
  $$CachedSignalsTableTableManager(_$AppDatabase db, $CachedSignalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedSignalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedSignalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedSignalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> attr = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<double> percentile = const Value.absent(),
                Value<String> measuredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedSignalsCompanion(
                id: id,
                attr: attr,
                kind: kind,
                value: value,
                percentile: percentile,
                measuredAt: measuredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String attr,
                required String kind,
                required double value,
                required double percentile,
                required String measuredAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedSignalsCompanion.insert(
                id: id,
                attr: attr,
                kind: kind,
                value: value,
                percentile: percentile,
                measuredAt: measuredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedSignalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedSignalsTable,
      CachedSignal,
      $$CachedSignalsTableFilterComposer,
      $$CachedSignalsTableOrderingComposer,
      $$CachedSignalsTableAnnotationComposer,
      $$CachedSignalsTableCreateCompanionBuilder,
      $$CachedSignalsTableUpdateCompanionBuilder,
      (
        CachedSignal,
        BaseReferences<_$AppDatabase, $CachedSignalsTable, CachedSignal>,
      ),
      CachedSignal,
      PrefetchHooks Function()
    >;
typedef $$CachedSourcesTableCreateCompanionBuilder =
    CachedSourcesCompanion Function({
      required String id,
      required String kind,
      required String status,
      Value<String?> lastSyncAt,
      Value<int> rowid,
    });
typedef $$CachedSourcesTableUpdateCompanionBuilder =
    CachedSourcesCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> status,
      Value<String?> lastSyncAt,
      Value<int> rowid,
    });

class $$CachedSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedSourcesTable> {
  $$CachedSourcesTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedSourcesTable> {
  $$CachedSourcesTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedSourcesTable> {
  $$CachedSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => column,
  );
}

class $$CachedSourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedSourcesTable,
          CachedSource,
          $$CachedSourcesTableFilterComposer,
          $$CachedSourcesTableOrderingComposer,
          $$CachedSourcesTableAnnotationComposer,
          $$CachedSourcesTableCreateCompanionBuilder,
          $$CachedSourcesTableUpdateCompanionBuilder,
          (
            CachedSource,
            BaseReferences<_$AppDatabase, $CachedSourcesTable, CachedSource>,
          ),
          CachedSource,
          PrefetchHooks Function()
        > {
  $$CachedSourcesTableTableManager(_$AppDatabase db, $CachedSourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> lastSyncAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedSourcesCompanion(
                id: id,
                kind: kind,
                status: status,
                lastSyncAt: lastSyncAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String status,
                Value<String?> lastSyncAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedSourcesCompanion.insert(
                id: id,
                kind: kind,
                status: status,
                lastSyncAt: lastSyncAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedSourcesTable,
      CachedSource,
      $$CachedSourcesTableFilterComposer,
      $$CachedSourcesTableOrderingComposer,
      $$CachedSourcesTableAnnotationComposer,
      $$CachedSourcesTableCreateCompanionBuilder,
      $$CachedSourcesTableUpdateCompanionBuilder,
      (
        CachedSource,
        BaseReferences<_$AppDatabase, $CachedSourcesTable, CachedSource>,
      ),
      CachedSource,
      PrefetchHooks Function()
    >;
typedef $$CachedEventsTableCreateCompanionBuilder =
    CachedEventsCompanion Function({
      required String id,
      required String kind,
      Value<String?> activity,
      required String startAt,
      required String endAt,
      required String quantityJson,
      required String tier,
      Value<String?> holdReason,
      required bool merged,
      Value<String?> proofRef,
      Value<String?> sourceKind,
      Value<int> rowid,
    });
typedef $$CachedEventsTableUpdateCompanionBuilder =
    CachedEventsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String?> activity,
      Value<String> startAt,
      Value<String> endAt,
      Value<String> quantityJson,
      Value<String> tier,
      Value<String?> holdReason,
      Value<bool> merged,
      Value<String?> proofRef,
      Value<String?> sourceKind,
      Value<int> rowid,
    });

class $$CachedEventsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedEventsTable> {
  $$CachedEventsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityJson => $composableBuilder(
    column: $table.quantityJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get holdReason => $composableBuilder(
    column: $table.holdReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get merged => $composableBuilder(
    column: $table.merged,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proofRef => $composableBuilder(
    column: $table.proofRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedEventsTable> {
  $$CachedEventsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityJson => $composableBuilder(
    column: $table.quantityJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get holdReason => $composableBuilder(
    column: $table.holdReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get merged => $composableBuilder(
    column: $table.merged,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proofRef => $composableBuilder(
    column: $table.proofRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedEventsTable> {
  $$CachedEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get activity =>
      $composableBuilder(column: $table.activity, builder: (column) => column);

  GeneratedColumn<String> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<String> get endAt =>
      $composableBuilder(column: $table.endAt, builder: (column) => column);

  GeneratedColumn<String> get quantityJson => $composableBuilder(
    column: $table.quantityJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tier =>
      $composableBuilder(column: $table.tier, builder: (column) => column);

  GeneratedColumn<String> get holdReason => $composableBuilder(
    column: $table.holdReason,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get merged =>
      $composableBuilder(column: $table.merged, builder: (column) => column);

  GeneratedColumn<String> get proofRef =>
      $composableBuilder(column: $table.proofRef, builder: (column) => column);

  GeneratedColumn<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => column,
  );
}

class $$CachedEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedEventsTable,
          CachedEvent,
          $$CachedEventsTableFilterComposer,
          $$CachedEventsTableOrderingComposer,
          $$CachedEventsTableAnnotationComposer,
          $$CachedEventsTableCreateCompanionBuilder,
          $$CachedEventsTableUpdateCompanionBuilder,
          (
            CachedEvent,
            BaseReferences<_$AppDatabase, $CachedEventsTable, CachedEvent>,
          ),
          CachedEvent,
          PrefetchHooks Function()
        > {
  $$CachedEventsTableTableManager(_$AppDatabase db, $CachedEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> activity = const Value.absent(),
                Value<String> startAt = const Value.absent(),
                Value<String> endAt = const Value.absent(),
                Value<String> quantityJson = const Value.absent(),
                Value<String> tier = const Value.absent(),
                Value<String?> holdReason = const Value.absent(),
                Value<bool> merged = const Value.absent(),
                Value<String?> proofRef = const Value.absent(),
                Value<String?> sourceKind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedEventsCompanion(
                id: id,
                kind: kind,
                activity: activity,
                startAt: startAt,
                endAt: endAt,
                quantityJson: quantityJson,
                tier: tier,
                holdReason: holdReason,
                merged: merged,
                proofRef: proofRef,
                sourceKind: sourceKind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                Value<String?> activity = const Value.absent(),
                required String startAt,
                required String endAt,
                required String quantityJson,
                required String tier,
                Value<String?> holdReason = const Value.absent(),
                required bool merged,
                Value<String?> proofRef = const Value.absent(),
                Value<String?> sourceKind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedEventsCompanion.insert(
                id: id,
                kind: kind,
                activity: activity,
                startAt: startAt,
                endAt: endAt,
                quantityJson: quantityJson,
                tier: tier,
                holdReason: holdReason,
                merged: merged,
                proofRef: proofRef,
                sourceKind: sourceKind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedEventsTable,
      CachedEvent,
      $$CachedEventsTableFilterComposer,
      $$CachedEventsTableOrderingComposer,
      $$CachedEventsTableAnnotationComposer,
      $$CachedEventsTableCreateCompanionBuilder,
      $$CachedEventsTableUpdateCompanionBuilder,
      (
        CachedEvent,
        BaseReferences<_$AppDatabase, $CachedEventsTable, CachedEvent>,
      ),
      CachedEvent,
      PrefetchHooks Function()
    >;
typedef $$CachedLedgerTableCreateCompanionBuilder =
    CachedLedgerCompanion Function({
      Value<int> rowId,
      Value<String?> eventId,
      required String skillId,
      required String day,
      required double effXp,
      required double awardedXp,
      required double ghostXp,
    });
typedef $$CachedLedgerTableUpdateCompanionBuilder =
    CachedLedgerCompanion Function({
      Value<int> rowId,
      Value<String?> eventId,
      Value<String> skillId,
      Value<String> day,
      Value<double> effXp,
      Value<double> awardedXp,
      Value<double> ghostXp,
    });

class $$CachedLedgerTableFilterComposer
    extends Composer<_$AppDatabase, $CachedLedgerTable> {
  $$CachedLedgerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get effXp => $composableBuilder(
    column: $table.effXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get awardedXp => $composableBuilder(
    column: $table.awardedXp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ghostXp => $composableBuilder(
    column: $table.ghostXp,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedLedgerTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedLedgerTable> {
  $$CachedLedgerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get effXp => $composableBuilder(
    column: $table.effXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get awardedXp => $composableBuilder(
    column: $table.awardedXp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ghostXp => $composableBuilder(
    column: $table.ghostXp,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedLedgerTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedLedgerTable> {
  $$CachedLedgerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get skillId =>
      $composableBuilder(column: $table.skillId, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<double> get effXp =>
      $composableBuilder(column: $table.effXp, builder: (column) => column);

  GeneratedColumn<double> get awardedXp =>
      $composableBuilder(column: $table.awardedXp, builder: (column) => column);

  GeneratedColumn<double> get ghostXp =>
      $composableBuilder(column: $table.ghostXp, builder: (column) => column);
}

class $$CachedLedgerTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedLedgerTable,
          CachedLedgerData,
          $$CachedLedgerTableFilterComposer,
          $$CachedLedgerTableOrderingComposer,
          $$CachedLedgerTableAnnotationComposer,
          $$CachedLedgerTableCreateCompanionBuilder,
          $$CachedLedgerTableUpdateCompanionBuilder,
          (
            CachedLedgerData,
            BaseReferences<_$AppDatabase, $CachedLedgerTable, CachedLedgerData>,
          ),
          CachedLedgerData,
          PrefetchHooks Function()
        > {
  $$CachedLedgerTableTableManager(_$AppDatabase db, $CachedLedgerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedLedgerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedLedgerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedLedgerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> rowId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String> skillId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<double> effXp = const Value.absent(),
                Value<double> awardedXp = const Value.absent(),
                Value<double> ghostXp = const Value.absent(),
              }) => CachedLedgerCompanion(
                rowId: rowId,
                eventId: eventId,
                skillId: skillId,
                day: day,
                effXp: effXp,
                awardedXp: awardedXp,
                ghostXp: ghostXp,
              ),
          createCompanionCallback:
              ({
                Value<int> rowId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                required String skillId,
                required String day,
                required double effXp,
                required double awardedXp,
                required double ghostXp,
              }) => CachedLedgerCompanion.insert(
                rowId: rowId,
                eventId: eventId,
                skillId: skillId,
                day: day,
                effXp: effXp,
                awardedXp: awardedXp,
                ghostXp: ghostXp,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedLedgerTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedLedgerTable,
      CachedLedgerData,
      $$CachedLedgerTableFilterComposer,
      $$CachedLedgerTableOrderingComposer,
      $$CachedLedgerTableAnnotationComposer,
      $$CachedLedgerTableCreateCompanionBuilder,
      $$CachedLedgerTableUpdateCompanionBuilder,
      (
        CachedLedgerData,
        BaseReferences<_$AppDatabase, $CachedLedgerTable, CachedLedgerData>,
      ),
      CachedLedgerData,
      PrefetchHooks Function()
    >;
typedef $$CachedHabitsTableCreateCompanionBuilder =
    CachedHabitsCompanion Function({
      required String id,
      required String name,
      required bool verified,
      Value<String?> ruleJson,
      required String weekdaysJson,
      required String createdOn,
      required bool archived,
      Value<int> rowid,
    });
typedef $$CachedHabitsTableUpdateCompanionBuilder =
    CachedHabitsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<bool> verified,
      Value<String?> ruleJson,
      Value<String> weekdaysJson,
      Value<String> createdOn,
      Value<bool> archived,
      Value<int> rowid,
    });

class $$CachedHabitsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedHabitsTable> {
  $$CachedHabitsTableFilterComposer({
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

  ColumnFilters<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleJson => $composableBuilder(
    column: $table.ruleJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weekdaysJson => $composableBuilder(
    column: $table.weekdaysJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdOn => $composableBuilder(
    column: $table.createdOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedHabitsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedHabitsTable> {
  $$CachedHabitsTableOrderingComposer({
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

  ColumnOrderings<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleJson => $composableBuilder(
    column: $table.ruleJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weekdaysJson => $composableBuilder(
    column: $table.weekdaysJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdOn => $composableBuilder(
    column: $table.createdOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedHabitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedHabitsTable> {
  $$CachedHabitsTableAnnotationComposer({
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

  GeneratedColumn<bool> get verified =>
      $composableBuilder(column: $table.verified, builder: (column) => column);

  GeneratedColumn<String> get ruleJson =>
      $composableBuilder(column: $table.ruleJson, builder: (column) => column);

  GeneratedColumn<String> get weekdaysJson => $composableBuilder(
    column: $table.weekdaysJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdOn =>
      $composableBuilder(column: $table.createdOn, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);
}

class $$CachedHabitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedHabitsTable,
          CachedHabit,
          $$CachedHabitsTableFilterComposer,
          $$CachedHabitsTableOrderingComposer,
          $$CachedHabitsTableAnnotationComposer,
          $$CachedHabitsTableCreateCompanionBuilder,
          $$CachedHabitsTableUpdateCompanionBuilder,
          (
            CachedHabit,
            BaseReferences<_$AppDatabase, $CachedHabitsTable, CachedHabit>,
          ),
          CachedHabit,
          PrefetchHooks Function()
        > {
  $$CachedHabitsTableTableManager(_$AppDatabase db, $CachedHabitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedHabitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedHabitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedHabitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                Value<String?> ruleJson = const Value.absent(),
                Value<String> weekdaysJson = const Value.absent(),
                Value<String> createdOn = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedHabitsCompanion(
                id: id,
                name: name,
                verified: verified,
                ruleJson: ruleJson,
                weekdaysJson: weekdaysJson,
                createdOn: createdOn,
                archived: archived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required bool verified,
                Value<String?> ruleJson = const Value.absent(),
                required String weekdaysJson,
                required String createdOn,
                required bool archived,
                Value<int> rowid = const Value.absent(),
              }) => CachedHabitsCompanion.insert(
                id: id,
                name: name,
                verified: verified,
                ruleJson: ruleJson,
                weekdaysJson: weekdaysJson,
                createdOn: createdOn,
                archived: archived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedHabitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedHabitsTable,
      CachedHabit,
      $$CachedHabitsTableFilterComposer,
      $$CachedHabitsTableOrderingComposer,
      $$CachedHabitsTableAnnotationComposer,
      $$CachedHabitsTableCreateCompanionBuilder,
      $$CachedHabitsTableUpdateCompanionBuilder,
      (
        CachedHabit,
        BaseReferences<_$AppDatabase, $CachedHabitsTable, CachedHabit>,
      ),
      CachedHabit,
      PrefetchHooks Function()
    >;
typedef $$CachedHabitChecksTableCreateCompanionBuilder =
    CachedHabitChecksCompanion Function({
      required String habitId,
      required String date,
      required bool passed,
      required String source,
      Value<int> rowid,
    });
typedef $$CachedHabitChecksTableUpdateCompanionBuilder =
    CachedHabitChecksCompanion Function({
      Value<String> habitId,
      Value<String> date,
      Value<bool> passed,
      Value<String> source,
      Value<int> rowid,
    });

class $$CachedHabitChecksTableFilterComposer
    extends Composer<_$AppDatabase, $CachedHabitChecksTable> {
  $$CachedHabitChecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get habitId => $composableBuilder(
    column: $table.habitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedHabitChecksTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedHabitChecksTable> {
  $$CachedHabitChecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get habitId => $composableBuilder(
    column: $table.habitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedHabitChecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedHabitChecksTable> {
  $$CachedHabitChecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get habitId =>
      $composableBuilder(column: $table.habitId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get passed =>
      $composableBuilder(column: $table.passed, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$CachedHabitChecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedHabitChecksTable,
          CachedHabitCheck,
          $$CachedHabitChecksTableFilterComposer,
          $$CachedHabitChecksTableOrderingComposer,
          $$CachedHabitChecksTableAnnotationComposer,
          $$CachedHabitChecksTableCreateCompanionBuilder,
          $$CachedHabitChecksTableUpdateCompanionBuilder,
          (
            CachedHabitCheck,
            BaseReferences<
              _$AppDatabase,
              $CachedHabitChecksTable,
              CachedHabitCheck
            >,
          ),
          CachedHabitCheck,
          PrefetchHooks Function()
        > {
  $$CachedHabitChecksTableTableManager(
    _$AppDatabase db,
    $CachedHabitChecksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedHabitChecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedHabitChecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedHabitChecksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> habitId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<bool> passed = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedHabitChecksCompanion(
                habitId: habitId,
                date: date,
                passed: passed,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String habitId,
                required String date,
                required bool passed,
                required String source,
                Value<int> rowid = const Value.absent(),
              }) => CachedHabitChecksCompanion.insert(
                habitId: habitId,
                date: date,
                passed: passed,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedHabitChecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedHabitChecksTable,
      CachedHabitCheck,
      $$CachedHabitChecksTableFilterComposer,
      $$CachedHabitChecksTableOrderingComposer,
      $$CachedHabitChecksTableAnnotationComposer,
      $$CachedHabitChecksTableCreateCompanionBuilder,
      $$CachedHabitChecksTableUpdateCompanionBuilder,
      (
        CachedHabitCheck,
        BaseReferences<
          _$AppDatabase,
          $CachedHabitChecksTable,
          CachedHabitCheck
        >,
      ),
      CachedHabitCheck,
      PrefetchHooks Function()
    >;
typedef $$CachedQuestsTableCreateCompanionBuilder =
    CachedQuestsCompanion Function({
      required String id,
      required String scope,
      required String periodStart,
      required String periodEnd,
      required int slot,
      required String type,
      required String title,
      required String paramsJson,
      required double target,
      required double progress,
      required String status,
      Value<String?> completedOn,
      Value<int> rowid,
    });
typedef $$CachedQuestsTableUpdateCompanionBuilder =
    CachedQuestsCompanion Function({
      Value<String> id,
      Value<String> scope,
      Value<String> periodStart,
      Value<String> periodEnd,
      Value<int> slot,
      Value<String> type,
      Value<String> title,
      Value<String> paramsJson,
      Value<double> target,
      Value<double> progress,
      Value<String> status,
      Value<String?> completedOn,
      Value<int> rowid,
    });

class $$CachedQuestsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedQuestsTable> {
  $$CachedQuestsTableFilterComposer({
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

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paramsJson => $composableBuilder(
    column: $table.paramsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedOn => $composableBuilder(
    column: $table.completedOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedQuestsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedQuestsTable> {
  $$CachedQuestsTableOrderingComposer({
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

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paramsJson => $composableBuilder(
    column: $table.paramsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedOn => $composableBuilder(
    column: $table.completedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedQuestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedQuestsTable> {
  $$CachedQuestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get paramsJson => $composableBuilder(
    column: $table.paramsJson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get completedOn => $composableBuilder(
    column: $table.completedOn,
    builder: (column) => column,
  );
}

class $$CachedQuestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedQuestsTable,
          CachedQuest,
          $$CachedQuestsTableFilterComposer,
          $$CachedQuestsTableOrderingComposer,
          $$CachedQuestsTableAnnotationComposer,
          $$CachedQuestsTableCreateCompanionBuilder,
          $$CachedQuestsTableUpdateCompanionBuilder,
          (
            CachedQuest,
            BaseReferences<_$AppDatabase, $CachedQuestsTable, CachedQuest>,
          ),
          CachedQuest,
          PrefetchHooks Function()
        > {
  $$CachedQuestsTableTableManager(_$AppDatabase db, $CachedQuestsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedQuestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedQuestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedQuestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<String> periodStart = const Value.absent(),
                Value<String> periodEnd = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> paramsJson = const Value.absent(),
                Value<double> target = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> completedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedQuestsCompanion(
                id: id,
                scope: scope,
                periodStart: periodStart,
                periodEnd: periodEnd,
                slot: slot,
                type: type,
                title: title,
                paramsJson: paramsJson,
                target: target,
                progress: progress,
                status: status,
                completedOn: completedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String scope,
                required String periodStart,
                required String periodEnd,
                required int slot,
                required String type,
                required String title,
                required String paramsJson,
                required double target,
                required double progress,
                required String status,
                Value<String?> completedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedQuestsCompanion.insert(
                id: id,
                scope: scope,
                periodStart: periodStart,
                periodEnd: periodEnd,
                slot: slot,
                type: type,
                title: title,
                paramsJson: paramsJson,
                target: target,
                progress: progress,
                status: status,
                completedOn: completedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedQuestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedQuestsTable,
      CachedQuest,
      $$CachedQuestsTableFilterComposer,
      $$CachedQuestsTableOrderingComposer,
      $$CachedQuestsTableAnnotationComposer,
      $$CachedQuestsTableCreateCompanionBuilder,
      $$CachedQuestsTableUpdateCompanionBuilder,
      (
        CachedQuest,
        BaseReferences<_$AppDatabase, $CachedQuestsTable, CachedQuest>,
      ),
      CachedQuest,
      PrefetchHooks Function()
    >;
typedef $$CachedTodosTableCreateCompanionBuilder =
    CachedTodosCompanion Function({
      required String id,
      required String title,
      required String category,
      required String size,
      required String kind,
      Value<String?> skillId,
      Value<String?> linkRuleJson,
      Value<String?> dueOn,
      Value<String?> doneAt,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$CachedTodosTableUpdateCompanionBuilder =
    CachedTodosCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> category,
      Value<String> size,
      Value<String> kind,
      Value<String?> skillId,
      Value<String?> linkRuleJson,
      Value<String?> dueOn,
      Value<String?> doneAt,
      Value<String> createdAt,
      Value<int> rowid,
    });

class $$CachedTodosTableFilterComposer
    extends Composer<_$AppDatabase, $CachedTodosTable> {
  $$CachedTodosTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkRuleJson => $composableBuilder(
    column: $table.linkRuleJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueOn => $composableBuilder(
    column: $table.dueOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedTodosTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedTodosTable> {
  $$CachedTodosTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkRuleJson => $composableBuilder(
    column: $table.linkRuleJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueOn => $composableBuilder(
    column: $table.dueOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedTodosTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedTodosTable> {
  $$CachedTodosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get skillId =>
      $composableBuilder(column: $table.skillId, builder: (column) => column);

  GeneratedColumn<String> get linkRuleJson => $composableBuilder(
    column: $table.linkRuleJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dueOn =>
      $composableBuilder(column: $table.dueOn, builder: (column) => column);

  GeneratedColumn<String> get doneAt =>
      $composableBuilder(column: $table.doneAt, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CachedTodosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedTodosTable,
          CachedTodo,
          $$CachedTodosTableFilterComposer,
          $$CachedTodosTableOrderingComposer,
          $$CachedTodosTableAnnotationComposer,
          $$CachedTodosTableCreateCompanionBuilder,
          $$CachedTodosTableUpdateCompanionBuilder,
          (
            CachedTodo,
            BaseReferences<_$AppDatabase, $CachedTodosTable, CachedTodo>,
          ),
          CachedTodo,
          PrefetchHooks Function()
        > {
  $$CachedTodosTableTableManager(_$AppDatabase db, $CachedTodosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedTodosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedTodosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedTodosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> size = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> skillId = const Value.absent(),
                Value<String?> linkRuleJson = const Value.absent(),
                Value<String?> dueOn = const Value.absent(),
                Value<String?> doneAt = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedTodosCompanion(
                id: id,
                title: title,
                category: category,
                size: size,
                kind: kind,
                skillId: skillId,
                linkRuleJson: linkRuleJson,
                dueOn: dueOn,
                doneAt: doneAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String category,
                required String size,
                required String kind,
                Value<String?> skillId = const Value.absent(),
                Value<String?> linkRuleJson = const Value.absent(),
                Value<String?> dueOn = const Value.absent(),
                Value<String?> doneAt = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedTodosCompanion.insert(
                id: id,
                title: title,
                category: category,
                size: size,
                kind: kind,
                skillId: skillId,
                linkRuleJson: linkRuleJson,
                dueOn: dueOn,
                doneAt: doneAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedTodosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedTodosTable,
      CachedTodo,
      $$CachedTodosTableFilterComposer,
      $$CachedTodosTableOrderingComposer,
      $$CachedTodosTableAnnotationComposer,
      $$CachedTodosTableCreateCompanionBuilder,
      $$CachedTodosTableUpdateCompanionBuilder,
      (
        CachedTodo,
        BaseReferences<_$AppDatabase, $CachedTodosTable, CachedTodo>,
      ),
      CachedTodo,
      PrefetchHooks Function()
    >;
typedef $$CachedOnboardingTableCreateCompanionBuilder =
    CachedOnboardingCompanion Function({
      Value<int> id,
      Value<String?> displayName,
      required String avatarJson,
      required String focusGoalsJson,
      Value<String?> targetClassId,
      Value<String?> prologueCompletedAt,
      Value<String?> trainingStartedAt,
      Value<String?> trainingBeforeJson,
      Value<String?> trainingFinishedAt,
      Value<String?> trainingDismissedAt,
      Value<String?> classesJson,
      Value<String?> mainClassId,
      Value<String?> displayedTitle,
    });
typedef $$CachedOnboardingTableUpdateCompanionBuilder =
    CachedOnboardingCompanion Function({
      Value<int> id,
      Value<String?> displayName,
      Value<String> avatarJson,
      Value<String> focusGoalsJson,
      Value<String?> targetClassId,
      Value<String?> prologueCompletedAt,
      Value<String?> trainingStartedAt,
      Value<String?> trainingBeforeJson,
      Value<String?> trainingFinishedAt,
      Value<String?> trainingDismissedAt,
      Value<String?> classesJson,
      Value<String?> mainClassId,
      Value<String?> displayedTitle,
    });

class $$CachedOnboardingTableFilterComposer
    extends Composer<_$AppDatabase, $CachedOnboardingTable> {
  $$CachedOnboardingTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarJson => $composableBuilder(
    column: $table.avatarJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get focusGoalsJson => $composableBuilder(
    column: $table.focusGoalsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetClassId => $composableBuilder(
    column: $table.targetClassId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prologueCompletedAt => $composableBuilder(
    column: $table.prologueCompletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trainingStartedAt => $composableBuilder(
    column: $table.trainingStartedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trainingBeforeJson => $composableBuilder(
    column: $table.trainingBeforeJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trainingFinishedAt => $composableBuilder(
    column: $table.trainingFinishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trainingDismissedAt => $composableBuilder(
    column: $table.trainingDismissedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classesJson => $composableBuilder(
    column: $table.classesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mainClassId => $composableBuilder(
    column: $table.mainClassId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayedTitle => $composableBuilder(
    column: $table.displayedTitle,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedOnboardingTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedOnboardingTable> {
  $$CachedOnboardingTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarJson => $composableBuilder(
    column: $table.avatarJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focusGoalsJson => $composableBuilder(
    column: $table.focusGoalsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetClassId => $composableBuilder(
    column: $table.targetClassId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prologueCompletedAt => $composableBuilder(
    column: $table.prologueCompletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trainingStartedAt => $composableBuilder(
    column: $table.trainingStartedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trainingBeforeJson => $composableBuilder(
    column: $table.trainingBeforeJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trainingFinishedAt => $composableBuilder(
    column: $table.trainingFinishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trainingDismissedAt => $composableBuilder(
    column: $table.trainingDismissedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classesJson => $composableBuilder(
    column: $table.classesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mainClassId => $composableBuilder(
    column: $table.mainClassId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayedTitle => $composableBuilder(
    column: $table.displayedTitle,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedOnboardingTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedOnboardingTable> {
  $$CachedOnboardingTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarJson => $composableBuilder(
    column: $table.avatarJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get focusGoalsJson => $composableBuilder(
    column: $table.focusGoalsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetClassId => $composableBuilder(
    column: $table.targetClassId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get prologueCompletedAt => $composableBuilder(
    column: $table.prologueCompletedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trainingStartedAt => $composableBuilder(
    column: $table.trainingStartedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trainingBeforeJson => $composableBuilder(
    column: $table.trainingBeforeJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trainingFinishedAt => $composableBuilder(
    column: $table.trainingFinishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trainingDismissedAt => $composableBuilder(
    column: $table.trainingDismissedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get classesJson => $composableBuilder(
    column: $table.classesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mainClassId => $composableBuilder(
    column: $table.mainClassId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayedTitle => $composableBuilder(
    column: $table.displayedTitle,
    builder: (column) => column,
  );
}

class $$CachedOnboardingTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedOnboardingTable,
          CachedOnboardingData,
          $$CachedOnboardingTableFilterComposer,
          $$CachedOnboardingTableOrderingComposer,
          $$CachedOnboardingTableAnnotationComposer,
          $$CachedOnboardingTableCreateCompanionBuilder,
          $$CachedOnboardingTableUpdateCompanionBuilder,
          (
            CachedOnboardingData,
            BaseReferences<
              _$AppDatabase,
              $CachedOnboardingTable,
              CachedOnboardingData
            >,
          ),
          CachedOnboardingData,
          PrefetchHooks Function()
        > {
  $$CachedOnboardingTableTableManager(
    _$AppDatabase db,
    $CachedOnboardingTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedOnboardingTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedOnboardingTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedOnboardingTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> avatarJson = const Value.absent(),
                Value<String> focusGoalsJson = const Value.absent(),
                Value<String?> targetClassId = const Value.absent(),
                Value<String?> prologueCompletedAt = const Value.absent(),
                Value<String?> trainingStartedAt = const Value.absent(),
                Value<String?> trainingBeforeJson = const Value.absent(),
                Value<String?> trainingFinishedAt = const Value.absent(),
                Value<String?> trainingDismissedAt = const Value.absent(),
                Value<String?> classesJson = const Value.absent(),
                Value<String?> mainClassId = const Value.absent(),
                Value<String?> displayedTitle = const Value.absent(),
              }) => CachedOnboardingCompanion(
                id: id,
                displayName: displayName,
                avatarJson: avatarJson,
                focusGoalsJson: focusGoalsJson,
                targetClassId: targetClassId,
                prologueCompletedAt: prologueCompletedAt,
                trainingStartedAt: trainingStartedAt,
                trainingBeforeJson: trainingBeforeJson,
                trainingFinishedAt: trainingFinishedAt,
                trainingDismissedAt: trainingDismissedAt,
                classesJson: classesJson,
                mainClassId: mainClassId,
                displayedTitle: displayedTitle,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                required String avatarJson,
                required String focusGoalsJson,
                Value<String?> targetClassId = const Value.absent(),
                Value<String?> prologueCompletedAt = const Value.absent(),
                Value<String?> trainingStartedAt = const Value.absent(),
                Value<String?> trainingBeforeJson = const Value.absent(),
                Value<String?> trainingFinishedAt = const Value.absent(),
                Value<String?> trainingDismissedAt = const Value.absent(),
                Value<String?> classesJson = const Value.absent(),
                Value<String?> mainClassId = const Value.absent(),
                Value<String?> displayedTitle = const Value.absent(),
              }) => CachedOnboardingCompanion.insert(
                id: id,
                displayName: displayName,
                avatarJson: avatarJson,
                focusGoalsJson: focusGoalsJson,
                targetClassId: targetClassId,
                prologueCompletedAt: prologueCompletedAt,
                trainingStartedAt: trainingStartedAt,
                trainingBeforeJson: trainingBeforeJson,
                trainingFinishedAt: trainingFinishedAt,
                trainingDismissedAt: trainingDismissedAt,
                classesJson: classesJson,
                mainClassId: mainClassId,
                displayedTitle: displayedTitle,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedOnboardingTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedOnboardingTable,
      CachedOnboardingData,
      $$CachedOnboardingTableFilterComposer,
      $$CachedOnboardingTableOrderingComposer,
      $$CachedOnboardingTableAnnotationComposer,
      $$CachedOnboardingTableCreateCompanionBuilder,
      $$CachedOnboardingTableUpdateCompanionBuilder,
      (
        CachedOnboardingData,
        BaseReferences<
          _$AppDatabase,
          $CachedOnboardingTable,
          CachedOnboardingData
        >,
      ),
      CachedOnboardingData,
      PrefetchHooks Function()
    >;
typedef $$CachedTrainingProgressTableCreateCompanionBuilder =
    CachedTrainingProgressCompanion Function({
      Value<int> chapter,
      required String status,
    });
typedef $$CachedTrainingProgressTableUpdateCompanionBuilder =
    CachedTrainingProgressCompanion Function({
      Value<int> chapter,
      Value<String> status,
    });

class $$CachedTrainingProgressTableFilterComposer
    extends Composer<_$AppDatabase, $CachedTrainingProgressTable> {
  $$CachedTrainingProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedTrainingProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedTrainingProgressTable> {
  $$CachedTrainingProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedTrainingProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedTrainingProgressTable> {
  $$CachedTrainingProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$CachedTrainingProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedTrainingProgressTable,
          CachedTrainingProgressData,
          $$CachedTrainingProgressTableFilterComposer,
          $$CachedTrainingProgressTableOrderingComposer,
          $$CachedTrainingProgressTableAnnotationComposer,
          $$CachedTrainingProgressTableCreateCompanionBuilder,
          $$CachedTrainingProgressTableUpdateCompanionBuilder,
          (
            CachedTrainingProgressData,
            BaseReferences<
              _$AppDatabase,
              $CachedTrainingProgressTable,
              CachedTrainingProgressData
            >,
          ),
          CachedTrainingProgressData,
          PrefetchHooks Function()
        > {
  $$CachedTrainingProgressTableTableManager(
    _$AppDatabase db,
    $CachedTrainingProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedTrainingProgressTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CachedTrainingProgressTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedTrainingProgressTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> chapter = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => CachedTrainingProgressCompanion(
                chapter: chapter,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> chapter = const Value.absent(),
                required String status,
              }) => CachedTrainingProgressCompanion.insert(
                chapter: chapter,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedTrainingProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedTrainingProgressTable,
      CachedTrainingProgressData,
      $$CachedTrainingProgressTableFilterComposer,
      $$CachedTrainingProgressTableOrderingComposer,
      $$CachedTrainingProgressTableAnnotationComposer,
      $$CachedTrainingProgressTableCreateCompanionBuilder,
      $$CachedTrainingProgressTableUpdateCompanionBuilder,
      (
        CachedTrainingProgressData,
        BaseReferences<
          _$AppDatabase,
          $CachedTrainingProgressTable,
          CachedTrainingProgressData
        >,
      ),
      CachedTrainingProgressData,
      PrefetchHooks Function()
    >;
typedef $$CachedCosmeticsTableCreateCompanionBuilder =
    CachedCosmeticsCompanion Function({
      required String id,
      required String kind,
      Value<int> rowid,
    });
typedef $$CachedCosmeticsTableUpdateCompanionBuilder =
    CachedCosmeticsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<int> rowid,
    });

class $$CachedCosmeticsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedCosmeticsTable> {
  $$CachedCosmeticsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedCosmeticsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedCosmeticsTable> {
  $$CachedCosmeticsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedCosmeticsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedCosmeticsTable> {
  $$CachedCosmeticsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$CachedCosmeticsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedCosmeticsTable,
          CachedCosmetic,
          $$CachedCosmeticsTableFilterComposer,
          $$CachedCosmeticsTableOrderingComposer,
          $$CachedCosmeticsTableAnnotationComposer,
          $$CachedCosmeticsTableCreateCompanionBuilder,
          $$CachedCosmeticsTableUpdateCompanionBuilder,
          (
            CachedCosmetic,
            BaseReferences<
              _$AppDatabase,
              $CachedCosmeticsTable,
              CachedCosmetic
            >,
          ),
          CachedCosmetic,
          PrefetchHooks Function()
        > {
  $$CachedCosmeticsTableTableManager(
    _$AppDatabase db,
    $CachedCosmeticsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedCosmeticsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedCosmeticsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedCosmeticsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedCosmeticsCompanion(id: id, kind: kind, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                Value<int> rowid = const Value.absent(),
              }) => CachedCosmeticsCompanion.insert(
                id: id,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedCosmeticsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedCosmeticsTable,
      CachedCosmetic,
      $$CachedCosmeticsTableFilterComposer,
      $$CachedCosmeticsTableOrderingComposer,
      $$CachedCosmeticsTableAnnotationComposer,
      $$CachedCosmeticsTableCreateCompanionBuilder,
      $$CachedCosmeticsTableUpdateCompanionBuilder,
      (
        CachedCosmetic,
        BaseReferences<_$AppDatabase, $CachedCosmeticsTable, CachedCosmetic>,
      ),
      CachedCosmetic,
      PrefetchHooks Function()
    >;
typedef $$CachedTrialResultsTableCreateCompanionBuilder =
    CachedTrialResultsCompanion Function({
      required String id,
      required String trial,
      required double value,
      required int durationS,
      Value<double?> vo2max,
      required double percentile,
      required String takenAt,
      Value<int> rowid,
    });
typedef $$CachedTrialResultsTableUpdateCompanionBuilder =
    CachedTrialResultsCompanion Function({
      Value<String> id,
      Value<String> trial,
      Value<double> value,
      Value<int> durationS,
      Value<double?> vo2max,
      Value<double> percentile,
      Value<String> takenAt,
      Value<int> rowid,
    });

class $$CachedTrialResultsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedTrialResultsTable> {
  $$CachedTrialResultsTableFilterComposer({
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

  ColumnFilters<String> get trial => $composableBuilder(
    column: $table.trial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationS => $composableBuilder(
    column: $table.durationS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vo2max => $composableBuilder(
    column: $table.vo2max,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get percentile => $composableBuilder(
    column: $table.percentile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedTrialResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedTrialResultsTable> {
  $$CachedTrialResultsTableOrderingComposer({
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

  ColumnOrderings<String> get trial => $composableBuilder(
    column: $table.trial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationS => $composableBuilder(
    column: $table.durationS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vo2max => $composableBuilder(
    column: $table.vo2max,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get percentile => $composableBuilder(
    column: $table.percentile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedTrialResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedTrialResultsTable> {
  $$CachedTrialResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trial =>
      $composableBuilder(column: $table.trial, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get durationS =>
      $composableBuilder(column: $table.durationS, builder: (column) => column);

  GeneratedColumn<double> get vo2max =>
      $composableBuilder(column: $table.vo2max, builder: (column) => column);

  GeneratedColumn<double> get percentile => $composableBuilder(
    column: $table.percentile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);
}

class $$CachedTrialResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedTrialResultsTable,
          CachedTrialResult,
          $$CachedTrialResultsTableFilterComposer,
          $$CachedTrialResultsTableOrderingComposer,
          $$CachedTrialResultsTableAnnotationComposer,
          $$CachedTrialResultsTableCreateCompanionBuilder,
          $$CachedTrialResultsTableUpdateCompanionBuilder,
          (
            CachedTrialResult,
            BaseReferences<
              _$AppDatabase,
              $CachedTrialResultsTable,
              CachedTrialResult
            >,
          ),
          CachedTrialResult,
          PrefetchHooks Function()
        > {
  $$CachedTrialResultsTableTableManager(
    _$AppDatabase db,
    $CachedTrialResultsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedTrialResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedTrialResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedTrialResultsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> trial = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<int> durationS = const Value.absent(),
                Value<double?> vo2max = const Value.absent(),
                Value<double> percentile = const Value.absent(),
                Value<String> takenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedTrialResultsCompanion(
                id: id,
                trial: trial,
                value: value,
                durationS: durationS,
                vo2max: vo2max,
                percentile: percentile,
                takenAt: takenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String trial,
                required double value,
                required int durationS,
                Value<double?> vo2max = const Value.absent(),
                required double percentile,
                required String takenAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedTrialResultsCompanion.insert(
                id: id,
                trial: trial,
                value: value,
                durationS: durationS,
                vo2max: vo2max,
                percentile: percentile,
                takenAt: takenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedTrialResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedTrialResultsTable,
      CachedTrialResult,
      $$CachedTrialResultsTableFilterComposer,
      $$CachedTrialResultsTableOrderingComposer,
      $$CachedTrialResultsTableAnnotationComposer,
      $$CachedTrialResultsTableCreateCompanionBuilder,
      $$CachedTrialResultsTableUpdateCompanionBuilder,
      (
        CachedTrialResult,
        BaseReferences<
          _$AppDatabase,
          $CachedTrialResultsTable,
          CachedTrialResult
        >,
      ),
      CachedTrialResult,
      PrefetchHooks Function()
    >;
typedef $$CachedFocusSessionsTableCreateCompanionBuilder =
    CachedFocusSessionsCompanion Function({
      required String id,
      required String tag,
      required String skillId,
      required double actualMin,
      required String startedAt,
      required String endedAt,
      required bool verified,
      Value<String?> unverifiedReason,
      Value<int> rowid,
    });
typedef $$CachedFocusSessionsTableUpdateCompanionBuilder =
    CachedFocusSessionsCompanion Function({
      Value<String> id,
      Value<String> tag,
      Value<String> skillId,
      Value<double> actualMin,
      Value<String> startedAt,
      Value<String> endedAt,
      Value<bool> verified,
      Value<String?> unverifiedReason,
      Value<int> rowid,
    });

class $$CachedFocusSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedFocusSessionsTable> {
  $$CachedFocusSessionsTableFilterComposer({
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

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get actualMin => $composableBuilder(
    column: $table.actualMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unverifiedReason => $composableBuilder(
    column: $table.unverifiedReason,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedFocusSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedFocusSessionsTable> {
  $$CachedFocusSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get actualMin => $composableBuilder(
    column: $table.actualMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unverifiedReason => $composableBuilder(
    column: $table.unverifiedReason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedFocusSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedFocusSessionsTable> {
  $$CachedFocusSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<String> get skillId =>
      $composableBuilder(column: $table.skillId, builder: (column) => column);

  GeneratedColumn<double> get actualMin =>
      $composableBuilder(column: $table.actualMin, builder: (column) => column);

  GeneratedColumn<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<bool> get verified =>
      $composableBuilder(column: $table.verified, builder: (column) => column);

  GeneratedColumn<String> get unverifiedReason => $composableBuilder(
    column: $table.unverifiedReason,
    builder: (column) => column,
  );
}

class $$CachedFocusSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedFocusSessionsTable,
          CachedFocusSession,
          $$CachedFocusSessionsTableFilterComposer,
          $$CachedFocusSessionsTableOrderingComposer,
          $$CachedFocusSessionsTableAnnotationComposer,
          $$CachedFocusSessionsTableCreateCompanionBuilder,
          $$CachedFocusSessionsTableUpdateCompanionBuilder,
          (
            CachedFocusSession,
            BaseReferences<
              _$AppDatabase,
              $CachedFocusSessionsTable,
              CachedFocusSession
            >,
          ),
          CachedFocusSession,
          PrefetchHooks Function()
        > {
  $$CachedFocusSessionsTableTableManager(
    _$AppDatabase db,
    $CachedFocusSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedFocusSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedFocusSessionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedFocusSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tag = const Value.absent(),
                Value<String> skillId = const Value.absent(),
                Value<double> actualMin = const Value.absent(),
                Value<String> startedAt = const Value.absent(),
                Value<String> endedAt = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                Value<String?> unverifiedReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedFocusSessionsCompanion(
                id: id,
                tag: tag,
                skillId: skillId,
                actualMin: actualMin,
                startedAt: startedAt,
                endedAt: endedAt,
                verified: verified,
                unverifiedReason: unverifiedReason,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tag,
                required String skillId,
                required double actualMin,
                required String startedAt,
                required String endedAt,
                required bool verified,
                Value<String?> unverifiedReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedFocusSessionsCompanion.insert(
                id: id,
                tag: tag,
                skillId: skillId,
                actualMin: actualMin,
                startedAt: startedAt,
                endedAt: endedAt,
                verified: verified,
                unverifiedReason: unverifiedReason,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedFocusSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedFocusSessionsTable,
      CachedFocusSession,
      $$CachedFocusSessionsTableFilterComposer,
      $$CachedFocusSessionsTableOrderingComposer,
      $$CachedFocusSessionsTableAnnotationComposer,
      $$CachedFocusSessionsTableCreateCompanionBuilder,
      $$CachedFocusSessionsTableUpdateCompanionBuilder,
      (
        CachedFocusSession,
        BaseReferences<
          _$AppDatabase,
          $CachedFocusSessionsTable,
          CachedFocusSession
        >,
      ),
      CachedFocusSession,
      PrefetchHooks Function()
    >;
typedef $$CachedUserClassesTableCreateCompanionBuilder =
    CachedUserClassesCompanion Function({
      required String classId,
      required String family,
      required String kind,
      required int rank,
      required bool dormant,
      Value<String?> dormantSince,
      Value<String?> heldSince,
      Value<String?> rankSince,
      required String historyJson,
      Value<int> rowid,
    });
typedef $$CachedUserClassesTableUpdateCompanionBuilder =
    CachedUserClassesCompanion Function({
      Value<String> classId,
      Value<String> family,
      Value<String> kind,
      Value<int> rank,
      Value<bool> dormant,
      Value<String?> dormantSince,
      Value<String?> heldSince,
      Value<String?> rankSince,
      Value<String> historyJson,
      Value<int> rowid,
    });

class $$CachedUserClassesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedUserClassesTable> {
  $$CachedUserClassesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dormant => $composableBuilder(
    column: $table.dormant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dormantSince => $composableBuilder(
    column: $table.dormantSince,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get heldSince => $composableBuilder(
    column: $table.heldSince,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rankSince => $composableBuilder(
    column: $table.rankSince,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get historyJson => $composableBuilder(
    column: $table.historyJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedUserClassesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedUserClassesTable> {
  $$CachedUserClassesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get classId => $composableBuilder(
    column: $table.classId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dormant => $composableBuilder(
    column: $table.dormant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dormantSince => $composableBuilder(
    column: $table.dormantSince,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get heldSince => $composableBuilder(
    column: $table.heldSince,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rankSince => $composableBuilder(
    column: $table.rankSince,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get historyJson => $composableBuilder(
    column: $table.historyJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedUserClassesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedUserClassesTable> {
  $$CachedUserClassesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get classId =>
      $composableBuilder(column: $table.classId, builder: (column) => column);

  GeneratedColumn<String> get family =>
      $composableBuilder(column: $table.family, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<bool> get dormant =>
      $composableBuilder(column: $table.dormant, builder: (column) => column);

  GeneratedColumn<String> get dormantSince => $composableBuilder(
    column: $table.dormantSince,
    builder: (column) => column,
  );

  GeneratedColumn<String> get heldSince =>
      $composableBuilder(column: $table.heldSince, builder: (column) => column);

  GeneratedColumn<String> get rankSince =>
      $composableBuilder(column: $table.rankSince, builder: (column) => column);

  GeneratedColumn<String> get historyJson => $composableBuilder(
    column: $table.historyJson,
    builder: (column) => column,
  );
}

class $$CachedUserClassesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedUserClassesTable,
          CachedUserClassesData,
          $$CachedUserClassesTableFilterComposer,
          $$CachedUserClassesTableOrderingComposer,
          $$CachedUserClassesTableAnnotationComposer,
          $$CachedUserClassesTableCreateCompanionBuilder,
          $$CachedUserClassesTableUpdateCompanionBuilder,
          (
            CachedUserClassesData,
            BaseReferences<
              _$AppDatabase,
              $CachedUserClassesTable,
              CachedUserClassesData
            >,
          ),
          CachedUserClassesData,
          PrefetchHooks Function()
        > {
  $$CachedUserClassesTableTableManager(
    _$AppDatabase db,
    $CachedUserClassesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedUserClassesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedUserClassesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedUserClassesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> classId = const Value.absent(),
                Value<String> family = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<bool> dormant = const Value.absent(),
                Value<String?> dormantSince = const Value.absent(),
                Value<String?> heldSince = const Value.absent(),
                Value<String?> rankSince = const Value.absent(),
                Value<String> historyJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedUserClassesCompanion(
                classId: classId,
                family: family,
                kind: kind,
                rank: rank,
                dormant: dormant,
                dormantSince: dormantSince,
                heldSince: heldSince,
                rankSince: rankSince,
                historyJson: historyJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String classId,
                required String family,
                required String kind,
                required int rank,
                required bool dormant,
                Value<String?> dormantSince = const Value.absent(),
                Value<String?> heldSince = const Value.absent(),
                Value<String?> rankSince = const Value.absent(),
                required String historyJson,
                Value<int> rowid = const Value.absent(),
              }) => CachedUserClassesCompanion.insert(
                classId: classId,
                family: family,
                kind: kind,
                rank: rank,
                dormant: dormant,
                dormantSince: dormantSince,
                heldSince: heldSince,
                rankSince: rankSince,
                historyJson: historyJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedUserClassesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedUserClassesTable,
      CachedUserClassesData,
      $$CachedUserClassesTableFilterComposer,
      $$CachedUserClassesTableOrderingComposer,
      $$CachedUserClassesTableAnnotationComposer,
      $$CachedUserClassesTableCreateCompanionBuilder,
      $$CachedUserClassesTableUpdateCompanionBuilder,
      (
        CachedUserClassesData,
        BaseReferences<
          _$AppDatabase,
          $CachedUserClassesTable,
          CachedUserClassesData
        >,
      ),
      CachedUserClassesData,
      PrefetchHooks Function()
    >;
typedef $$CachedAchievementsTableCreateCompanionBuilder =
    CachedAchievementsCompanion Function({
      required String id,
      required String unlockedOn,
      Value<int> rowid,
    });
typedef $$CachedAchievementsTableUpdateCompanionBuilder =
    CachedAchievementsCompanion Function({
      Value<String> id,
      Value<String> unlockedOn,
      Value<int> rowid,
    });

class $$CachedAchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedAchievementsTable> {
  $$CachedAchievementsTableFilterComposer({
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

  ColumnFilters<String> get unlockedOn => $composableBuilder(
    column: $table.unlockedOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedAchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedAchievementsTable> {
  $$CachedAchievementsTableOrderingComposer({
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

  ColumnOrderings<String> get unlockedOn => $composableBuilder(
    column: $table.unlockedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedAchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedAchievementsTable> {
  $$CachedAchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get unlockedOn => $composableBuilder(
    column: $table.unlockedOn,
    builder: (column) => column,
  );
}

class $$CachedAchievementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedAchievementsTable,
          CachedAchievement,
          $$CachedAchievementsTableFilterComposer,
          $$CachedAchievementsTableOrderingComposer,
          $$CachedAchievementsTableAnnotationComposer,
          $$CachedAchievementsTableCreateCompanionBuilder,
          $$CachedAchievementsTableUpdateCompanionBuilder,
          (
            CachedAchievement,
            BaseReferences<
              _$AppDatabase,
              $CachedAchievementsTable,
              CachedAchievement
            >,
          ),
          CachedAchievement,
          PrefetchHooks Function()
        > {
  $$CachedAchievementsTableTableManager(
    _$AppDatabase db,
    $CachedAchievementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedAchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedAchievementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedAchievementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> unlockedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedAchievementsCompanion(
                id: id,
                unlockedOn: unlockedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String unlockedOn,
                Value<int> rowid = const Value.absent(),
              }) => CachedAchievementsCompanion.insert(
                id: id,
                unlockedOn: unlockedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedAchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedAchievementsTable,
      CachedAchievement,
      $$CachedAchievementsTableFilterComposer,
      $$CachedAchievementsTableOrderingComposer,
      $$CachedAchievementsTableAnnotationComposer,
      $$CachedAchievementsTableCreateCompanionBuilder,
      $$CachedAchievementsTableUpdateCompanionBuilder,
      (
        CachedAchievement,
        BaseReferences<
          _$AppDatabase,
          $CachedAchievementsTable,
          CachedAchievement
        >,
      ),
      CachedAchievement,
      PrefetchHooks Function()
    >;
typedef $$CachedPatchNotesTableCreateCompanionBuilder =
    CachedPatchNotesCompanion Function({
      required String weekStart,
      required String json,
      Value<String?> openedAt,
      Value<int> rowid,
    });
typedef $$CachedPatchNotesTableUpdateCompanionBuilder =
    CachedPatchNotesCompanion Function({
      Value<String> weekStart,
      Value<String> json,
      Value<String?> openedAt,
      Value<int> rowid,
    });

class $$CachedPatchNotesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedPatchNotesTable> {
  $$CachedPatchNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedPatchNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedPatchNotesTable> {
  $$CachedPatchNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedPatchNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedPatchNotesTable> {
  $$CachedPatchNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<String> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);
}

class $$CachedPatchNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedPatchNotesTable,
          CachedPatchNote,
          $$CachedPatchNotesTableFilterComposer,
          $$CachedPatchNotesTableOrderingComposer,
          $$CachedPatchNotesTableAnnotationComposer,
          $$CachedPatchNotesTableCreateCompanionBuilder,
          $$CachedPatchNotesTableUpdateCompanionBuilder,
          (
            CachedPatchNote,
            BaseReferences<
              _$AppDatabase,
              $CachedPatchNotesTable,
              CachedPatchNote
            >,
          ),
          CachedPatchNote,
          PrefetchHooks Function()
        > {
  $$CachedPatchNotesTableTableManager(
    _$AppDatabase db,
    $CachedPatchNotesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedPatchNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedPatchNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedPatchNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> weekStart = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<String?> openedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedPatchNotesCompanion(
                weekStart: weekStart,
                json: json,
                openedAt: openedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String weekStart,
                required String json,
                Value<String?> openedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedPatchNotesCompanion.insert(
                weekStart: weekStart,
                json: json,
                openedAt: openedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedPatchNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedPatchNotesTable,
      CachedPatchNote,
      $$CachedPatchNotesTableFilterComposer,
      $$CachedPatchNotesTableOrderingComposer,
      $$CachedPatchNotesTableAnnotationComposer,
      $$CachedPatchNotesTableCreateCompanionBuilder,
      $$CachedPatchNotesTableUpdateCompanionBuilder,
      (
        CachedPatchNote,
        BaseReferences<_$AppDatabase, $CachedPatchNotesTable, CachedPatchNote>,
      ),
      CachedPatchNote,
      PrefetchHooks Function()
    >;
typedef $$CachedCatalogsTableCreateCompanionBuilder =
    CachedCatalogsCompanion Function({
      required String name,
      required String json,
      Value<int> rowid,
    });
typedef $$CachedCatalogsTableUpdateCompanionBuilder =
    CachedCatalogsCompanion Function({
      Value<String> name,
      Value<String> json,
      Value<int> rowid,
    });

class $$CachedCatalogsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedCatalogsTable> {
  $$CachedCatalogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedCatalogsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedCatalogsTable> {
  $$CachedCatalogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedCatalogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedCatalogsTable> {
  $$CachedCatalogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $$CachedCatalogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedCatalogsTable,
          CachedCatalog,
          $$CachedCatalogsTableFilterComposer,
          $$CachedCatalogsTableOrderingComposer,
          $$CachedCatalogsTableAnnotationComposer,
          $$CachedCatalogsTableCreateCompanionBuilder,
          $$CachedCatalogsTableUpdateCompanionBuilder,
          (
            CachedCatalog,
            BaseReferences<_$AppDatabase, $CachedCatalogsTable, CachedCatalog>,
          ),
          CachedCatalog,
          PrefetchHooks Function()
        > {
  $$CachedCatalogsTableTableManager(
    _$AppDatabase db,
    $CachedCatalogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedCatalogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedCatalogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedCatalogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  CachedCatalogsCompanion(name: name, json: json, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String json,
                Value<int> rowid = const Value.absent(),
              }) => CachedCatalogsCompanion.insert(
                name: name,
                json: json,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedCatalogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedCatalogsTable,
      CachedCatalog,
      $$CachedCatalogsTableFilterComposer,
      $$CachedCatalogsTableOrderingComposer,
      $$CachedCatalogsTableAnnotationComposer,
      $$CachedCatalogsTableCreateCompanionBuilder,
      $$CachedCatalogsTableUpdateCompanionBuilder,
      (
        CachedCatalog,
        BaseReferences<_$AppDatabase, $CachedCatalogsTable, CachedCatalog>,
      ),
      CachedCatalog,
      PrefetchHooks Function()
    >;
typedef $$CachedInnStaysTableCreateCompanionBuilder =
    CachedInnStaysCompanion Function({
      required String id,
      required String startDate,
      required String endDate,
      Value<int> rowid,
    });
typedef $$CachedInnStaysTableUpdateCompanionBuilder =
    CachedInnStaysCompanion Function({
      Value<String> id,
      Value<String> startDate,
      Value<String> endDate,
      Value<int> rowid,
    });

class $$CachedInnStaysTableFilterComposer
    extends Composer<_$AppDatabase, $CachedInnStaysTable> {
  $$CachedInnStaysTableFilterComposer({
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

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedInnStaysTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedInnStaysTable> {
  $$CachedInnStaysTableOrderingComposer({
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

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedInnStaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedInnStaysTable> {
  $$CachedInnStaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);
}

class $$CachedInnStaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedInnStaysTable,
          CachedInnStay,
          $$CachedInnStaysTableFilterComposer,
          $$CachedInnStaysTableOrderingComposer,
          $$CachedInnStaysTableAnnotationComposer,
          $$CachedInnStaysTableCreateCompanionBuilder,
          $$CachedInnStaysTableUpdateCompanionBuilder,
          (
            CachedInnStay,
            BaseReferences<_$AppDatabase, $CachedInnStaysTable, CachedInnStay>,
          ),
          CachedInnStay,
          PrefetchHooks Function()
        > {
  $$CachedInnStaysTableTableManager(
    _$AppDatabase db,
    $CachedInnStaysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedInnStaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedInnStaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedInnStaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> endDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedInnStaysCompanion(
                id: id,
                startDate: startDate,
                endDate: endDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String startDate,
                required String endDate,
                Value<int> rowid = const Value.absent(),
              }) => CachedInnStaysCompanion.insert(
                id: id,
                startDate: startDate,
                endDate: endDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedInnStaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedInnStaysTable,
      CachedInnStay,
      $$CachedInnStaysTableFilterComposer,
      $$CachedInnStaysTableOrderingComposer,
      $$CachedInnStaysTableAnnotationComposer,
      $$CachedInnStaysTableCreateCompanionBuilder,
      $$CachedInnStaysTableUpdateCompanionBuilder,
      (
        CachedInnStay,
        BaseReferences<_$AppDatabase, $CachedInnStaysTable, CachedInnStay>,
      ),
      CachedInnStay,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalMetaTableTableManager get localMeta =>
      $$LocalMetaTableTableManager(_db, _db.localMeta);
  $$CacheStateTableTableManager get cacheState =>
      $$CacheStateTableTableManager(_db, _db.cacheState);
  $$CachedCharacterTableTableManager get cachedCharacter =>
      $$CachedCharacterTableTableManager(_db, _db.cachedCharacter);
  $$CachedSkillCatalogTableTableManager get cachedSkillCatalog =>
      $$CachedSkillCatalogTableTableManager(_db, _db.cachedSkillCatalog);
  $$CachedUserSkillsTableTableManager get cachedUserSkills =>
      $$CachedUserSkillsTableTableManager(_db, _db.cachedUserSkills);
  $$CachedSnapshotsTableTableManager get cachedSnapshots =>
      $$CachedSnapshotsTableTableManager(_db, _db.cachedSnapshots);
  $$CachedSignalsTableTableManager get cachedSignals =>
      $$CachedSignalsTableTableManager(_db, _db.cachedSignals);
  $$CachedSourcesTableTableManager get cachedSources =>
      $$CachedSourcesTableTableManager(_db, _db.cachedSources);
  $$CachedEventsTableTableManager get cachedEvents =>
      $$CachedEventsTableTableManager(_db, _db.cachedEvents);
  $$CachedLedgerTableTableManager get cachedLedger =>
      $$CachedLedgerTableTableManager(_db, _db.cachedLedger);
  $$CachedHabitsTableTableManager get cachedHabits =>
      $$CachedHabitsTableTableManager(_db, _db.cachedHabits);
  $$CachedHabitChecksTableTableManager get cachedHabitChecks =>
      $$CachedHabitChecksTableTableManager(_db, _db.cachedHabitChecks);
  $$CachedQuestsTableTableManager get cachedQuests =>
      $$CachedQuestsTableTableManager(_db, _db.cachedQuests);
  $$CachedTodosTableTableManager get cachedTodos =>
      $$CachedTodosTableTableManager(_db, _db.cachedTodos);
  $$CachedOnboardingTableTableManager get cachedOnboarding =>
      $$CachedOnboardingTableTableManager(_db, _db.cachedOnboarding);
  $$CachedTrainingProgressTableTableManager get cachedTrainingProgress =>
      $$CachedTrainingProgressTableTableManager(
        _db,
        _db.cachedTrainingProgress,
      );
  $$CachedCosmeticsTableTableManager get cachedCosmetics =>
      $$CachedCosmeticsTableTableManager(_db, _db.cachedCosmetics);
  $$CachedTrialResultsTableTableManager get cachedTrialResults =>
      $$CachedTrialResultsTableTableManager(_db, _db.cachedTrialResults);
  $$CachedFocusSessionsTableTableManager get cachedFocusSessions =>
      $$CachedFocusSessionsTableTableManager(_db, _db.cachedFocusSessions);
  $$CachedUserClassesTableTableManager get cachedUserClasses =>
      $$CachedUserClassesTableTableManager(_db, _db.cachedUserClasses);
  $$CachedAchievementsTableTableManager get cachedAchievements =>
      $$CachedAchievementsTableTableManager(_db, _db.cachedAchievements);
  $$CachedPatchNotesTableTableManager get cachedPatchNotes =>
      $$CachedPatchNotesTableTableManager(_db, _db.cachedPatchNotes);
  $$CachedCatalogsTableTableManager get cachedCatalogs =>
      $$CachedCatalogsTableTableManager(_db, _db.cachedCatalogs);
  $$CachedInnStaysTableTableManager get cachedInnStays =>
      $$CachedInnStaysTableTableManager(_db, _db.cachedInnStays);
}
