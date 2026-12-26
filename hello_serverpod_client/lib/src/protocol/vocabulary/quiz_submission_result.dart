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
import '../vocabulary/quiz_stats.dart' as _ijk92uvh;

abstract class QuizSubmissionResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  QuizSubmissionResult._({
    required this.isCorrect,
    required this.correctOption,
    required this.explanation,
    required this.powerWordPack,
    this.stats,
  });

  factory QuizSubmissionResult({
    required bool isCorrect,
    required String correctOption,
    required String explanation,
    required List<_ivum990e.PowerWordItem> powerWordPack,
    _ijk92uvh.QuizStats? stats,
  }) = _QuizSubmissionResultImpl;

  factory QuizSubmissionResult.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return QuizSubmissionResult(
      isCorrect: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isCorrect'],
      ),
      correctOption: jsonSerialization['correctOption'] as String,
      explanation: jsonSerialization['explanation'] as String,
      powerWordPack: _irfvbxxn.Protocol()
          .deserialize<List<_ivum990e.PowerWordItem>>(
            jsonSerialization['powerWordPack'],
          ),
      stats: jsonSerialization['stats'] == null
          ? null
          : _irfvbxxn.Protocol().deserialize<_ijk92uvh.QuizStats>(
              jsonSerialization['stats'],
            ),
    );
  }

  bool isCorrect;

  String correctOption;

  String explanation;

  List<_ivum990e.PowerWordItem> powerWordPack;

  _ijk92uvh.QuizStats? stats;

  /// Returns a shallow copy of this [QuizSubmissionResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  QuizSubmissionResult copyWith({
    bool? isCorrect,
    String? correctOption,
    String? explanation,
    List<_ivum990e.PowerWordItem>? powerWordPack,
    _ijk92uvh.QuizStats? stats = const _UndefinedQuizSubmissionResult$stats(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'QuizSubmissionResult',
      'isCorrect': isCorrect,
      'correctOption': correctOption,
      'explanation': explanation,
      'powerWordPack': powerWordPack.toJson(valueToJson: (v) => v.toJson()),
      if (stats != null) 'stats': stats?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'QuizSubmissionResult',
      'isCorrect': isCorrect,
      'correctOption': correctOption,
      'explanation': explanation,
      'powerWordPack': powerWordPack.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      if (stats != null) 'stats': stats?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedQuizSubmissionResult$stats extends _isc.UndefinedSentinel
    implements _ijk92uvh.QuizStats {
  const _UndefinedQuizSubmissionResult$stats();
}

class _QuizSubmissionResultImpl extends QuizSubmissionResult {
  _QuizSubmissionResultImpl({
    required bool isCorrect,
    required String correctOption,
    required String explanation,
    required List<_ivum990e.PowerWordItem> powerWordPack,
    _ijk92uvh.QuizStats? stats,
  }) : super._(
         isCorrect: isCorrect,
         correctOption: correctOption,
         explanation: explanation,
         powerWordPack: powerWordPack,
         stats: stats,
       );

  /// Returns a shallow copy of this [QuizSubmissionResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  QuizSubmissionResult copyWith({
    bool? isCorrect,
    String? correctOption,
    String? explanation,
    List<_ivum990e.PowerWordItem>? powerWordPack,
    _ijk92uvh.QuizStats? stats = const _UndefinedQuizSubmissionResult$stats(),
  }) {
    return QuizSubmissionResult(
      isCorrect: isCorrect ?? this.isCorrect,
      correctOption: correctOption ?? this.correctOption,
      explanation: explanation ?? this.explanation,
      powerWordPack:
          powerWordPack ??
          this.powerWordPack.map((e0) => e0.copyWith()).toList(),
      stats: stats is _isc.UndefinedSentinel ? this.stats?.copyWith() : stats,
    );
  }
}
