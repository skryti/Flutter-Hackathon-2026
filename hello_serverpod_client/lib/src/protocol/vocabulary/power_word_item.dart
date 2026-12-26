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

abstract class PowerWordItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PowerWordItem._({
    required this.word,
    required this.shortMeaning,
    required this.hindiMeaning,
    required this.hindiTransliteration,
  });

  factory PowerWordItem({
    required String word,
    required String shortMeaning,
    required String hindiMeaning,
    required String hindiTransliteration,
  }) = _PowerWordItemImpl;

  factory PowerWordItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return PowerWordItem(
      word: jsonSerialization['word'] as String,
      shortMeaning: jsonSerialization['shortMeaning'] as String,
      hindiMeaning: jsonSerialization['hindiMeaning'] as String,
      hindiTransliteration: jsonSerialization['hindiTransliteration'] as String,
    );
  }

  String word;

  String shortMeaning;

  String hindiMeaning;

  String hindiTransliteration;

  /// Returns a shallow copy of this [PowerWordItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PowerWordItem copyWith({
    String? word,
    String? shortMeaning,
    String? hindiMeaning,
    String? hindiTransliteration,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PowerWordItem',
      'word': word,
      'shortMeaning': shortMeaning,
      'hindiMeaning': hindiMeaning,
      'hindiTransliteration': hindiTransliteration,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PowerWordItem',
      'word': word,
      'shortMeaning': shortMeaning,
      'hindiMeaning': hindiMeaning,
      'hindiTransliteration': hindiTransliteration,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PowerWordItemImpl extends PowerWordItem {
  _PowerWordItemImpl({
    required String word,
    required String shortMeaning,
    required String hindiMeaning,
    required String hindiTransliteration,
  }) : super._(
         word: word,
         shortMeaning: shortMeaning,
         hindiMeaning: hindiMeaning,
         hindiTransliteration: hindiTransliteration,
       );

  /// Returns a shallow copy of this [PowerWordItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PowerWordItem copyWith({
    String? word,
    String? shortMeaning,
    String? hindiMeaning,
    String? hindiTransliteration,
  }) {
    return PowerWordItem(
      word: word ?? this.word,
      shortMeaning: shortMeaning ?? this.shortMeaning,
      hindiMeaning: hindiMeaning ?? this.hindiMeaning,
      hindiTransliteration: hindiTransliteration ?? this.hindiTransliteration,
    );
  }
}
