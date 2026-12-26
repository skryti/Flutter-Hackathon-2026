/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class WordEntry
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  WordEntry._({
    this.id,
    required this.word,
    required this.displayWord,
    this.ipa,
    this.audioUrl,
    required this.primaryPos,
    required this.hindiMeaning,
    required this.hindiTransliteration,
    required this.simpleExplanation,
    required this.meaningsJson,
    required this.synonymsJson,
    required this.antonymsJson,
    required this.easierAlternativesJson,
    required this.relatedWordsJson,
    required this.examplesJson,
    required this.usageNote,
    required this.toneNote,
    required this.confusedWordsNote,
    required this.verificationStatus,
    bool? isSeedWord,
    required this.createdAt,
    required this.updatedAt,
  }) : isSeedWord = isSeedWord ?? false;

  factory WordEntry({
    int? id,
    required String word,
    required String displayWord,
    String? ipa,
    String? audioUrl,
    required String primaryPos,
    required String hindiMeaning,
    required String hindiTransliteration,
    required String simpleExplanation,
    required String meaningsJson,
    required String synonymsJson,
    required String antonymsJson,
    required String easierAlternativesJson,
    required String relatedWordsJson,
    required String examplesJson,
    required String usageNote,
    required String toneNote,
    required String confusedWordsNote,
    required String verificationStatus,
    bool? isSeedWord,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _WordEntryImpl;

  factory WordEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return WordEntry(
      id: jsonSerialization['id'] as int?,
      word: jsonSerialization['word'] as String,
      displayWord: jsonSerialization['displayWord'] as String,
      ipa: jsonSerialization['ipa'] as String?,
      audioUrl: jsonSerialization['audioUrl'] as String?,
      primaryPos: jsonSerialization['primaryPos'] as String,
      hindiMeaning: jsonSerialization['hindiMeaning'] as String,
      hindiTransliteration: jsonSerialization['hindiTransliteration'] as String,
      simpleExplanation: jsonSerialization['simpleExplanation'] as String,
      meaningsJson: jsonSerialization['meaningsJson'] as String,
      synonymsJson: jsonSerialization['synonymsJson'] as String,
      antonymsJson: jsonSerialization['antonymsJson'] as String,
      easierAlternativesJson:
          jsonSerialization['easierAlternativesJson'] as String,
      relatedWordsJson: jsonSerialization['relatedWordsJson'] as String,
      examplesJson: jsonSerialization['examplesJson'] as String,
      usageNote: jsonSerialization['usageNote'] as String,
      toneNote: jsonSerialization['toneNote'] as String,
      confusedWordsNote: jsonSerialization['confusedWordsNote'] as String,
      verificationStatus: jsonSerialization['verificationStatus'] as String,
      isSeedWord: jsonSerialization['isSeedWord'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isSeedWord']),
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = WordEntryTable();

  static const db = WordEntryRepository._();

  @override
  int? id;

  String word;

  String displayWord;

  String? ipa;

  String? audioUrl;

  String primaryPos;

  String hindiMeaning;

  String hindiTransliteration;

  String simpleExplanation;

  String meaningsJson;

  String synonymsJson;

  String antonymsJson;

  String easierAlternativesJson;

  String relatedWordsJson;

  String examplesJson;

  String usageNote;

  String toneNote;

  String confusedWordsNote;

  String verificationStatus;

  bool isSeedWord;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [WordEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  WordEntry copyWith({
    int? id,
    String? word,
    String? displayWord,
    String? ipa,
    String? audioUrl,
    String? primaryPos,
    String? hindiMeaning,
    String? hindiTransliteration,
    String? simpleExplanation,
    String? meaningsJson,
    String? synonymsJson,
    String? antonymsJson,
    String? easierAlternativesJson,
    String? relatedWordsJson,
    String? examplesJson,
    String? usageNote,
    String? toneNote,
    String? confusedWordsNote,
    String? verificationStatus,
    bool? isSeedWord,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WordEntry',
      if (id != null) 'id': id,
      'word': word,
      'displayWord': displayWord,
      if (ipa != null) 'ipa': ipa,
      if (audioUrl != null) 'audioUrl': audioUrl,
      'primaryPos': primaryPos,
      'hindiMeaning': hindiMeaning,
      'hindiTransliteration': hindiTransliteration,
      'simpleExplanation': simpleExplanation,
      'meaningsJson': meaningsJson,
      'synonymsJson': synonymsJson,
      'antonymsJson': antonymsJson,
      'easierAlternativesJson': easierAlternativesJson,
      'relatedWordsJson': relatedWordsJson,
      'examplesJson': examplesJson,
      'usageNote': usageNote,
      'toneNote': toneNote,
      'confusedWordsNote': confusedWordsNote,
      'verificationStatus': verificationStatus,
      'isSeedWord': isSeedWord,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WordEntry',
      if (id != null) 'id': id,
      'word': word,
      'displayWord': displayWord,
      if (ipa != null) 'ipa': ipa,
      if (audioUrl != null) 'audioUrl': audioUrl,
      'primaryPos': primaryPos,
      'hindiMeaning': hindiMeaning,
      'hindiTransliteration': hindiTransliteration,
      'simpleExplanation': simpleExplanation,
      'meaningsJson': meaningsJson,
      'synonymsJson': synonymsJson,
      'antonymsJson': antonymsJson,
      'easierAlternativesJson': easierAlternativesJson,
      'relatedWordsJson': relatedWordsJson,
      'examplesJson': examplesJson,
      'usageNote': usageNote,
      'toneNote': toneNote,
      'confusedWordsNote': confusedWordsNote,
      'verificationStatus': verificationStatus,
      'isSeedWord': isSeedWord,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static WordEntryInclude include() {
    return WordEntryInclude._();
  }

  static WordEntryIncludeList includeList({
    _is.WhereExpressionBuilder<WordEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WordEntryTable>? orderBy,
    _is.OrderByListBuilder<WordEntryTable>? orderByList,
    WordEntryInclude? include,
  }) {
    return WordEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(WordEntry.t),
      orderByList: orderByList?.call(WordEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WordEntryImpl extends WordEntry {
  _WordEntryImpl({
    int? id,
    required String word,
    required String displayWord,
    String? ipa,
    String? audioUrl,
    required String primaryPos,
    required String hindiMeaning,
    required String hindiTransliteration,
    required String simpleExplanation,
    required String meaningsJson,
    required String synonymsJson,
    required String antonymsJson,
    required String easierAlternativesJson,
    required String relatedWordsJson,
    required String examplesJson,
    required String usageNote,
    required String toneNote,
    required String confusedWordsNote,
    required String verificationStatus,
    bool? isSeedWord,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         word: word,
         displayWord: displayWord,
         ipa: ipa,
         audioUrl: audioUrl,
         primaryPos: primaryPos,
         hindiMeaning: hindiMeaning,
         hindiTransliteration: hindiTransliteration,
         simpleExplanation: simpleExplanation,
         meaningsJson: meaningsJson,
         synonymsJson: synonymsJson,
         antonymsJson: antonymsJson,
         easierAlternativesJson: easierAlternativesJson,
         relatedWordsJson: relatedWordsJson,
         examplesJson: examplesJson,
         usageNote: usageNote,
         toneNote: toneNote,
         confusedWordsNote: confusedWordsNote,
         verificationStatus: verificationStatus,
         isSeedWord: isSeedWord,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [WordEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  WordEntry copyWith({
    Object? id = _Undefined,
    String? word,
    String? displayWord,
    Object? ipa = _Undefined,
    Object? audioUrl = _Undefined,
    String? primaryPos,
    String? hindiMeaning,
    String? hindiTransliteration,
    String? simpleExplanation,
    String? meaningsJson,
    String? synonymsJson,
    String? antonymsJson,
    String? easierAlternativesJson,
    String? relatedWordsJson,
    String? examplesJson,
    String? usageNote,
    String? toneNote,
    String? confusedWordsNote,
    String? verificationStatus,
    bool? isSeedWord,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WordEntry(
      id: id is int? ? id : this.id,
      word: word ?? this.word,
      displayWord: displayWord ?? this.displayWord,
      ipa: ipa is String? ? ipa : this.ipa,
      audioUrl: audioUrl is String? ? audioUrl : this.audioUrl,
      primaryPos: primaryPos ?? this.primaryPos,
      hindiMeaning: hindiMeaning ?? this.hindiMeaning,
      hindiTransliteration: hindiTransliteration ?? this.hindiTransliteration,
      simpleExplanation: simpleExplanation ?? this.simpleExplanation,
      meaningsJson: meaningsJson ?? this.meaningsJson,
      synonymsJson: synonymsJson ?? this.synonymsJson,
      antonymsJson: antonymsJson ?? this.antonymsJson,
      easierAlternativesJson:
          easierAlternativesJson ?? this.easierAlternativesJson,
      relatedWordsJson: relatedWordsJson ?? this.relatedWordsJson,
      examplesJson: examplesJson ?? this.examplesJson,
      usageNote: usageNote ?? this.usageNote,
      toneNote: toneNote ?? this.toneNote,
      confusedWordsNote: confusedWordsNote ?? this.confusedWordsNote,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isSeedWord: isSeedWord ?? this.isSeedWord,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class WordEntryUpdateTable extends _is.UpdateTable<WordEntryTable> {
  WordEntryUpdateTable(super.table);

  _is.ColumnValue<String, String> word(String value) => _is.ColumnValue(
    table.word,
    value,
  );

  _is.ColumnValue<String, String> displayWord(String value) => _is.ColumnValue(
    table.displayWord,
    value,
  );

  _is.ColumnValue<String, String> ipa(String? value) => _is.ColumnValue(
    table.ipa,
    value,
  );

  _is.ColumnValue<String, String> audioUrl(String? value) => _is.ColumnValue(
    table.audioUrl,
    value,
  );

  _is.ColumnValue<String, String> primaryPos(String value) => _is.ColumnValue(
    table.primaryPos,
    value,
  );

  _is.ColumnValue<String, String> hindiMeaning(String value) => _is.ColumnValue(
    table.hindiMeaning,
    value,
  );

  _is.ColumnValue<String, String> hindiTransliteration(String value) =>
      _is.ColumnValue(
        table.hindiTransliteration,
        value,
      );

  _is.ColumnValue<String, String> simpleExplanation(String value) =>
      _is.ColumnValue(
        table.simpleExplanation,
        value,
      );

  _is.ColumnValue<String, String> meaningsJson(String value) => _is.ColumnValue(
    table.meaningsJson,
    value,
  );

  _is.ColumnValue<String, String> synonymsJson(String value) => _is.ColumnValue(
    table.synonymsJson,
    value,
  );

  _is.ColumnValue<String, String> antonymsJson(String value) => _is.ColumnValue(
    table.antonymsJson,
    value,
  );

  _is.ColumnValue<String, String> easierAlternativesJson(String value) =>
      _is.ColumnValue(
        table.easierAlternativesJson,
        value,
      );

  _is.ColumnValue<String, String> relatedWordsJson(String value) =>
      _is.ColumnValue(
        table.relatedWordsJson,
        value,
      );

  _is.ColumnValue<String, String> examplesJson(String value) => _is.ColumnValue(
    table.examplesJson,
    value,
  );

  _is.ColumnValue<String, String> usageNote(String value) => _is.ColumnValue(
    table.usageNote,
    value,
  );

  _is.ColumnValue<String, String> toneNote(String value) => _is.ColumnValue(
    table.toneNote,
    value,
  );

  _is.ColumnValue<String, String> confusedWordsNote(String value) =>
      _is.ColumnValue(
        table.confusedWordsNote,
        value,
      );

  _is.ColumnValue<String, String> verificationStatus(String value) =>
      _is.ColumnValue(
        table.verificationStatus,
        value,
      );

  _is.ColumnValue<bool, bool> isSeedWord(bool value) => _is.ColumnValue(
    table.isSeedWord,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class WordEntryTable extends _is.Table<int?> {
  WordEntryTable({super.tableRelation}) : super(tableName: 'word_entry') {
    updateTable = WordEntryUpdateTable(this);
    word = _is.ColumnString(
      'word',
      this,
    );
    displayWord = _is.ColumnString(
      'displayWord',
      this,
    );
    ipa = _is.ColumnString(
      'ipa',
      this,
    );
    audioUrl = _is.ColumnString(
      'audioUrl',
      this,
    );
    primaryPos = _is.ColumnString(
      'primaryPos',
      this,
    );
    hindiMeaning = _is.ColumnString(
      'hindiMeaning',
      this,
    );
    hindiTransliteration = _is.ColumnString(
      'hindiTransliteration',
      this,
    );
    simpleExplanation = _is.ColumnString(
      'simpleExplanation',
      this,
    );
    meaningsJson = _is.ColumnString(
      'meaningsJson',
      this,
    );
    synonymsJson = _is.ColumnString(
      'synonymsJson',
      this,
    );
    antonymsJson = _is.ColumnString(
      'antonymsJson',
      this,
    );
    easierAlternativesJson = _is.ColumnString(
      'easierAlternativesJson',
      this,
    );
    relatedWordsJson = _is.ColumnString(
      'relatedWordsJson',
      this,
    );
    examplesJson = _is.ColumnString(
      'examplesJson',
      this,
    );
    usageNote = _is.ColumnString(
      'usageNote',
      this,
    );
    toneNote = _is.ColumnString(
      'toneNote',
      this,
    );
    confusedWordsNote = _is.ColumnString(
      'confusedWordsNote',
      this,
    );
    verificationStatus = _is.ColumnString(
      'verificationStatus',
      this,
    );
    isSeedWord = _is.ColumnBool(
      'isSeedWord',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final WordEntryUpdateTable updateTable;

  late final _is.ColumnString word;

  late final _is.ColumnString displayWord;

  late final _is.ColumnString ipa;

  late final _is.ColumnString audioUrl;

  late final _is.ColumnString primaryPos;

  late final _is.ColumnString hindiMeaning;

  late final _is.ColumnString hindiTransliteration;

  late final _is.ColumnString simpleExplanation;

  late final _is.ColumnString meaningsJson;

  late final _is.ColumnString synonymsJson;

  late final _is.ColumnString antonymsJson;

  late final _is.ColumnString easierAlternativesJson;

  late final _is.ColumnString relatedWordsJson;

  late final _is.ColumnString examplesJson;

  late final _is.ColumnString usageNote;

  late final _is.ColumnString toneNote;

  late final _is.ColumnString confusedWordsNote;

  late final _is.ColumnString verificationStatus;

  late final _is.ColumnBool isSeedWord;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    word,
    displayWord,
    ipa,
    audioUrl,
    primaryPos,
    hindiMeaning,
    hindiTransliteration,
    simpleExplanation,
    meaningsJson,
    synonymsJson,
    antonymsJson,
    easierAlternativesJson,
    relatedWordsJson,
    examplesJson,
    usageNote,
    toneNote,
    confusedWordsNote,
    verificationStatus,
    isSeedWord,
    createdAt,
    updatedAt,
  ];
}

class WordEntryInclude extends _is.IncludeObject {
  WordEntryInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => WordEntry.t;
}

class WordEntryIncludeList extends _is.IncludeList {
  WordEntryIncludeList._({
    _is.WhereExpressionBuilder<WordEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(WordEntry.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => WordEntry.t;
}

class WordEntryRepository {
  const WordEntryRepository._();

  /// Returns a list of [WordEntry]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<WordEntry>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WordEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WordEntryTable>? orderBy,
    _is.OrderByListBuilder<WordEntryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<WordEntry>(
      where: where?.call(WordEntry.t),
      orderBy: orderBy?.call(WordEntry.t),
      orderByList: orderByList?.call(WordEntry.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [WordEntry]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `WordEntry.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<WordEntry>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WordEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WordEntryTable>? orderBy,
    _is.OrderByListBuilder<WordEntryTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<WordEntry>(
      where: where?.call(WordEntry.t),
      orderBy: orderBy?.call(WordEntry.t),
      orderByList: orderByList?.call(WordEntry.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [WordEntry] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<WordEntry?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WordEntryTable>? where,
    int? offset,
    _is.OrderByBuilder<WordEntryTable>? orderBy,
    _is.OrderByListBuilder<WordEntryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<WordEntry>(
      where: where?.call(WordEntry.t),
      orderBy: orderBy?.call(WordEntry.t),
      orderByList: orderByList?.call(WordEntry.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [WordEntry] by its [id] or null if no such row exists.
  Future<WordEntry?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<WordEntry>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [WordEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [WordEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<WordEntry>> insert(
    _is.DatabaseSession session,
    List<WordEntry> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<WordEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [WordEntry] and returns the inserted row.
  ///
  /// The returned [WordEntry] will have its `id` field set.
  Future<WordEntry> insertRow(
    _is.DatabaseSession session,
    WordEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<WordEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [WordEntry]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [WordEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<WordEntry>> upsert(
    _is.DatabaseSession session,
    List<WordEntry> rows, {
    required _is.ColumnSelections<WordEntryTable> conflictColumns,
    _is.ColumnSelections<WordEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<WordEntryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<WordEntry>(
      rows,
      conflictColumns: conflictColumns(WordEntry.t),
      updateColumns: updateColumns?.call(WordEntry.t),
      updateWhere: updateWhere?.call(WordEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [WordEntry] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [WordEntry] will have its `id` field set.
  Future<WordEntry?> upsertRow(
    _is.DatabaseSession session,
    WordEntry row, {
    required _is.ColumnSelections<WordEntryTable> conflictColumns,
    _is.ColumnSelections<WordEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<WordEntryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<WordEntry>(
      row,
      conflictColumns: conflictColumns(WordEntry.t),
      updateColumns: updateColumns?.call(WordEntry.t),
      updateWhere: updateWhere?.call(WordEntry.t),
      transaction: transaction,
    );
  }

  /// Updates all [WordEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<WordEntry>> update(
    _is.DatabaseSession session,
    List<WordEntry> rows, {
    _is.ColumnSelections<WordEntryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<WordEntry>(
      rows,
      columns: columns?.call(WordEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [WordEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<WordEntry> updateRow(
    _is.DatabaseSession session,
    WordEntry row, {
    _is.ColumnSelections<WordEntryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<WordEntry>(
      row,
      columns: columns?.call(WordEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [WordEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<WordEntry?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<WordEntryUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<WordEntry>(
      id,
      columnValues: columnValues(WordEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [WordEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<WordEntry>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<WordEntryUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<WordEntryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WordEntryTable>? orderBy,
    _is.OrderByListBuilder<WordEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<WordEntry>(
      columnValues: columnValues(WordEntry.t.updateTable),
      where: where(WordEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(WordEntry.t),
      orderByList: orderByList?.call(WordEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [WordEntry]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<WordEntry>> delete(
    _is.DatabaseSession session,
    List<WordEntry> rows, {
    _is.OrderByBuilder<WordEntryTable>? orderBy,
    _is.OrderByListBuilder<WordEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<WordEntry>(
      rows,
      orderBy: orderBy?.call(WordEntry.t),
      orderByList: orderByList?.call(WordEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [WordEntry].
  Future<WordEntry> deleteRow(
    _is.DatabaseSession session,
    WordEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<WordEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<WordEntry>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<WordEntryTable> where,
    _is.OrderByBuilder<WordEntryTable>? orderBy,
    _is.OrderByListBuilder<WordEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<WordEntry>(
      where: where(WordEntry.t),
      orderBy: orderBy?.call(WordEntry.t),
      orderByList: orderByList?.call(WordEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WordEntryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<WordEntry>(
      where: where?.call(WordEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [WordEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<WordEntryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<WordEntry>(
      where: where(WordEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
