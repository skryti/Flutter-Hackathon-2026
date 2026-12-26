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

abstract class UpgradeChallenge
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UpgradeChallenge._({
    this.id,
    required this.basicWord,
    required this.contextSentence,
    required this.optionsJson,
    required this.correctOption,
    required this.explanation,
    required this.difficulty,
    required this.powerWordPackJson,
    required this.createdAt,
  });

  factory UpgradeChallenge({
    int? id,
    required String basicWord,
    required String contextSentence,
    required String optionsJson,
    required String correctOption,
    required String explanation,
    required String difficulty,
    required String powerWordPackJson,
    required DateTime createdAt,
  }) = _UpgradeChallengeImpl;

  factory UpgradeChallenge.fromJson(Map<String, dynamic> jsonSerialization) {
    return UpgradeChallenge(
      id: jsonSerialization['id'] as int?,
      basicWord: jsonSerialization['basicWord'] as String,
      contextSentence: jsonSerialization['contextSentence'] as String,
      optionsJson: jsonSerialization['optionsJson'] as String,
      correctOption: jsonSerialization['correctOption'] as String,
      explanation: jsonSerialization['explanation'] as String,
      difficulty: jsonSerialization['difficulty'] as String,
      powerWordPackJson: jsonSerialization['powerWordPackJson'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String basicWord;

  String contextSentence;

  String optionsJson;

  String correctOption;

  String explanation;

  String difficulty;

  String powerWordPackJson;

  DateTime createdAt;

  /// Returns a shallow copy of this [UpgradeChallenge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UpgradeChallenge copyWith({
    int? id,
    String? basicWord,
    String? contextSentence,
    String? optionsJson,
    String? correctOption,
    String? explanation,
    String? difficulty,
    String? powerWordPackJson,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UpgradeChallenge',
      if (id != null) 'id': id,
      'basicWord': basicWord,
      'contextSentence': contextSentence,
      'optionsJson': optionsJson,
      'correctOption': correctOption,
      'explanation': explanation,
      'difficulty': difficulty,
      'powerWordPackJson': powerWordPackJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UpgradeChallenge',
      if (id != null) 'id': id,
      'basicWord': basicWord,
      'contextSentence': contextSentence,
      'optionsJson': optionsJson,
      'correctOption': correctOption,
      'explanation': explanation,
      'difficulty': difficulty,
      'powerWordPackJson': powerWordPackJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UpgradeChallengeImpl extends UpgradeChallenge {
  _UpgradeChallengeImpl({
    int? id,
    required String basicWord,
    required String contextSentence,
    required String optionsJson,
    required String correctOption,
    required String explanation,
    required String difficulty,
    required String powerWordPackJson,
    required DateTime createdAt,
  }) : super._(
         id: id,
         basicWord: basicWord,
         contextSentence: contextSentence,
         optionsJson: optionsJson,
         correctOption: correctOption,
         explanation: explanation,
         difficulty: difficulty,
         powerWordPackJson: powerWordPackJson,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [UpgradeChallenge]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UpgradeChallenge copyWith({
    Object? id = _Undefined,
    String? basicWord,
    String? contextSentence,
    String? optionsJson,
    String? correctOption,
    String? explanation,
    String? difficulty,
    String? powerWordPackJson,
    DateTime? createdAt,
  }) {
    return UpgradeChallenge(
      id: id is int? ? id : this.id,
      basicWord: basicWord ?? this.basicWord,
      contextSentence: contextSentence ?? this.contextSentence,
      optionsJson: optionsJson ?? this.optionsJson,
      correctOption: correctOption ?? this.correctOption,
      explanation: explanation ?? this.explanation,
      difficulty: difficulty ?? this.difficulty,
      powerWordPackJson: powerWordPackJson ?? this.powerWordPackJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
