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

abstract class WordEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WordEntry._({
    this.id,
    required this.word,
    required this.displayWord,
    this.ipa,
    this.audioUrl,
    required this.primaryPos,
    required this.hindiMeaning,
    required this.hindiTransliteration,
    required this.simpleExplanation,
    required this.meaningsJson,
    required this.synonymsJson,
    required this.antonymsJson,
    required this.easierAlternativesJson,
    required this.relatedWordsJson,
    required this.examplesJson,
    required this.usageNote,
    required this.toneNote,
    required this.confusedWordsNote,
    required this.verificationStatus,
    bool? isSeedWord,
    required this.createdAt,
    required this.updatedAt,
  }) : isSeedWord = isSeedWord ?? false;

  factory WordEntry({
    int? id,
    required String word,
    required String displayWord,
    String? ipa,
    String? audioUrl,
    required String primaryPos,
    required String hindiMeaning,
    required String hindiTransliteration,
    required String simpleExplanation,
    required String meaningsJson,
    required String synonymsJson,
    required String antonymsJson,
    required String easierAlternativesJson,
    required String relatedWordsJson,
    required String examplesJson,
    required String usageNote,
    required String toneNote,
    required String confusedWordsNote,
    required String verificationStatus,
    bool? isSeedWord,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _WordEntryImpl;

  factory WordEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return WordEntry(
      id: jsonSerialization['id'] as int?,
      word: jsonSerialization['word'] as String,
      displayWord: jsonSerialization['displayWord'] as String,
      ipa: jsonSerialization['ipa'] as String?,
      audioUrl: jsonSerialization['audioUrl'] as String?,
      primaryPos: jsonSerialization['primaryPos'] as String,
      hindiMeaning: jsonSerialization['hindiMeaning'] as String,
      hindiTransliteration: jsonSerialization['hindiTransliteration'] as String,
      simpleExplanation: jsonSerialization['simpleExplanation'] as String,
      meaningsJson: jsonSerialization['meaningsJson'] as String,
      synonymsJson: jsonSerialization['synonymsJson'] as String,
      antonymsJson: jsonSerialization['antonymsJson'] as String,
      easierAlternativesJson:
          jsonSerialization['easierAlternativesJson'] as String,
      relatedWordsJson: jsonSerialization['relatedWordsJson'] as String,
      examplesJson: jsonSerialization['examplesJson'] as String,
      usageNote: jsonSerialization['usageNote'] as String,
      toneNote: jsonSerialization['toneNote'] as String,
      confusedWordsNote: jsonSerialization['confusedWordsNote'] as String,
      verificationStatus: jsonSerialization['verificationStatus'] as String,
      isSeedWord: jsonSerialization['isSeedWord'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isSeedWord']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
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

  String word;

  String displayWord;

  String? ipa;

  String? audioUrl;

  String primaryPos;

  String hindiMeaning;

  String hindiTransliteration;

  String simpleExplanation;

  String meaningsJson;

  String synonymsJson;

  String antonymsJson;

  String easierAlternativesJson;

  String relatedWordsJson;

  String examplesJson;

  String usageNote;

  String toneNote;

  String confusedWordsNote;

  String verificationStatus;

  bool isSeedWord;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [WordEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WordEntry copyWith({
    int? id,
    String? word,
    String? displayWord,
    String? ipa,
    String? audioUrl,
    String? primaryPos,
    String? hindiMeaning,
    String? hindiTransliteration,
    String? simpleExplanation,
    String? meaningsJson,
    String? synonymsJson,
    String? antonymsJson,
    String? easierAlternativesJson,
    String? relatedWordsJson,
    String? examplesJson,
    String? usageNote,
    String? toneNote,
    String? confusedWordsNote,
    String? verificationStatus,
    bool? isSeedWord,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WordEntry',
      if (id != null) 'id': id,
      'word': word,
      'displayWord': displayWord,
      if (ipa != null) 'ipa': ipa,
      if (audioUrl != null) 'audioUrl': audioUrl,
      'primaryPos': primaryPos,
      'hindiMeaning': hindiMeaning,
      'hindiTransliteration': hindiTransliteration,
      'simpleExplanation': simpleExplanation,
      'meaningsJson': meaningsJson,
      'synonymsJson': synonymsJson,
      'antonymsJson': antonymsJson,
      'easierAlternativesJson': easierAlternativesJson,
      'relatedWordsJson': relatedWordsJson,
      'examplesJson': examplesJson,
      'usageNote': usageNote,
      'toneNote': toneNote,
      'confusedWordsNote': confusedWordsNote,
      'verificationStatus': verificationStatus,
      'isSeedWord': isSeedWord,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WordEntry',
      if (id != null) 'id': id,
      'word': word,
      'displayWord': displayWord,
      if (ipa != null) 'ipa': ipa,
      if (audioUrl != null) 'audioUrl': audioUrl,
      'primaryPos': primaryPos,
      'hindiMeaning': hindiMeaning,
      'hindiTransliteration': hindiTransliteration,
      'simpleExplanation': simpleExplanation,
      'meaningsJson': meaningsJson,
      'synonymsJson': synonymsJson,
      'antonymsJson': antonymsJson,
      'easierAlternativesJson': easierAlternativesJson,
      'relatedWordsJson': relatedWordsJson,
      'examplesJson': examplesJson,
      'usageNote': usageNote,
      'toneNote': toneNote,
      'confusedWordsNote': confusedWordsNote,
      'verificationStatus': verificationStatus,
      'isSeedWord': isSeedWord,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WordEntryImpl extends WordEntry {
  _WordEntryImpl({
    int? id,
    required String word,
    required String displayWord,
    String? ipa,
    String? audioUrl,
    required String primaryPos,
    required String hindiMeaning,
    required String hindiTransliteration,
    required String simpleExplanation,
    required String meaningsJson,
    required String synonymsJson,
    required String antonymsJson,
    required String easierAlternativesJson,
    required String relatedWordsJson,
    required String examplesJson,
    required String usageNote,
    required String toneNote,
    required String confusedWordsNote,
    required String verificationStatus,
    bool? isSeedWord,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         word: word,
         displayWord: displayWord,
         ipa: ipa,
         audioUrl: audioUrl,
         primaryPos: primaryPos,
         hindiMeaning: hindiMeaning,
         hindiTransliteration: hindiTransliteration,
         simpleExplanation: simpleExplanation,
         meaningsJson: meaningsJson,
         synonymsJson: synonymsJson,
         antonymsJson: antonymsJson,
         easierAlternativesJson: easierAlternativesJson,
         relatedWordsJson: relatedWordsJson,
         examplesJson: examplesJson,
         usageNote: usageNote,
         toneNote: toneNote,
         confusedWordsNote: confusedWordsNote,
         verificationStatus: verificationStatus,
         isSeedWord: isSeedWord,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [WordEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WordEntry copyWith({
    Object? id = _Undefined,
    String? word,
    String? displayWord,
    Object? ipa = _Undefined,
    Object? audioUrl = _Undefined,
    String? primaryPos,
    String? hindiMeaning,
    String? hindiTransliteration,
    String? simpleExplanation,
    String? meaningsJson,
    String? synonymsJson,
    String? antonymsJson,
    String? easierAlternativesJson,
    String? relatedWordsJson,
    String? examplesJson,
    String? usageNote,
    String? toneNote,
    String? confusedWordsNote,
    String? verificationStatus,
    bool? isSeedWord,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WordEntry(
      id: id is int? ? id : this.id,
      word: word ?? this.word,
      displayWord: displayWord ?? this.displayWord,
      ipa: ipa is String? ? ipa : this.ipa,
      audioUrl: audioUrl is String? ? audioUrl : this.audioUrl,
      primaryPos: primaryPos ?? this.primaryPos,
      hindiMeaning: hindiMeaning ?? this.hindiMeaning,
      hindiTransliteration: hindiTransliteration ?? this.hindiTransliteration,
      simpleExplanation: simpleExplanation ?? this.simpleExplanation,
      meaningsJson: meaningsJson ?? this.meaningsJson,
      synonymsJson: synonymsJson ?? this.synonymsJson,
      antonymsJson: antonymsJson ?? this.antonymsJson,
      easierAlternativesJson:
          easierAlternativesJson ?? this.easierAlternativesJson,
      relatedWordsJson: relatedWordsJson ?? this.relatedWordsJson,
      examplesJson: examplesJson ?? this.examplesJson,
      usageNote: usageNote ?? this.usageNote,
      toneNote: toneNote ?? this.toneNote,
      confusedWordsNote: confusedWordsNote ?? this.confusedWordsNote,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isSeedWord: isSeedWord ?? this.isSeedWord,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
