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
import '../vocabulary/saved_word_view.dart' as _isq027vq;

abstract class PaginatedSavedWords
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaginatedSavedWords._({
    required this.items,
    required this.totalCount,
    required this.hasMore,
  });

  factory PaginatedSavedWords({
    required List<_isq027vq.SavedWordView> items,
    required int totalCount,
    required bool hasMore,
  }) = _PaginatedSavedWordsImpl;

  factory PaginatedSavedWords.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaginatedSavedWords(
      items: _irfvbxxn.Protocol().deserialize<List<_isq027vq.SavedWordView>>(
        jsonSerialization['items'],
      ),
      totalCount: jsonSerialization['totalCount'] as int,
      hasMore: _isc.BoolJsonExtension.fromJson(jsonSerialization['hasMore']),
    );
  }

  List<_isq027vq.SavedWordView> items;

  int totalCount;

  bool hasMore;

  /// Returns a shallow copy of this [PaginatedSavedWords]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaginatedSavedWords copyWith({
    List<_isq027vq.SavedWordView>? items,
    int? totalCount,
    bool? hasMore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaginatedSavedWords',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'totalCount': totalCount,
      'hasMore': hasMore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaginatedSavedWords',
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'totalCount': totalCount,
      'hasMore': hasMore,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PaginatedSavedWordsImpl extends PaginatedSavedWords {
  _PaginatedSavedWordsImpl({
    required List<_isq027vq.SavedWordView> items,
    required int totalCount,
    required bool hasMore,
  }) : super._(
         items: items,
         totalCount: totalCount,
         hasMore: hasMore,
       );

  /// Returns a shallow copy of this [PaginatedSavedWords]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaginatedSavedWords copyWith({
    List<_isq027vq.SavedWordView>? items,
    int? totalCount,
    bool? hasMore,
  }) {
    return PaginatedSavedWords(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}
