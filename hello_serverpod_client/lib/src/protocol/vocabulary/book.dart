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

abstract class Book
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Book._({
    this.id,
    required this.authUserId,
    required this.title,
    this.author,
    required this.createdAt,
  });

  factory Book({
    int? id,
    required _isc.UuidValue authUserId,
    required String title,
    String? author,
    required DateTime createdAt,
  }) = _BookImpl;

  factory Book.fromJson(Map<String, dynamic> jsonSerialization) {
    return Book(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      title: jsonSerialization['title'] as String,
      author: jsonSerialization['author'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue authUserId;

  String title;

  String? author;

  DateTime createdAt;

  /// Returns a shallow copy of this [Book]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Book copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    String? title,
    String? author,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Book',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'title': title,
      if (author != null) 'author': author,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Book',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'title': title,
      if (author != null) 'author': author,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _BookImpl extends Book {
  _BookImpl({
    int? id,
    required _isc.UuidValue authUserId,
    required String title,
    String? author,
    required DateTime createdAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         title: title,
         author: author,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Book]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Book copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    String? title,
    Object? author = _Undefined,
    DateTime? createdAt,
  }) {
    return Book(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      title: title ?? this.title,
      author: author is String? ? author : this.author,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
