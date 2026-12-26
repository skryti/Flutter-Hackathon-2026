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

abstract class WordRelation
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WordRelation._({
    required this.word,
    required this.meaning,
    this.relationship,
  });

  factory WordRelation({
    required String word,
    required String meaning,
    String? relationship,
  }) = _WordRelationImpl;

  factory WordRelation.fromJson(Map<String, dynamic> jsonSerialization) {
    return WordRelation(
      word: jsonSerialization['word'] as String,
      meaning: jsonSerialization['meaning'] as String,
      relationship: jsonSerialization['relationship'] as String?,
    );
  }

  String word;

  String meaning;

  String? relationship;

  /// Returns a shallow copy of this [WordRelation]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WordRelation copyWith({
    String? word,
    String? meaning,
    String? relationship,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WordRelation',
      'word': word,
      'meaning': meaning,
      if (relationship != null) 'relationship': relationship,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WordRelation',
      'word': word,
      'meaning': meaning,
      if (relationship != null) 'relationship': relationship,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WordRelationImpl extends WordRelation {
  _WordRelationImpl({
    required String word,
    required String meaning,
    String? relationship,
  }) : super._(
         word: word,
         meaning: meaning,
         relationship: relationship,
       );

  /// Returns a shallow copy of this [WordRelation]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WordRelation copyWith({
    String? word,
    String? meaning,
    Object? relationship = _Undefined,
  }) {
    return WordRelation(
      word: word ?? this.word,
      meaning: meaning ?? this.meaning,
      relationship: relationship is String? ? relationship : this.relationship,
    );
  }
}
