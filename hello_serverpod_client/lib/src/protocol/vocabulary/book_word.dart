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

abstract class BookWord
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int bookId;

  int wordEntryId;

  int? pageNumber;

  String? contextSnippet;

  DateTime createdAt;

  /// Returns a shallow copy of this [BookWord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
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

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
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
  @_isc.useResult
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
