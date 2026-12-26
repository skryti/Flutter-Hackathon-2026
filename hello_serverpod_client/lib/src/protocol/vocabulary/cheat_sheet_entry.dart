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

abstract class CheatSheetEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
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
      upgrades: _irfvbxxn.Protocol().deserialize<List<_ivum990e.PowerWordItem>>(
        jsonSerialization['upgrades'],
      ),
    );
  }

  String basicWord;

  String difficulty;

  List<_ivum990e.PowerWordItem> upgrades;

  /// Returns a shallow copy of this [CheatSheetEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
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
    return _isc.SerializationManager.encode(this);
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
  @_isc.useResult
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
