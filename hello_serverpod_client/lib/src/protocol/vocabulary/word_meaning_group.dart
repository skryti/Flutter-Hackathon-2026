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
import '../vocabulary/word_meaning_item.dart' as _imoc1esh;

abstract class WordMeaningGroup
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WordMeaningGroup._({
    required this.partOfSpeech,
    required this.definitions,
  });

  factory WordMeaningGroup({
    required String partOfSpeech,
    required List<_imoc1esh.WordMeaningItem> definitions,
  }) = _WordMeaningGroupImpl;

  factory WordMeaningGroup.fromJson(Map<String, dynamic> jsonSerialization) {
    return WordMeaningGroup(
      partOfSpeech: jsonSerialization['partOfSpeech'] as String,
      definitions: _irfvbxxn.Protocol()
          .deserialize<List<_imoc1esh.WordMeaningItem>>(
            jsonSerialization['definitions'],
          ),
    );
  }

  String partOfSpeech;

  List<_imoc1esh.WordMeaningItem> definitions;

  /// Returns a shallow copy of this [WordMeaningGroup]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WordMeaningGroup copyWith({
    String? partOfSpeech,
    List<_imoc1esh.WordMeaningItem>? definitions,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WordMeaningGroup',
      'partOfSpeech': partOfSpeech,
      'definitions': definitions.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WordMeaningGroup',
      'partOfSpeech': partOfSpeech,
      'definitions': definitions.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _WordMeaningGroupImpl extends WordMeaningGroup {
  _WordMeaningGroupImpl({
    required String partOfSpeech,
    required List<_imoc1esh.WordMeaningItem> definitions,
  }) : super._(
         partOfSpeech: partOfSpeech,
         definitions: definitions,
       );

  /// Returns a shallow copy of this [WordMeaningGroup]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WordMeaningGroup copyWith({
    String? partOfSpeech,
    List<_imoc1esh.WordMeaningItem>? definitions,
  }) {
    return WordMeaningGroup(
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      definitions:
          definitions ?? this.definitions.map((e0) => e0.copyWith()).toList(),
    );
  }
}
