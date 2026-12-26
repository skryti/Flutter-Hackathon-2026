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

abstract class SavedWord
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SavedWord._({
    this.id,
    required this.authUserId,
    required this.wordEntryId,
    this.note,
    required this.source,
    required this.savedAt,
    required this.updatedAt,
  });

  factory SavedWord({
    int? id,
    required _isc.UuidValue authUserId,
    required int wordEntryId,
    String? note,
    required String source,
    required DateTime savedAt,
    required DateTime updatedAt,
  }) = _SavedWordImpl;

  factory SavedWord.fromJson(Map<String, dynamic> jsonSerialization) {
    return SavedWord(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      wordEntryId: jsonSerialization['wordEntryId'] as int,
      note: jsonSerialization['note'] as String?,
      source: jsonSerialization['source'] as String,
      savedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['savedAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue authUserId;

  int wordEntryId;

  String? note;

  String source;

  DateTime savedAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [SavedWord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SavedWord copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    int? wordEntryId,
    String? note,
    String? source,
    DateTime? savedAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SavedWord',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'wordEntryId': wordEntryId,
      if (note != null) 'note': note,
      'source': source,
      'savedAt': savedAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SavedWord',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'wordEntryId': wordEntryId,
      if (note != null) 'note': note,
      'source': source,
      'savedAt': savedAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SavedWordImpl extends SavedWord {
  _SavedWordImpl({
    int? id,
    required _isc.UuidValue authUserId,
    required int wordEntryId,
    String? note,
    required String source,
    required DateTime savedAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         wordEntryId: wordEntryId,
         note: note,
         source: source,
         savedAt: savedAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [SavedWord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SavedWord copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    int? wordEntryId,
    Object? note = _Undefined,
    String? source,
    DateTime? savedAt,
    DateTime? updatedAt,
  }) {
    return SavedWord(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      wordEntryId: wordEntryId ?? this.wordEntryId,
      note: note is String? ? note : this.note,
      source: source ?? this.source,
      savedAt: savedAt ?? this.savedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
