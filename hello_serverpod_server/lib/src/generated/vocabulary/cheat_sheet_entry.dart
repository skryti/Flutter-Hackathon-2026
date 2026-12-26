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
import 'package:hello_serverpod_server/src/generated/protocol.dart'
    as _ihk6okpt;
import 'package:serverpod/serverpod.dart' as _is;
import '../vocabulary/power_word_item.dart' as _ivum990e;

abstract class CheatSheetEntry
    implements _is.SerializableModel, _is.ProtocolSerialization {
  CheatSheetEntry._({
    required this.basicWord,
    required this.difficulty,
    required this.upgrades,
  });

  factory CheatSheetEntry({
    required String basicWord,
    required String difficulty,
    required List<_ivum990e.PowerWordItem> upgrades,
  }) = _CheatSheetEntryImpl;

  factory CheatSheetEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return CheatSheetEntry(
      basicWord: jsonSerialization['basicWord'] as String,
      difficulty: jsonSerialization['difficulty'] as String,
      upgrades: _ihk6okpt.Protocol().deserialize<List<_ivum990e.PowerWordItem>>(
        jsonSerialization['upgrades'],
      ),
    );
  }

  String basicWord;

  String difficulty;

  List<_ivum990e.PowerWordItem> upgrades;

  /// Returns a shallow copy of this [CheatSheetEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CheatSheetEntry copyWith({
    String? basicWord,
    String? difficulty,
    List<_ivum990e.PowerWordItem>? upgrades,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CheatSheetEntry',
      'basicWord': basicWord,
      'difficulty': difficulty,
      'upgrades': upgrades.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CheatSheetEntry',
      'basicWord': basicWord,
      'difficulty': difficulty,
      'upgrades': upgrades.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _CheatSheetEntryImpl extends CheatSheetEntry {
  _CheatSheetEntryImpl({
    required String basicWord,
    required String difficulty,
    required List<_ivum990e.PowerWordItem> upgrades,
  }) : super._(
         basicWord: basicWord,
         difficulty: difficulty,
         upgrades: upgrades,
       );

  /// Returns a shallow copy of this [CheatSheetEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CheatSheetEntry copyWith({
    String? basicWord,
    String? difficulty,
    List<_ivum990e.PowerWordItem>? upgrades,
  }) {
    return CheatSheetEntry(
      basicWord: basicWord ?? this.basicWord,
      difficulty: difficulty ?? this.difficulty,
      upgrades: upgrades ?? this.upgrades.map((e0) => e0.copyWith()).toList(),
    );
  }
}
