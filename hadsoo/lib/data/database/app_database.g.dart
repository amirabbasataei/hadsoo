// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LevelResultsTable extends LevelResults
    with TableInfo<$LevelResultsTable, LevelResult> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LevelResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _starsMeta = const VerificationMeta('stars');
  @override
  late final GeneratedColumn<int> stars = GeneratedColumn<int>(
    'stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [level, stars];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'level_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<LevelResult> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('stars')) {
      context.handle(
        _starsMeta,
        stars.isAcceptableOrUnknown(data['stars']!, _starsMeta),
      );
    } else if (isInserting) {
      context.missing(_starsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {level};
  @override
  LevelResult map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LevelResult(
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      stars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars'],
      )!,
    );
  }

  @override
  $LevelResultsTable createAlias(String alias) {
    return $LevelResultsTable(attachedDatabase, alias);
  }
}

class LevelResult extends DataClass implements Insertable<LevelResult> {
  final int level;
  final int stars;
  const LevelResult({required this.level, required this.stars});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['level'] = Variable<int>(level);
    map['stars'] = Variable<int>(stars);
    return map;
  }

  LevelResultsCompanion toCompanion(bool nullToAbsent) {
    return LevelResultsCompanion(level: Value(level), stars: Value(stars));
  }

  factory LevelResult.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LevelResult(
      level: serializer.fromJson<int>(json['level']),
      stars: serializer.fromJson<int>(json['stars']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'level': serializer.toJson<int>(level),
      'stars': serializer.toJson<int>(stars),
    };
  }

  LevelResult copyWith({int? level, int? stars}) =>
      LevelResult(level: level ?? this.level, stars: stars ?? this.stars);
  LevelResult copyWithCompanion(LevelResultsCompanion data) {
    return LevelResult(
      level: data.level.present ? data.level.value : this.level,
      stars: data.stars.present ? data.stars.value : this.stars,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LevelResult(')
          ..write('level: $level, ')
          ..write('stars: $stars')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(level, stars);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LevelResult &&
          other.level == this.level &&
          other.stars == this.stars);
}

class LevelResultsCompanion extends UpdateCompanion<LevelResult> {
  final Value<int> level;
  final Value<int> stars;
  const LevelResultsCompanion({
    this.level = const Value.absent(),
    this.stars = const Value.absent(),
  });
  LevelResultsCompanion.insert({
    this.level = const Value.absent(),
    required int stars,
  }) : stars = Value(stars);
  static Insertable<LevelResult> custom({
    Expression<int>? level,
    Expression<int>? stars,
  }) {
    return RawValuesInsertable({
      if (level != null) 'level': level,
      if (stars != null) 'stars': stars,
    });
  }

  LevelResultsCompanion copyWith({Value<int>? level, Value<int>? stars}) {
    return LevelResultsCompanion(
      level: level ?? this.level,
      stars: stars ?? this.stars,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (stars.present) {
      map['stars'] = Variable<int>(stars.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LevelResultsCompanion(')
          ..write('level: $level, ')
          ..write('stars: $stars')
          ..write(')'))
        .toString();
  }
}

class $PlayerWalletTable extends PlayerWallet
    with TableInfo<$PlayerWalletTable, PlayerWalletData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerWalletTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coinsMeta = const VerificationMeta('coins');
  @override
  late final GeneratedColumn<int> coins = GeneratedColumn<int>(
    'coins',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, coins];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_wallet';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerWalletData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('coins')) {
      context.handle(
        _coinsMeta,
        coins.isAcceptableOrUnknown(data['coins']!, _coinsMeta),
      );
    } else if (isInserting) {
      context.missing(_coinsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerWalletData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerWalletData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      coins: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coins'],
      )!,
    );
  }

  @override
  $PlayerWalletTable createAlias(String alias) {
    return $PlayerWalletTable(attachedDatabase, alias);
  }
}

class PlayerWalletData extends DataClass
    implements Insertable<PlayerWalletData> {
  final int id;
  final int coins;
  const PlayerWalletData({required this.id, required this.coins});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['coins'] = Variable<int>(coins);
    return map;
  }

  PlayerWalletCompanion toCompanion(bool nullToAbsent) {
    return PlayerWalletCompanion(id: Value(id), coins: Value(coins));
  }

  factory PlayerWalletData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerWalletData(
      id: serializer.fromJson<int>(json['id']),
      coins: serializer.fromJson<int>(json['coins']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'coins': serializer.toJson<int>(coins),
    };
  }

  PlayerWalletData copyWith({int? id, int? coins}) =>
      PlayerWalletData(id: id ?? this.id, coins: coins ?? this.coins);
  PlayerWalletData copyWithCompanion(PlayerWalletCompanion data) {
    return PlayerWalletData(
      id: data.id.present ? data.id.value : this.id,
      coins: data.coins.present ? data.coins.value : this.coins,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerWalletData(')
          ..write('id: $id, ')
          ..write('coins: $coins')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, coins);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerWalletData &&
          other.id == this.id &&
          other.coins == this.coins);
}

class PlayerWalletCompanion extends UpdateCompanion<PlayerWalletData> {
  final Value<int> id;
  final Value<int> coins;
  const PlayerWalletCompanion({
    this.id = const Value.absent(),
    this.coins = const Value.absent(),
  });
  PlayerWalletCompanion.insert({
    this.id = const Value.absent(),
    required int coins,
  }) : coins = Value(coins);
  static Insertable<PlayerWalletData> custom({
    Expression<int>? id,
    Expression<int>? coins,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (coins != null) 'coins': coins,
    });
  }

  PlayerWalletCompanion copyWith({Value<int>? id, Value<int>? coins}) {
    return PlayerWalletCompanion(id: id ?? this.id, coins: coins ?? this.coins);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (coins.present) {
      map['coins'] = Variable<int>(coins.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerWalletCompanion(')
          ..write('id: $id, ')
          ..write('coins: $coins')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LevelResultsTable levelResults = $LevelResultsTable(this);
  late final $PlayerWalletTable playerWallet = $PlayerWalletTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    levelResults,
    playerWallet,
  ];
}

typedef $$LevelResultsTableCreateCompanionBuilder =
    LevelResultsCompanion Function({Value<int> level, required int stars});
typedef $$LevelResultsTableUpdateCompanionBuilder =
    LevelResultsCompanion Function({Value<int> level, Value<int> stars});

class $$LevelResultsTableFilterComposer
    extends Composer<_$AppDatabase, $LevelResultsTable> {
  $$LevelResultsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LevelResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $LevelResultsTable> {
  $$LevelResultsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LevelResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LevelResultsTable> {
  $$LevelResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get stars =>
      $composableBuilder(column: $table.stars, builder: (column) => column);
}

class $$LevelResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LevelResultsTable,
          LevelResult,
          $$LevelResultsTableFilterComposer,
          $$LevelResultsTableOrderingComposer,
          $$LevelResultsTableAnnotationComposer,
          $$LevelResultsTableCreateCompanionBuilder,
          $$LevelResultsTableUpdateCompanionBuilder,
          (
            LevelResult,
            BaseReferences<_$AppDatabase, $LevelResultsTable, LevelResult>,
          ),
          LevelResult,
          PrefetchHooks Function()
        > {
  $$LevelResultsTableTableManager(_$AppDatabase db, $LevelResultsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LevelResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LevelResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LevelResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> level = const Value.absent(),
                Value<int> stars = const Value.absent(),
              }) => LevelResultsCompanion(level: level, stars: stars),
          createCompanionCallback:
              ({Value<int> level = const Value.absent(), required int stars}) =>
                  LevelResultsCompanion.insert(level: level, stars: stars),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LevelResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LevelResultsTable,
      LevelResult,
      $$LevelResultsTableFilterComposer,
      $$LevelResultsTableOrderingComposer,
      $$LevelResultsTableAnnotationComposer,
      $$LevelResultsTableCreateCompanionBuilder,
      $$LevelResultsTableUpdateCompanionBuilder,
      (
        LevelResult,
        BaseReferences<_$AppDatabase, $LevelResultsTable, LevelResult>,
      ),
      LevelResult,
      PrefetchHooks Function()
    >;
typedef $$PlayerWalletTableCreateCompanionBuilder =
    PlayerWalletCompanion Function({Value<int> id, required int coins});
typedef $$PlayerWalletTableUpdateCompanionBuilder =
    PlayerWalletCompanion Function({Value<int> id, Value<int> coins});

class $$PlayerWalletTableFilterComposer
    extends Composer<_$AppDatabase, $PlayerWalletTable> {
  $$PlayerWalletTableFilterComposer({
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

  ColumnFilters<int> get coins => $composableBuilder(
    column: $table.coins,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayerWalletTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayerWalletTable> {
  $$PlayerWalletTableOrderingComposer({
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

  ColumnOrderings<int> get coins => $composableBuilder(
    column: $table.coins,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayerWalletTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayerWalletTable> {
  $$PlayerWalletTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get coins =>
      $composableBuilder(column: $table.coins, builder: (column) => column);
}

class $$PlayerWalletTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayerWalletTable,
          PlayerWalletData,
          $$PlayerWalletTableFilterComposer,
          $$PlayerWalletTableOrderingComposer,
          $$PlayerWalletTableAnnotationComposer,
          $$PlayerWalletTableCreateCompanionBuilder,
          $$PlayerWalletTableUpdateCompanionBuilder,
          (
            PlayerWalletData,
            BaseReferences<_$AppDatabase, $PlayerWalletTable, PlayerWalletData>,
          ),
          PlayerWalletData,
          PrefetchHooks Function()
        > {
  $$PlayerWalletTableTableManager(_$AppDatabase db, $PlayerWalletTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerWalletTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerWalletTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerWalletTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> coins = const Value.absent(),
              }) => PlayerWalletCompanion(id: id, coins: coins),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required int coins}) =>
                  PlayerWalletCompanion.insert(id: id, coins: coins),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayerWalletTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayerWalletTable,
      PlayerWalletData,
      $$PlayerWalletTableFilterComposer,
      $$PlayerWalletTableOrderingComposer,
      $$PlayerWalletTableAnnotationComposer,
      $$PlayerWalletTableCreateCompanionBuilder,
      $$PlayerWalletTableUpdateCompanionBuilder,
      (
        PlayerWalletData,
        BaseReferences<_$AppDatabase, $PlayerWalletTable, PlayerWalletData>,
      ),
      PlayerWalletData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LevelResultsTableTableManager get levelResults =>
      $$LevelResultsTableTableManager(_db, _db.levelResults);
  $$PlayerWalletTableTableManager get playerWallet =>
      $$PlayerWalletTableTableManager(_db, _db.playerWallet);
}
