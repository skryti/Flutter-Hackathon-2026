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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class SearchHistory
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SearchHistory._({
    this.id,
    required this.authUserId,
    required this.wordEntryId,
    required this.queryWord,
    required this.searchedAt,
  });

  factory SearchHistory({
    int? id,
    required _isc.UuidValue authUserId,
    required int wordEntryId,
    required String queryWord,
    required DateTime searchedAt,
  }) = _SearchHistoryImpl;

  factory SearchHistory.fromJson(Map<String, dynamic> jsonSerialization) {
    return SearchHistory(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      wordEntryId: jsonSerialization['wordEntryId'] as int,
      queryWord: jsonSerialization['queryWord'] as String,
      searchedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['searchedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue authUserId;

  int wordEntryId;

  String queryWord;

  DateTime searchedAt;

  /// Returns a shallow copy of this [SearchHistory]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SearchHistory copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    int? wordEntryId,
    String? queryWord,
    DateTime? searchedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SearchHistory',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'wordEntryId': wordEntryId,
      'queryWord': queryWord,
      'searchedAt': searchedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SearchHistory',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'wordEntryId': wordEntryId,
      'queryWord': queryWord,
      'searchedAt': searchedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SearchHistoryImpl extends SearchHistory {
  _SearchHistoryImpl({
    int? id,
    required _isc.UuidValue authUserId,
    required int wordEntryId,
    required String queryWord,
    required DateTime searchedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         wordEntryId: wordEntryId,
         queryWord: queryWord,
         searchedAt: searchedAt,
       );

  /// Returns a shallow copy of this [SearchHistory]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SearchHistory copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    int? wordEntryId,
    String? queryWord,
    DateTime? searchedAt,
  }) {
    return SearchHistory(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      wordEntryId: wordEntryId ?? this.wordEntryId,
      queryWord: queryWord ?? this.queryWord,
      searchedAt: searchedAt ?? this.searchedAt,
    );
  }
}
