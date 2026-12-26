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

abstract class QuizStats
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  QuizStats._({
    required this.totalAttempts,
    required this.correctAttempts,
    required this.currentStreak,
    required this.bestStreak,
    required this.accuracyPercent,
  });

  factory QuizStats({
    required int totalAttempts,
    required int correctAttempts,
    required int currentStreak,
    required int bestStreak,
    required double accuracyPercent,
  }) = _QuizStatsImpl;

  factory QuizStats.fromJson(Map<String, dynamic> jsonSerialization) {
    return QuizStats(
      totalAttempts: jsonSerialization['totalAttempts'] as int,
      correctAttempts: jsonSerialization['correctAttempts'] as int,
      currentStreak: jsonSerialization['currentStreak'] as int,
      bestStreak: jsonSerialization['bestStreak'] as int,
      accuracyPercent: (jsonSerialization['accuracyPercent'] as num).toDouble(),
    );
  }

  int totalAttempts;

  int correctAttempts;

  int currentStreak;

  int bestStreak;

  double accuracyPercent;

  /// Returns a shallow copy of this [QuizStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  QuizStats copyWith({
    int? totalAttempts,
    int? correctAttempts,
    int? currentStreak,
    int? bestStreak,
    double? accuracyPercent,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'QuizStats',
      'totalAttempts': totalAttempts,
      'correctAttempts': correctAttempts,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'accuracyPercent': accuracyPercent,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'QuizStats',
      'totalAttempts': totalAttempts,
      'correctAttempts': correctAttempts,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'accuracyPercent': accuracyPercent,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _QuizStatsImpl extends QuizStats {
  _QuizStatsImpl({
    required int totalAttempts,
    required int correctAttempts,
    required int currentStreak,
    required int bestStreak,
    required double accuracyPercent,
  }) : super._(
         totalAttempts: totalAttempts,
         correctAttempts: correctAttempts,
         currentStreak: currentStreak,
         bestStreak: bestStreak,
         accuracyPercent: accuracyPercent,
       );

  /// Returns a shallow copy of this [QuizStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  QuizStats copyWith({
    int? totalAttempts,
    int? correctAttempts,
    int? currentStreak,
    int? bestStreak,
    double? accuracyPercent,
  }) {
    return QuizStats(
      totalAttempts: totalAttempts ?? this.totalAttempts,
      correctAttempts: correctAttempts ?? this.correctAttempts,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      accuracyPercent: accuracyPercent ?? this.accuracyPercent,
    );
  }
}
