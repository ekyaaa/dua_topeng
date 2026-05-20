// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PlayersTable extends Players with TableInfo<$PlayersTable, Player> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayersTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 50,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, score, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'players';
  @override
  VerificationContext validateIntegrity(
    Insertable<Player> instance, {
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
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Player map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Player(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlayersTable createAlias(String alias) {
    return $PlayersTable(attachedDatabase, alias);
  }
}

class Player extends DataClass implements Insertable<Player> {
  final int id;
  final String name;
  final int score;
  final DateTime createdAt;
  const Player({
    required this.id,
    required this.name,
    required this.score,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['score'] = Variable<int>(score);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlayersCompanion toCompanion(bool nullToAbsent) {
    return PlayersCompanion(
      id: Value(id),
      name: Value(name),
      score: Value(score),
      createdAt: Value(createdAt),
    );
  }

  factory Player.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Player(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      score: serializer.fromJson<int>(json['score']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'score': serializer.toJson<int>(score),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Player copyWith({int? id, String? name, int? score, DateTime? createdAt}) =>
      Player(
        id: id ?? this.id,
        name: name ?? this.name,
        score: score ?? this.score,
        createdAt: createdAt ?? this.createdAt,
      );
  Player copyWithCompanion(PlayersCompanion data) {
    return Player(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      score: data.score.present ? data.score.value : this.score,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Player(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('score: $score, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, score, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Player &&
          other.id == this.id &&
          other.name == this.name &&
          other.score == this.score &&
          other.createdAt == this.createdAt);
}

class PlayersCompanion extends UpdateCompanion<Player> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> score;
  final Value<DateTime> createdAt;
  const PlayersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.score = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PlayersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.score = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Player> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? score,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (score != null) 'score': score,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PlayersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? score,
    Value<DateTime>? createdAt,
  }) {
    return PlayersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      score: score ?? this.score,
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
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('score: $score, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WordPairEntriesTable extends WordPairEntries
    with TableInfo<$WordPairEntriesTable, WordPairEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordPairEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _wordAMeta = const VerificationMeta('wordA');
  @override
  late final GeneratedColumn<String> wordA = GeneratedColumn<String>(
    'word_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordBMeta = const VerificationMeta('wordB');
  @override
  late final GeneratedColumn<String> wordB = GeneratedColumn<String>(
    'word_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mentionedCountMeta = const VerificationMeta(
    'mentionedCount',
  );
  @override
  late final GeneratedColumn<int> mentionedCount = GeneratedColumn<int>(
    'mentioned_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, wordA, wordB, mentionedCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_pair_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordPairEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('word_a')) {
      context.handle(
        _wordAMeta,
        wordA.isAcceptableOrUnknown(data['word_a']!, _wordAMeta),
      );
    } else if (isInserting) {
      context.missing(_wordAMeta);
    }
    if (data.containsKey('word_b')) {
      context.handle(
        _wordBMeta,
        wordB.isAcceptableOrUnknown(data['word_b']!, _wordBMeta),
      );
    } else if (isInserting) {
      context.missing(_wordBMeta);
    }
    if (data.containsKey('mentioned_count')) {
      context.handle(
        _mentionedCountMeta,
        mentionedCount.isAcceptableOrUnknown(
          data['mentioned_count']!,
          _mentionedCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WordPairEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordPairEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      wordA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_a'],
      )!,
      wordB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_b'],
      )!,
      mentionedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mentioned_count'],
      )!,
    );
  }

  @override
  $WordPairEntriesTable createAlias(String alias) {
    return $WordPairEntriesTable(attachedDatabase, alias);
  }
}

class WordPairEntry extends DataClass implements Insertable<WordPairEntry> {
  final int id;
  final String wordA;
  final String wordB;
  final int mentionedCount;
  const WordPairEntry({
    required this.id,
    required this.wordA,
    required this.wordB,
    required this.mentionedCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['word_a'] = Variable<String>(wordA);
    map['word_b'] = Variable<String>(wordB);
    map['mentioned_count'] = Variable<int>(mentionedCount);
    return map;
  }

  WordPairEntriesCompanion toCompanion(bool nullToAbsent) {
    return WordPairEntriesCompanion(
      id: Value(id),
      wordA: Value(wordA),
      wordB: Value(wordB),
      mentionedCount: Value(mentionedCount),
    );
  }

  factory WordPairEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordPairEntry(
      id: serializer.fromJson<int>(json['id']),
      wordA: serializer.fromJson<String>(json['wordA']),
      wordB: serializer.fromJson<String>(json['wordB']),
      mentionedCount: serializer.fromJson<int>(json['mentionedCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'wordA': serializer.toJson<String>(wordA),
      'wordB': serializer.toJson<String>(wordB),
      'mentionedCount': serializer.toJson<int>(mentionedCount),
    };
  }

  WordPairEntry copyWith({
    int? id,
    String? wordA,
    String? wordB,
    int? mentionedCount,
  }) => WordPairEntry(
    id: id ?? this.id,
    wordA: wordA ?? this.wordA,
    wordB: wordB ?? this.wordB,
    mentionedCount: mentionedCount ?? this.mentionedCount,
  );
  WordPairEntry copyWithCompanion(WordPairEntriesCompanion data) {
    return WordPairEntry(
      id: data.id.present ? data.id.value : this.id,
      wordA: data.wordA.present ? data.wordA.value : this.wordA,
      wordB: data.wordB.present ? data.wordB.value : this.wordB,
      mentionedCount: data.mentionedCount.present
          ? data.mentionedCount.value
          : this.mentionedCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordPairEntry(')
          ..write('id: $id, ')
          ..write('wordA: $wordA, ')
          ..write('wordB: $wordB, ')
          ..write('mentionedCount: $mentionedCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, wordA, wordB, mentionedCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordPairEntry &&
          other.id == this.id &&
          other.wordA == this.wordA &&
          other.wordB == this.wordB &&
          other.mentionedCount == this.mentionedCount);
}

class WordPairEntriesCompanion extends UpdateCompanion<WordPairEntry> {
  final Value<int> id;
  final Value<String> wordA;
  final Value<String> wordB;
  final Value<int> mentionedCount;
  const WordPairEntriesCompanion({
    this.id = const Value.absent(),
    this.wordA = const Value.absent(),
    this.wordB = const Value.absent(),
    this.mentionedCount = const Value.absent(),
  });
  WordPairEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String wordA,
    required String wordB,
    this.mentionedCount = const Value.absent(),
  }) : wordA = Value(wordA),
       wordB = Value(wordB);
  static Insertable<WordPairEntry> custom({
    Expression<int>? id,
    Expression<String>? wordA,
    Expression<String>? wordB,
    Expression<int>? mentionedCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordA != null) 'word_a': wordA,
      if (wordB != null) 'word_b': wordB,
      if (mentionedCount != null) 'mentioned_count': mentionedCount,
    });
  }

  WordPairEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? wordA,
    Value<String>? wordB,
    Value<int>? mentionedCount,
  }) {
    return WordPairEntriesCompanion(
      id: id ?? this.id,
      wordA: wordA ?? this.wordA,
      wordB: wordB ?? this.wordB,
      mentionedCount: mentionedCount ?? this.mentionedCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (wordA.present) {
      map['word_a'] = Variable<String>(wordA.value);
    }
    if (wordB.present) {
      map['word_b'] = Variable<String>(wordB.value);
    }
    if (mentionedCount.present) {
      map['mentioned_count'] = Variable<int>(mentionedCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordPairEntriesCompanion(')
          ..write('id: $id, ')
          ..write('wordA: $wordA, ')
          ..write('wordB: $wordB, ')
          ..write('mentionedCount: $mentionedCount')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PlayersTable players = $PlayersTable(this);
  late final $WordPairEntriesTable wordPairEntries = $WordPairEntriesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    players,
    wordPairEntries,
  ];
}

typedef $$PlayersTableCreateCompanionBuilder =
    PlayersCompanion Function({
      Value<int> id,
      required String name,
      Value<int> score,
      Value<DateTime> createdAt,
    });
typedef $$PlayersTableUpdateCompanionBuilder =
    PlayersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> score,
      Value<DateTime> createdAt,
    });

class $$PlayersTableFilterComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableFilterComposer({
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

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableOrderingComposer({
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

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableAnnotationComposer({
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

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayersTable,
          Player,
          $$PlayersTableFilterComposer,
          $$PlayersTableOrderingComposer,
          $$PlayersTableAnnotationComposer,
          $$PlayersTableCreateCompanionBuilder,
          $$PlayersTableUpdateCompanionBuilder,
          (Player, BaseReferences<_$AppDatabase, $PlayersTable, Player>),
          Player,
          PrefetchHooks Function()
        > {
  $$PlayersTableTableManager(_$AppDatabase db, $PlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlayersCompanion(
                id: id,
                name: name,
                score: score,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int> score = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlayersCompanion.insert(
                id: id,
                name: name,
                score: score,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayersTable,
      Player,
      $$PlayersTableFilterComposer,
      $$PlayersTableOrderingComposer,
      $$PlayersTableAnnotationComposer,
      $$PlayersTableCreateCompanionBuilder,
      $$PlayersTableUpdateCompanionBuilder,
      (Player, BaseReferences<_$AppDatabase, $PlayersTable, Player>),
      Player,
      PrefetchHooks Function()
    >;
typedef $$WordPairEntriesTableCreateCompanionBuilder =
    WordPairEntriesCompanion Function({
      Value<int> id,
      required String wordA,
      required String wordB,
      Value<int> mentionedCount,
    });
typedef $$WordPairEntriesTableUpdateCompanionBuilder =
    WordPairEntriesCompanion Function({
      Value<int> id,
      Value<String> wordA,
      Value<String> wordB,
      Value<int> mentionedCount,
    });

class $$WordPairEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $WordPairEntriesTable> {
  $$WordPairEntriesTableFilterComposer({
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

  ColumnFilters<String> get wordA => $composableBuilder(
    column: $table.wordA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wordB => $composableBuilder(
    column: $table.wordB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mentionedCount => $composableBuilder(
    column: $table.mentionedCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordPairEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WordPairEntriesTable> {
  $$WordPairEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get wordA => $composableBuilder(
    column: $table.wordA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wordB => $composableBuilder(
    column: $table.wordB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mentionedCount => $composableBuilder(
    column: $table.mentionedCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordPairEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordPairEntriesTable> {
  $$WordPairEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get wordA =>
      $composableBuilder(column: $table.wordA, builder: (column) => column);

  GeneratedColumn<String> get wordB =>
      $composableBuilder(column: $table.wordB, builder: (column) => column);

  GeneratedColumn<int> get mentionedCount => $composableBuilder(
    column: $table.mentionedCount,
    builder: (column) => column,
  );
}

class $$WordPairEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordPairEntriesTable,
          WordPairEntry,
          $$WordPairEntriesTableFilterComposer,
          $$WordPairEntriesTableOrderingComposer,
          $$WordPairEntriesTableAnnotationComposer,
          $$WordPairEntriesTableCreateCompanionBuilder,
          $$WordPairEntriesTableUpdateCompanionBuilder,
          (
            WordPairEntry,
            BaseReferences<_$AppDatabase, $WordPairEntriesTable, WordPairEntry>,
          ),
          WordPairEntry,
          PrefetchHooks Function()
        > {
  $$WordPairEntriesTableTableManager(
    _$AppDatabase db,
    $WordPairEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordPairEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordPairEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordPairEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> wordA = const Value.absent(),
                Value<String> wordB = const Value.absent(),
                Value<int> mentionedCount = const Value.absent(),
              }) => WordPairEntriesCompanion(
                id: id,
                wordA: wordA,
                wordB: wordB,
                mentionedCount: mentionedCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String wordA,
                required String wordB,
                Value<int> mentionedCount = const Value.absent(),
              }) => WordPairEntriesCompanion.insert(
                id: id,
                wordA: wordA,
                wordB: wordB,
                mentionedCount: mentionedCount,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WordPairEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordPairEntriesTable,
      WordPairEntry,
      $$WordPairEntriesTableFilterComposer,
      $$WordPairEntriesTableOrderingComposer,
      $$WordPairEntriesTableAnnotationComposer,
      $$WordPairEntriesTableCreateCompanionBuilder,
      $$WordPairEntriesTableUpdateCompanionBuilder,
      (
        WordPairEntry,
        BaseReferences<_$AppDatabase, $WordPairEntriesTable, WordPairEntry>,
      ),
      WordPairEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$WordPairEntriesTableTableManager get wordPairEntries =>
      $$WordPairEntriesTableTableManager(_db, _db.wordPairEntries);
}
