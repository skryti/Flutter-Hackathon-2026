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
import '../vocabulary/word_meaning_group.dart' as _iip82ueo;
import '../vocabulary/word_relation.dart' as _ivlfirvo;

abstract class WordDetails
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WordDetails._({
    required this.entry,
    required this.meanings,
    required this.synonyms,
    required this.antonyms,
    required this.easierAlternatives,
    required this.relatedWords,
    required this.examples,
    required this.isSaved,
    this.savedWordId,
    this.savedNote,
    this.savedAt,
    required this.cacheHit,
  });

  factory WordDetails({
    required _idscfktl.WordEntry entry,
    required List<_iip82ueo.WordMeaningGroup> meanings,
    required List<_ivlfirvo.WordRelation> synonyms,
    required List<_ivlfirvo.WordRelation> antonyms,
    required List<_ivlfirvo.WordRelation> easierAlternatives,
    required List<_ivlfirvo.WordRelation> relatedWords,
    required List<String> examples,
    required bool isSaved,
    int? savedWordId,
    String? savedNote,
    DateTime? savedAt,
    required bool cacheHit,
  }) = _WordDetailsImpl;

  factory WordDetails.fromJson(Map<String, dynamic> jsonSerialization) {
    return WordDetails(
      entry: _irfvbxxn.Protocol().deserialize<_idscfktl.WordEntry>(
        jsonSerialization['entry'],
      ),
      meanings: _irfvbxxn.Protocol()
          .deserialize<List<_iip82ueo.WordMeaningGroup>>(
            jsonSerialization['meanings'],
          ),
      synonyms: _irfvbxxn.Protocol().deserialize<List<_ivlfirvo.WordRelation>>(
        jsonSerialization['synonyms'],
      ),
      antonyms: _irfvbxxn.Protocol().deserialize<List<_ivlfirvo.WordRelation>>(
        jsonSerialization['antonyms'],
      ),
      easierAlternatives: _irfvbxxn.Protocol()
          .deserialize<List<_ivlfirvo.WordRelation>>(
            jsonSerialization['easierAlternatives'],
          ),
      relatedWords: _irfvbxxn.Protocol()
          .deserialize<List<_ivlfirvo.WordRelation>>(
            jsonSerialization['relatedWords'],
          ),
      examples: _irfvbxxn.Protocol().deserialize<List<String>>(
        jsonSerialization['examples'],
      ),
      isSaved: _isc.BoolJsonExtension.fromJson(jsonSerialization['isSaved']),
      savedWordId: jsonSerialization['savedWordId'] as int?,
      savedNote: jsonSerialization['savedNote'] as String?,
      savedAt: jsonSerialization['savedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['savedAt']),
      cacheHit: _isc.BoolJsonExtension.fromJson(jsonSerialization['cacheHit']),
    );
  }

  _idscfktl.WordEntry entry;

  List<_iip82ueo.WordMeaningGroup> meanings;

  List<_ivlfirvo.WordRelation> synonyms;

  List<_ivlfirvo.WordRelation> antonyms;

  List<_ivlfirvo.WordRelation> easierAlternatives;

  List<_ivlfirvo.WordRelation> relatedWords;

  List<String> examples;

  bool isSaved;

  int? savedWordId;

  String? savedNote;

  DateTime? savedAt;

  bool cacheHit;

  /// Returns a shallow copy of this [WordDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WordDetails copyWith({
    _idscfktl.WordEntry? entry,
    List<_iip82ueo.WordMeaningGroup>? meanings,
    List<_ivlfirvo.WordRelation>? synonyms,
    List<_ivlfirvo.WordRelation>? antonyms,
    List<_ivlfirvo.WordRelation>? easierAlternatives,
    List<_ivlfirvo.WordRelation>? relatedWords,
    List<String>? examples,
    bool? isSaved,
    int? savedWordId,
    String? savedNote,
    DateTime? savedAt = const _isc.$UndefinedDateTime(),
    bool? cacheHit,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WordDetails',
      'entry': entry.toJson(),
      'meanings': meanings.toJson(valueToJson: (v) => v.toJson()),
      'synonyms': synonyms.toJson(valueToJson: (v) => v.toJson()),
      'antonyms': antonyms.toJson(valueToJson: (v) => v.toJson()),
      'easierAlternatives': easierAlternatives.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'relatedWords': relatedWords.toJson(valueToJson: (v) => v.toJson()),
      'examples': examples.toJson(),
      'isSaved': isSaved,
      if (savedWordId != null) 'savedWordId': savedWordId,
      if (savedNote != null) 'savedNote': savedNote,
      if (savedAt != null) 'savedAt': savedAt?.toJson(),
      'cacheHit': cacheHit,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WordDetails',
      'entry': entry.toJsonForProtocol(),
      'meanings': meanings.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'synonyms': synonyms.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'antonyms': antonyms.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'easierAlternatives': easierAlternatives.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'relatedWords': relatedWords.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'examples': examples.toJson(),
      'isSaved': isSaved,
      if (savedWordId != null) 'savedWordId': savedWordId,
      if (savedNote != null) 'savedNote': savedNote,
      if (savedAt != null) 'savedAt': savedAt?.toJson(),
      'cacheHit': cacheHit,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WordDetailsImpl extends WordDetails {
  _WordDetailsImpl({
    required _idscfktl.WordEntry entry,
    required List<_iip82ueo.WordMeaningGroup> meanings,
    required List<_ivlfirvo.WordRelation> synonyms,
    required List<_ivlfirvo.WordRelation> antonyms,
    required List<_ivlfirvo.WordRelation> easierAlternatives,
    required List<_ivlfirvo.WordRelation> relatedWords,
    required List<String> examples,
    required bool isSaved,
    int? savedWordId,
    String? savedNote,
    DateTime? savedAt,
    required bool cacheHit,
  }) : super._(
         entry: entry,
         meanings: meanings,
         synonyms: synonyms,
         antonyms: antonyms,
         easierAlternatives: easierAlternatives,
         relatedWords: relatedWords,
         examples: examples,
         isSaved: isSaved,
         savedWordId: savedWordId,
         savedNote: savedNote,
         savedAt: savedAt,
         cacheHit: cacheHit,
       );

  /// Returns a shallow copy of this [WordDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WordDetails copyWith({
    _idscfktl.WordEntry? entry,
    List<_iip82ueo.WordMeaningGroup>? meanings,
    List<_ivlfirvo.WordRelation>? synonyms,
    List<_ivlfirvo.WordRelation>? antonyms,
    List<_ivlfirvo.WordRelation>? easierAlternatives,
    List<_ivlfirvo.WordRelation>? relatedWords,
    List<String>? examples,
    bool? isSaved,
    Object? savedWordId = _Undefined,
    Object? savedNote = _Undefined,
    DateTime? savedAt = const _isc.$UndefinedDateTime(),
    bool? cacheHit,
  }) {
    return WordDetails(
      entry: entry ?? this.entry.copyWith(),
      meanings: meanings ?? this.meanings.map((e0) => e0.copyWith()).toList(),
      synonyms: synonyms ?? this.synonyms.map((e0) => e0.copyWith()).toList(),
      antonyms: antonyms ?? this.antonyms.map((e0) => e0.copyWith()).toList(),
      easierAlternatives:
          easierAlternatives ??
          this.easierAlternatives.map((e0) => e0.copyWith()).toList(),
      relatedWords:
          relatedWords ?? this.relatedWords.map((e0) => e0.copyWith()).toList(),
      examples: examples ?? this.examples.map((e0) => e0).toList(),
      isSaved: isSaved ?? this.isSaved,
      savedWordId: savedWordId is int? ? savedWordId : this.savedWordId,
      savedNote: savedNote is String? ? savedNote : this.savedNote,
      savedAt: savedAt is _isc.UndefinedSentinel ? this.savedAt : savedAt,
      cacheHit: cacheHit ?? this.cacheHit,
    );
  }
}
