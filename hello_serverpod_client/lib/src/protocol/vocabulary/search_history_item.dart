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
import 'package:hello_serverpod_client/src/protocol/protocol.dart' as _irfvbxxn;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../vocabulary/word_entry.dart' as _idscfktl;

abstract class SearchHistoryItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SearchHistoryItem._({
    required this.id,
    required this.queryWord,
    required this.searchedAt,
    required this.wordEntry,
    required this.isSaved,
  });

  factory SearchHistoryItem({
    required int id,
    required String queryWord,
    required DateTime searchedAt,
    required _idscfktl.WordEntry wordEntry,
    required bool isSaved,
  }) = _SearchHistoryItemImpl;

  factory SearchHistoryItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return SearchHistoryItem(
      id: jsonSerialization['id'] as int,
      queryWord: jsonSerialization['queryWord'] as String,
      searchedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['searchedAt'],
      ),
      wordEntry: _irfvbxxn.Protocol().deserialize<_idscfktl.WordEntry>(
        jsonSerialization['wordEntry'],
      ),
      isSaved: _isc.BoolJsonExtension.fromJson(jsonSerialization['isSaved']),
    );
  }

  int id;

  String queryWord;

  DateTime searchedAt;

  _idscfktl.WordEntry wordEntry;

  bool isSaved;

  /// Returns a shallow copy of this [SearchHistoryItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SearchHistoryItem copyWith({
    int? id,
    String? queryWord,
    DateTime? searchedAt,
    _idscfktl.WordEntry? wordEntry,
    bool? isSaved,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SearchHistoryItem',
      'id': id,
      'queryWord': queryWord,
      'searchedAt': searchedAt.toJson(),
      'wordEntry': wordEntry.toJson(),
      'isSaved': isSaved,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SearchHistoryItem',
      'id': id,
      'queryWord': queryWord,
      'searchedAt': searchedAt.toJson(),
      'wordEntry': wordEntry.toJsonForProtocol(),
      'isSaved': isSaved,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SearchHistoryItemImpl extends SearchHistoryItem {
  _SearchHistoryItemImpl({
    required int id,
    required String queryWord,
    required DateTime searchedAt,
    required _idscfktl.WordEntry wordEntry,
    required bool isSaved,
  }) : super._(
         id: id,
         queryWord: queryWord,
         searchedAt: searchedAt,
         wordEntry: wordEntry,
         isSaved: isSaved,
       );

  /// Returns a shallow copy of this [SearchHistoryItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SearchHistoryItem copyWith({
    int? id,
    String? queryWord,
    DateTime? searchedAt,
    _idscfktl.WordEntry? wordEntry,
    bool? isSaved,
  }) {
    return SearchHistoryItem(
      id: id ?? this.id,
      queryWord: queryWord ?? this.queryWord,
      searchedAt: searchedAt ?? this.searchedAt,
      wordEntry: wordEntry ?? this.wordEntry.copyWith(),
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
