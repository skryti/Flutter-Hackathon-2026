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

abstract class CalendarSavedWord
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CalendarSavedWord._({
    required this.wordEntryId,
    required this.word,
    required this.displayWord,
    required this.primaryPos,
    required this.hindiMeaning,
  });

  factory CalendarSavedWord({
    required int wordEntryId,
    required String word,
    required String displayWord,
    required String primaryPos,
    required String hindiMeaning,
  }) = _CalendarSavedWordImpl;

  factory CalendarSavedWord.fromJson(Map<String, dynamic> jsonSerialization) {
    return CalendarSavedWord(
      wordEntryId: jsonSerialization['wordEntryId'] as int,
      word: jsonSerialization['word'] as String,
      displayWord: jsonSerialization['displayWord'] as String,
      primaryPos: jsonSerialization['primaryPos'] as String,
      hindiMeaning: jsonSerialization['hindiMeaning'] as String,
    );
  }

  int wordEntryId;

  String word;

  String displayWord;

  String primaryPos;

  String hindiMeaning;

  /// Returns a shallow copy of this [CalendarSavedWord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CalendarSavedWord copyWith({
    int? wordEntryId,
    String? word,
    String? displayWord,
    String? primaryPos,
    String? hindiMeaning,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CalendarSavedWord',
      'wordEntryId': wordEntryId,
      'word': word,
      'displayWord': displayWord,
      'primaryPos': primaryPos,
      'hindiMeaning': hindiMeaning,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CalendarSavedWord',
      'wordEntryId': wordEntryId,
      'word': word,
      'displayWord': displayWord,
      'primaryPos': primaryPos,
      'hindiMeaning': hindiMeaning,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CalendarSavedWordImpl extends CalendarSavedWord {
  _CalendarSavedWordImpl({
    required int wordEntryId,
    required String word,
    required String displayWord,
    required String primaryPos,
    required String hindiMeaning,
  }) : super._(
         wordEntryId: wordEntryId,
         word: word,
         displayWord: displayWord,
         primaryPos: primaryPos,
         hindiMeaning: hindiMeaning,
       );

  /// Returns a shallow copy of this [CalendarSavedWord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CalendarSavedWord copyWith({
    int? wordEntryId,
    String? word,
    String? displayWord,
    String? primaryPos,
    String? hindiMeaning,
  }) {
    return CalendarSavedWord(
      wordEntryId: wordEntryId ?? this.wordEntryId,
      word: word ?? this.word,
      displayWord: displayWord ?? this.displayWord,
      primaryPos: primaryPos ?? this.primaryPos,
      hindiMeaning: hindiMeaning ?? this.hindiMeaning,
    );
  }
}
