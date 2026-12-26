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

abstract class DiscoveryHistory
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  DiscoveryHistory._({
    this.id,
    required this.authUserId,
    required this.wordEntryId,
    required this.action,
    required this.discoveredAt,
  });

  factory DiscoveryHistory({
    int? id,
    required _is.UuidValue authUserId,
    required int wordEntryId,
    required String action,
    required DateTime discoveredAt,
  }) = _DiscoveryHistoryImpl;

  factory DiscoveryHistory.fromJson(Map<String, dynamic> jsonSerialization) {
    return DiscoveryHistory(
      id: jsonSerialization['id'] as int?,
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      wordEntryId: jsonSerialization['wordEntryId'] as int,
      action: jsonSerialization['action'] as String,
      discoveredAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['discoveredAt'],
      ),
    );
  }

  static final t = DiscoveryHistoryTable();

  static const db = DiscoveryHistoryRepository._();

  @override
  int? id;

  _is.UuidValue authUserId;

  int wordEntryId;

  String action;

  DateTime discoveredAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [DiscoveryHistory]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  DiscoveryHistory copyWith({
    int? id,
    _is.UuidValue? authUserId,
    int? wordEntryId,
    String? action,
    DateTime? discoveredAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DiscoveryHistory',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'wordEntryId': wordEntryId,
      'action': action,
      'discoveredAt': discoveredAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DiscoveryHistory',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'wordEntryId': wordEntryId,
      'action': action,
      'discoveredAt': discoveredAt.toJson(),
    };
  }

  static DiscoveryHistoryInclude include() {
    return DiscoveryHistoryInclude._();
  }

  static DiscoveryHistoryIncludeList includeList({
    _is.WhereExpressionBuilder<DiscoveryHistoryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiscoveryHistoryTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryHistoryTable>? orderByList,
    DiscoveryHistoryInclude? include,
  }) {
    return DiscoveryHistoryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DiscoveryHistory.t),
      orderByList: orderByList?.call(DiscoveryHistory.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DiscoveryHistoryImpl extends DiscoveryHistory {
  _DiscoveryHistoryImpl({
    int? id,
    required _is.UuidValue authUserId,
    required int wordEntryId,
    required String action,
    required DateTime discoveredAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         wordEntryId: wordEntryId,
         action: action,
         discoveredAt: discoveredAt,
       );

  /// Returns a shallow copy of this [DiscoveryHistory]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  DiscoveryHistory copyWith({
    Object? id = _Undefined,
    _is.UuidValue? authUserId,
    int? wordEntryId,
    String? action,
    DateTime? discoveredAt,
  }) {
    return DiscoveryHistory(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      wordEntryId: wordEntryId ?? this.wordEntryId,
      action: action ?? this.action,
      discoveredAt: discoveredAt ?? this.discoveredAt,
    );
  }
}

class DiscoveryHistoryUpdateTable
    extends _is.UpdateTable<DiscoveryHistoryTable> {
  DiscoveryHistoryUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.authUserId,
    value,
  );

  _is.ColumnValue<int, int> wordEntryId(int value) => _is.ColumnValue(
    table.wordEntryId,
    value,
  );

  _is.ColumnValue<String, String> action(String value) => _is.ColumnValue(
    table.action,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> discoveredAt(DateTime value) =>
      _is.ColumnValue(
        table.discoveredAt,
        value,
      );
}

class DiscoveryHistoryTable extends _is.Table<int?> {
  DiscoveryHistoryTable({super.tableRelation})
    : super(tableName: 'discovery_history') {
    updateTable = DiscoveryHistoryUpdateTable(this);
    authUserId = _is.ColumnUuid(
      'authUserId',
      this,
    );
    wordEntryId = _is.ColumnInt(
      'wordEntryId',
      this,
    );
    action = _is.ColumnString(
      'action',
      this,
    );
    discoveredAt = _is.ColumnDateTime(
      'discoveredAt',
      this,
    );
  }

  late final DiscoveryHistoryUpdateTable updateTable;

  late final _is.ColumnUuid authUserId;

  late final _is.ColumnInt wordEntryId;

  late final _is.ColumnString action;

  late final _is.ColumnDateTime discoveredAt;

  @override
  List<_is.Column> get columns => [
    id,
    authUserId,
    wordEntryId,
    action,
    discoveredAt,
  ];
}

class DiscoveryHistoryInclude extends _is.IncludeObject {
  DiscoveryHistoryInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => DiscoveryHistory.t;
}

