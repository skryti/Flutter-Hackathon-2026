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
import '../vocabulary/power_word_item.dart' as _ivum990e;

abstract class UpgradeChallengeView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UpgradeChallengeView._({
    required this.id,
    required this.basicWord,
    required this.contextSentence,
    required this.options,
    required this.difficulty,
    required this.powerWordPack,
  });

  factory UpgradeChallengeView({
    required int id,
    required String basicWord,
    required String contextSentence,
    required List<String> options,
    required String difficulty,
    required List<_ivum990e.PowerWordItem> powerWordPack,
  }) = _UpgradeChallengeViewImpl;

  factory UpgradeChallengeView.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return UpgradeChallengeView(
      id: jsonSerialization['id'] as int,
      basicWord: jsonSerialization['basicWord'] as String,
      contextSentence: jsonSerialization['contextSentence'] as String,
      options: _irfvbxxn.Protocol().deserialize<List<String>>(
        jsonSerialization['options'],
      ),
      difficulty: jsonSerialization['difficulty'] as String,
      powerWordPack: _irfvbxxn.Protocol()
          .deserialize<List<_ivum990e.PowerWordItem>>(
            jsonSerialization['powerWordPack'],
          ),
    );
  }

  int id;

  String basicWord;

  String contextSentence;

  List<String> options;

  String difficulty;

  List<_ivum990e.PowerWordItem> powerWordPack;

  /// Returns a shallow copy of this [UpgradeChallengeView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UpgradeChallengeView copyWith({
    int? id,
    String? basicWord,
    String? contextSentence,
    List<String>? options,
    String? difficulty,
    List<_ivum990e.PowerWordItem>? powerWordPack,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UpgradeChallengeView',
      'id': id,
      'basicWord': basicWord,
      'contextSentence': contextSentence,
      'options': options.toJson(),
      'difficulty': difficulty,
      'powerWordPack': powerWordPack.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UpgradeChallengeView',
      'id': id,
      'basicWord': basicWord,
      'contextSentence': contextSentence,
      'options': options.toJson(),
      'difficulty': difficulty,
      'powerWordPack': powerWordPack.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UpgradeChallengeViewImpl extends UpgradeChallengeView {
  _UpgradeChallengeViewImpl({
    required int id,
    required String basicWord,
    required String contextSentence,
    required List<String> options,
    required String difficulty,
    required List<_ivum990e.PowerWordItem> powerWordPack,
  }) : super._(
         id: id,
         basicWord: basicWord,
         contextSentence: contextSentence,
         options: options,
         difficulty: difficulty,
         powerWordPack: powerWordPack,
       );

  /// Returns a shallow copy of this [UpgradeChallengeView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UpgradeChallengeView copyWith({
    int? id,
    String? basicWord,
    String? contextSentence,
    List<String>? options,
    String? difficulty,
    List<_ivum990e.PowerWordItem>? powerWordPack,
  }) {
    return UpgradeChallengeView(
      id: id ?? this.id,
      basicWord: basicWord ?? this.basicWord,
      contextSentence: contextSentence ?? this.contextSentence,
      options: options ?? this.options.map((e0) => e0).toList(),
      difficulty: difficulty ?? this.difficulty,
      powerWordPack:
          powerWordPack ??
          this.powerWordPack.map((e0) => e0.copyWith()).toList(),
    );
  }
}
