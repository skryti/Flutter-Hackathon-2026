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

abstract class QuizAttempt
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  QuizAttempt._({
    this.id,
    required this.authUserId,
    required this.challengeId,
    required this.selectedOption,
    required this.isCorrect,
    required this.attemptedAt,
  });

  factory QuizAttempt({
    int? id,
    required _isc.UuidValue authUserId,
    required int challengeId,
    required String selectedOption,
    required bool isCorrect,
    required DateTime attemptedAt,
  }) = _QuizAttemptImpl;

  factory QuizAttempt.fromJson(Map<String, dynamic> jsonSerialization) {
    return QuizAttempt(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      challengeId: jsonSerialization['challengeId'] as int,
      selectedOption: jsonSerialization['selectedOption'] as String,
      isCorrect: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isCorrect'],
      ),
      attemptedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['attemptedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue authUserId;

  int challengeId;

  String selectedOption;

  bool isCorrect;

  DateTime attemptedAt;

  /// Returns a shallow copy of this [QuizAttempt]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  QuizAttempt copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    int? challengeId,
    String? selectedOption,
    bool? isCorrect,
    DateTime? attemptedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'QuizAttempt',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'challengeId': challengeId,
      'selectedOption': selectedOption,
      'isCorrect': isCorrect,
      'attemptedAt': attemptedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'QuizAttempt',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'challengeId': challengeId,
      'selectedOption': selectedOption,
      'isCorrect': isCorrect,
      'attemptedAt': attemptedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _QuizAttemptImpl extends QuizAttempt {
  _QuizAttemptImpl({
    int? id,
    required _isc.UuidValue authUserId,
    required int challengeId,
    required String selectedOption,
    required bool isCorrect,
    required DateTime attemptedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         challengeId: challengeId,
         selectedOption: selectedOption,
         isCorrect: isCorrect,
         attemptedAt: attemptedAt,
       );

  /// Returns a shallow copy of this [QuizAttempt]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  QuizAttempt copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    int? challengeId,
    String? selectedOption,
    bool? isCorrect,
    DateTime? attemptedAt,
  }) {
    return QuizAttempt(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      challengeId: challengeId ?? this.challengeId,
      selectedOption: selectedOption ?? this.selectedOption,
      isCorrect: isCorrect ?? this.isCorrect,
      attemptedAt: attemptedAt ?? this.attemptedAt,
    );
  }
}