class DiscoveryHistoryIncludeList extends _is.IncludeList {
  DiscoveryHistoryIncludeList._({
    _is.WhereExpressionBuilder<DiscoveryHistoryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DiscoveryHistory.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => DiscoveryHistory.t;
}

class DiscoveryHistoryRepository {
  const DiscoveryHistoryRepository._();

  /// Returns a list of [DiscoveryHistory]s matching the given query parameters.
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
  Future<List<DiscoveryHistory>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiscoveryHistoryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiscoveryHistoryTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryHistoryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<DiscoveryHistory>(
      where: where?.call(DiscoveryHistory.t),
      orderBy: orderBy?.call(DiscoveryHistory.t),
      orderByList: orderByList?.call(DiscoveryHistory.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [DiscoveryHistory]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `DiscoveryHistory.t`.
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
  _ida.Stream<List<DiscoveryHistory>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiscoveryHistoryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiscoveryHistoryTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryHistoryTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<DiscoveryHistory>(
      where: where?.call(DiscoveryHistory.t),
      orderBy: orderBy?.call(DiscoveryHistory.t),
      orderByList: orderByList?.call(DiscoveryHistory.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [DiscoveryHistory] matching the given query parameters.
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
  Future<DiscoveryHistory?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiscoveryHistoryTable>? where,
    int? offset,
    _is.OrderByBuilder<DiscoveryHistoryTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryHistoryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<DiscoveryHistory>(
      where: where?.call(DiscoveryHistory.t),
      orderBy: orderBy?.call(DiscoveryHistory.t),
      orderByList: orderByList?.call(DiscoveryHistory.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [DiscoveryHistory] by its [id] or null if no such row exists.
  Future<DiscoveryHistory?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<DiscoveryHistory>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [DiscoveryHistory]s in the list and returns the inserted rows.
  ///
  /// The returned [DiscoveryHistory]s will have their `id` fields set.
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
  Future<List<DiscoveryHistory>> insert(
    _is.DatabaseSession session,
    List<DiscoveryHistory> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<DiscoveryHistory>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [DiscoveryHistory] and returns the inserted row.
  ///
  /// The returned [DiscoveryHistory] will have its `id` field set.
  Future<DiscoveryHistory> insertRow(
    _is.DatabaseSession session,
    DiscoveryHistory row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<DiscoveryHistory>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [DiscoveryHistory]s in the list and returns the resulting rows.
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
  /// The returned [DiscoveryHistory]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiscoveryHistory>> upsert(
    _is.DatabaseSession session,
    List<DiscoveryHistory> rows, {
    required _is.ColumnSelections<DiscoveryHistoryTable> conflictColumns,
    _is.ColumnSelections<DiscoveryHistoryTable>? updateColumns,
    _is.WhereExpressionBuilder<DiscoveryHistoryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<DiscoveryHistory>(
      rows,
      conflictColumns: conflictColumns(DiscoveryHistory.t),
      updateColumns: updateColumns?.call(DiscoveryHistory.t),
      updateWhere: updateWhere?.call(DiscoveryHistory.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [DiscoveryHistory] and returns the resulting row.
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
  /// The returned [DiscoveryHistory] will have its `id` field set.
  Future<DiscoveryHistory?> upsertRow(
    _is.DatabaseSession session,
    DiscoveryHistory row, {
    required _is.ColumnSelections<DiscoveryHistoryTable> conflictColumns,
    _is.ColumnSelections<DiscoveryHistoryTable>? updateColumns,
    _is.WhereExpressionBuilder<DiscoveryHistoryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<DiscoveryHistory>(
      row,
      conflictColumns: conflictColumns(DiscoveryHistory.t),
      updateColumns: updateColumns?.call(DiscoveryHistory.t),
      updateWhere: updateWhere?.call(DiscoveryHistory.t),
      transaction: transaction,
    );
  }

  /// Updates all [DiscoveryHistory]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiscoveryHistory>> update(
    _is.DatabaseSession session,
    List<DiscoveryHistory> rows, {
    _is.ColumnSelections<DiscoveryHistoryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<DiscoveryHistory>(
      rows,
      columns: columns?.call(DiscoveryHistory.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [DiscoveryHistory]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DiscoveryHistory> updateRow(
    _is.DatabaseSession session,
    DiscoveryHistory row, {
    _is.ColumnSelections<DiscoveryHistoryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<DiscoveryHistory>(
      row,
      columns: columns?.call(DiscoveryHistory.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DiscoveryHistory] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DiscoveryHistory?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<DiscoveryHistoryUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<DiscoveryHistory>(
      id,
      columnValues: columnValues(DiscoveryHistory.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DiscoveryHistory]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<DiscoveryHistory>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<DiscoveryHistoryUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<DiscoveryHistoryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<DiscoveryHistoryTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryHistoryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<DiscoveryHistory>(
      columnValues: columnValues(DiscoveryHistory.t.updateTable),
      where: where(DiscoveryHistory.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DiscoveryHistory.t),
      orderByList: orderByList?.call(DiscoveryHistory.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [DiscoveryHistory]s in the list and returns the deleted rows.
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
  Future<List<DiscoveryHistory>> delete(
    _is.DatabaseSession session,
    List<DiscoveryHistory> rows, {
    _is.OrderByBuilder<DiscoveryHistoryTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryHistoryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<DiscoveryHistory>(
      rows,
      orderBy: orderBy?.call(DiscoveryHistory.t),
      orderByList: orderByList?.call(DiscoveryHistory.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [DiscoveryHistory].
  Future<DiscoveryHistory> deleteRow(
    _is.DatabaseSession session,
    DiscoveryHistory row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DiscoveryHistory>(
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
  Future<List<DiscoveryHistory>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DiscoveryHistoryTable> where,
    _is.OrderByBuilder<DiscoveryHistoryTable>? orderBy,
    _is.OrderByListBuilder<DiscoveryHistoryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<DiscoveryHistory>(
      where: where(DiscoveryHistory.t),
      orderBy: orderBy?.call(DiscoveryHistory.t),
      orderByList: orderByList?.call(DiscoveryHistory.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<DiscoveryHistoryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<DiscoveryHistory>(
      where: where?.call(DiscoveryHistory.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [DiscoveryHistory] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<DiscoveryHistoryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<DiscoveryHistory>(
      where: where(DiscoveryHistory.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
