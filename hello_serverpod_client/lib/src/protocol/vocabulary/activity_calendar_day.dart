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
import '../vocabulary/calendar_saved_word.dart' as _ikg2df37;

abstract class ActivityCalendarDay
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ActivityCalendarDay._({
    required this.dateKey,
    required this.savedCount,
    required this.searchedCount,
    required this.discoveryCount,
    required this.gameCount,
    required this.totalCount,
    required this.savedWords,
  });

  factory ActivityCalendarDay({
    required String dateKey,
    required int savedCount,
    required int searchedCount,
    required int discoveryCount,
    required int gameCount,
    required int totalCount,
    required List<_ikg2df37.CalendarSavedWord> savedWords,
  }) = _ActivityCalendarDayImpl;

  factory ActivityCalendarDay.fromJson(Map<String, dynamic> jsonSerialization) {
    return ActivityCalendarDay(
      dateKey: jsonSerialization['dateKey'] as String,
      savedCount: jsonSerialization['savedCount'] as int,
      searchedCount: jsonSerialization['searchedCount'] as int,
      discoveryCount: jsonSerialization['discoveryCount'] as int,
      gameCount: jsonSerialization['gameCount'] as int,
      totalCount: jsonSerialization['totalCount'] as int,
      savedWords: _irfvbxxn.Protocol()
          .deserialize<List<_ikg2df37.CalendarSavedWord>>(
            jsonSerialization['savedWords'],
          ),
    );
  }

  String dateKey;

  int savedCount;

  int searchedCount;

  int discoveryCount;

  int gameCount;

  int totalCount;

  List<_ikg2df37.CalendarSavedWord> savedWords;

  /// Returns a shallow copy of this [ActivityCalendarDay]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ActivityCalendarDay copyWith({
    String? dateKey,
    int? savedCount,
    int? searchedCount,
    int? discoveryCount,
    int? gameCount,
    int? totalCount,
    List<_ikg2df37.CalendarSavedWord>? savedWords,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ActivityCalendarDay',
      'dateKey': dateKey,
      'savedCount': savedCount,
      'searchedCount': searchedCount,
      'discoveryCount': discoveryCount,
      'gameCount': gameCount,
      'totalCount': totalCount,
      'savedWords': savedWords.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ActivityCalendarDay',
      'dateKey': dateKey,
      'savedCount': savedCount,
      'searchedCount': searchedCount,
      'discoveryCount': discoveryCount,
      'gameCount': gameCount,
      'totalCount': totalCount,
      'savedWords': savedWords.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ActivityCalendarDayImpl extends ActivityCalendarDay {
  _ActivityCalendarDayImpl({
    required String dateKey,
    required int savedCount,
    required int searchedCount,
    required int discoveryCount,
    required int gameCount,
    required int totalCount,
    required List<_ikg2df37.CalendarSavedWord> savedWords,
  }) : super._(
         dateKey: dateKey,
         savedCount: savedCount,
         searchedCount: searchedCount,
         discoveryCount: discoveryCount,
         gameCount: gameCount,
         totalCount: totalCount,
         savedWords: savedWords,
       );

  /// Returns a shallow copy of this [ActivityCalendarDay]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ActivityCalendarDay copyWith({
    String? dateKey,
    int? savedCount,
    int? searchedCount,
    int? discoveryCount,
    int? gameCount,
    int? totalCount,
    List<_ikg2df37.CalendarSavedWord>? savedWords,
  }) {
    return ActivityCalendarDay(
      dateKey: dateKey ?? this.dateKey,
      savedCount: savedCount ?? this.savedCount,
      searchedCount: searchedCount ?? this.searchedCount,
      discoveryCount: discoveryCount ?? this.discoveryCount,
      gameCount: gameCount ?? this.gameCount,
      totalCount: totalCount ?? this.totalCount,
      savedWords:
          savedWords ?? this.savedWords.map((e0) => e0.copyWith()).toList(),
    );
  }
}
