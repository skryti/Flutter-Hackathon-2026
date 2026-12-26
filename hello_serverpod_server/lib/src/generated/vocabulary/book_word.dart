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

abstract class BookWord
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  BookWord._({
    this.id,
    required this.bookId,
    required this.wordEntryId,
    this.pageNumber,
    this.contextSnippet,
    required this.createdAt,
  });

  factory BookWord({
    int? id,
    required int bookId,
    required int wordEntryId,
    int? pageNumber,
    String? contextSnippet,
    required DateTime createdAt,
  }) = _BookWordImpl;

  factory BookWord.fromJson(Map<String, dynamic> jsonSerialization) {
    return BookWord(
      id: jsonSerialization['id'] as int?,
      bookId: jsonSerialization['bookId'] as int,
      wordEntryId: jsonSerialization['wordEntryId'] as int,
      pageNumber: jsonSerialization['pageNumber'] as int?,
      contextSnippet: jsonSerialization['contextSnippet'] as String?,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = BookWordTable();

  static const db = BookWordRepository._();

  @override
  int? id;

  int bookId;

  int wordEntryId;

  int? pageNumber;

  String? contextSnippet;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [BookWord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  BookWord copyWith({
    int? id,
    int? bookId,
    int? wordEntryId,
    int? pageNumber,
    String? contextSnippet,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BookWord',
      if (id != null) 'id': id,
      'bookId': bookId,
      'wordEntryId': wordEntryId,
      if (pageNumber != null) 'pageNumber': pageNumber,
      if (contextSnippet != null) 'contextSnippet': contextSnippet,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BookWord',
      if (id != null) 'id': id,
      'bookId': bookId,
      'wordEntryId': wordEntryId,
      if (pageNumber != null) 'pageNumber': pageNumber,
      if (contextSnippet != null) 'contextSnippet': contextSnippet,
      'createdAt': createdAt.toJson(),
    };
  }

  static BookWordInclude include() {
    return BookWordInclude._();
  }

  static BookWordIncludeList includeList({
    _is.WhereExpressionBuilder<BookWordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BookWordTable>? orderBy,
    _is.OrderByListBuilder<BookWordTable>? orderByList,
    BookWordInclude? include,
  }) {
    return BookWordIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BookWord.t),
      orderByList: orderByList?.call(BookWord.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BookWordImpl extends BookWord {
  _BookWordImpl({
    int? id,
    required int bookId,
    required int wordEntryId,
    int? pageNumber,
    String? contextSnippet,
    required DateTime createdAt,
  }) : super._(
         id: id,
         bookId: bookId,
         wordEntryId: wordEntryId,
         pageNumber: pageNumber,
         contextSnippet: contextSnippet,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [BookWord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  BookWord copyWith({
    Object? id = _Undefined,
    int? bookId,
    int? wordEntryId,
    Object? pageNumber = _Undefined,
    Object? contextSnippet = _Undefined,
    DateTime? createdAt,
  }) {
    return BookWord(
      id: id is int? ? id : this.id,
      bookId: bookId ?? this.bookId,
      wordEntryId: wordEntryId ?? this.wordEntryId,
      pageNumber: pageNumber is int? ? pageNumber : this.pageNumber,
      contextSnippet: contextSnippet is String?
          ? contextSnippet
          : this.contextSnippet,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class BookWordUpdateTable extends _is.UpdateTable<BookWordTable> {
  BookWordUpdateTable(super.table);

  _is.ColumnValue<int, int> bookId(int value) => _is.ColumnValue(
    table.bookId,
    value,
  );

  _is.ColumnValue<int, int> wordEntryId(int value) => _is.ColumnValue(
    table.wordEntryId,
    value,
  );

  _is.ColumnValue<int, int> pageNumber(int? value) => _is.ColumnValue(
    table.pageNumber,
    value,
  );

  _is.ColumnValue<String, String> contextSnippet(String? value) =>
      _is.ColumnValue(
        table.contextSnippet,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class BookWordTable extends _is.Table<int?> {
  BookWordTable({super.tableRelation}) : super(tableName: 'book_word') {
    updateTable = BookWordUpdateTable(this);
    bookId = _is.ColumnInt(
      'bookId',
      this,
    );
    wordEntryId = _is.ColumnInt(
      'wordEntryId',
      this,
    );
    pageNumber = _is.ColumnInt(
      'pageNumber',
      this,
    );
    contextSnippet = _is.ColumnString(
      'contextSnippet',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final BookWordUpdateTable updateTable;

  late final _is.ColumnInt bookId;

  late final _is.ColumnInt wordEntryId;

  late final _is.ColumnInt pageNumber;

  late final _is.ColumnString contextSnippet;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    bookId,
    wordEntryId,
    pageNumber,
    contextSnippet,
    createdAt,
  ];
}

class BookWordInclude extends _is.IncludeObject {
  BookWordInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => BookWord.t;
}

class BookWordIncludeList extends _is.IncludeList {
  BookWordIncludeList._({
    _is.WhereExpressionBuilder<BookWordTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(BookWord.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => BookWord.t;
}

class BookWordRepository {
  const BookWordRepository._();

  /// Returns a list of [BookWord]s matching the given query parameters.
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
  Future<List<BookWord>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BookWordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BookWordTable>? orderBy,
    _is.OrderByListBuilder<BookWordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<BookWord>(
      where: where?.call(BookWord.t),
      orderBy: orderBy?.call(BookWord.t),
      orderByList: orderByList?.call(BookWord.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [BookWord]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `BookWord.t`.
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
  _ida.Stream<List<BookWord>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BookWordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BookWordTable>? orderBy,
    _is.OrderByListBuilder<BookWordTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<BookWord>(
      where: where?.call(BookWord.t),
      orderBy: orderBy?.call(BookWord.t),
      orderByList: orderByList?.call(BookWord.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [BookWord] matching the given query parameters.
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
  Future<BookWord?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BookWordTable>? where,
    int? offset,
    _is.OrderByBuilder<BookWordTable>? orderBy,
    _is.OrderByListBuilder<BookWordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<BookWord>(
      where: where?.call(BookWord.t),
      orderBy: orderBy?.call(BookWord.t),
      orderByList: orderByList?.call(BookWord.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [BookWord] by its [id] or null if no such row exists.
  Future<BookWord?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<BookWord>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [BookWord]s in the list and returns the inserted rows.
  ///
  /// The returned [BookWord]s will have their `id` fields set.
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
  Future<List<BookWord>> insert(
    _is.DatabaseSession session,
    List<BookWord> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<BookWord>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [BookWord] and returns the inserted row.
  ///
  /// The returned [BookWord] will have its `id` field set.
  Future<BookWord> insertRow(
    _is.DatabaseSession session,
    BookWord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<BookWord>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [BookWord]s in the list and returns the resulting rows.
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
  /// The returned [BookWord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BookWord>> upsert(
    _is.DatabaseSession session,
    List<BookWord> rows, {
    required _is.ColumnSelections<BookWordTable> conflictColumns,
    _is.ColumnSelections<BookWordTable>? updateColumns,
    _is.WhereExpressionBuilder<BookWordTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<BookWord>(
      rows,
      conflictColumns: conflictColumns(BookWord.t),
      updateColumns: updateColumns?.call(BookWord.t),
      updateWhere: updateWhere?.call(BookWord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [BookWord] and returns the resulting row.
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
  /// The returned [BookWord] will have its `id` field set.
  Future<BookWord?> upsertRow(
    _is.DatabaseSession session,
    BookWord row, {
    required _is.ColumnSelections<BookWordTable> conflictColumns,
    _is.ColumnSelections<BookWordTable>? updateColumns,
    _is.WhereExpressionBuilder<BookWordTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<BookWord>(
      row,
      conflictColumns: conflictColumns(BookWord.t),
      updateColumns: updateColumns?.call(BookWord.t),
      updateWhere: updateWhere?.call(BookWord.t),
      transaction: transaction,
    );
  }

  /// Updates all [BookWord]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BookWord>> update(
    _is.DatabaseSession session,
    List<BookWord> rows, {
    _is.ColumnSelections<BookWordTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<BookWord>(
      rows,
      columns: columns?.call(BookWord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [BookWord]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<BookWord> updateRow(
    _is.DatabaseSession session,
    BookWord row, {
    _is.ColumnSelections<BookWordTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<BookWord>(
      row,
      columns: columns?.call(BookWord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [BookWord] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<BookWord?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<BookWordUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<BookWord>(
      id,
      columnValues: columnValues(BookWord.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [BookWord]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<BookWord>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<BookWordUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<BookWordTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<BookWordTable>? orderBy,
    _is.OrderByListBuilder<BookWordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<BookWord>(
      columnValues: columnValues(BookWord.t.updateTable),
      where: where(BookWord.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(BookWord.t),
      orderByList: orderByList?.call(BookWord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [BookWord]s in the list and returns the deleted rows.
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
  Future<List<BookWord>> delete(
    _is.DatabaseSession session,
    List<BookWord> rows, {
    _is.OrderByBuilder<BookWordTable>? orderBy,
    _is.OrderByListBuilder<BookWordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<BookWord>(
      rows,
      orderBy: orderBy?.call(BookWord.t),
      orderByList: orderByList?.call(BookWord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [BookWord].
  Future<BookWord> deleteRow(
    _is.DatabaseSession session,
    BookWord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<BookWord>(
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
  Future<List<BookWord>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BookWordTable> where,
    _is.OrderByBuilder<BookWordTable>? orderBy,
    _is.OrderByListBuilder<BookWordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<BookWord>(
      where: where(BookWord.t),
      orderBy: orderBy?.call(BookWord.t),
      orderByList: orderByList?.call(BookWord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<BookWordTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<BookWord>(
      where: where?.call(BookWord.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [BookWord] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<BookWordTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<BookWord>(
      where: where(BookWord.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
