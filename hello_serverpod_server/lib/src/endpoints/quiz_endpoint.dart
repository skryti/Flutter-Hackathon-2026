import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/quiz_generation_service.dart';
import '../services/word_json_codec.dart';

/// Game Lab "Upgrade Your Word" quiz and cheat sheet endpoints.
class QuizEndpoint extends Endpoint {
  QuizEndpoint({this.quizService});

  /// Optional test override used by integration tests via `withServerpod`.
  static QuizGenerationService? testQuizServiceOverride;

  final QuizGenerationService? quizService;

  QuizGenerationService get _resolvedQuizService =>
      quizService ?? testQuizServiceOverride ?? QuizGenerationService();

  UuidValue _requireAuthUserId(Session session) {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw WordLookupException(
        code: 'forbidden',
        message: 'Authentication required.',
        retryable: false,
      );
    }
    return UuidValue.fromString(authInfo.userIdentifier);
  }

  /// Returns the next unseen upgrade challenge for [difficulty].
  Future<UpgradeChallengeView> getNextChallenge(
    Session session,
    String difficulty, {
    List<int> excludeChallengeIds = const [],
  }) async {
    final authInfo = session.authenticated;
    final authUserId = authInfo != null
        ? UuidValue.fromString(authInfo.userIdentifier)
        : null;

    final challenge = await _resolvedQuizService.getNextChallenge(
      session,
      difficulty: difficulty,
      authUserId: authUserId,
      excludeChallengeIds: excludeChallengeIds,
    );

    return upgradeChallengeToView(challenge);
  }

  /// Evaluates [selectedOption] against the stored [UpgradeChallenge].
  ///
  /// Persists [QuizAttempt] and returns updated [QuizStats] when signed in;
  /// returns `stats: null` for guest sessions.
  Future<QuizSubmissionResult> submitAnswer(
    Session session,
    int challengeId,
    String selectedOption,
  ) async {
    final challenge = await UpgradeChallenge.db.findById(session, challengeId);
    if (challenge == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Upgrade challenge not found.',
        retryable: false,
      );
    }

    final trimmedSelection = selectedOption.trim();
    if (trimmedSelection.isEmpty) {
      throw WordLookupException(
        code: 'invalid_input',
        message: 'Please choose an answer option.',
        retryable: false,
      );
    }

    final isCorrect =
        trimmedSelection.toLowerCase() ==
        challenge.correctOption.trim().toLowerCase();

    QuizStats? stats;
    final authInfo = session.authenticated;
    if (authInfo != null) {
      final authUserId = UuidValue.fromString(authInfo.userIdentifier);
      await QuizAttempt.db.insertRow(
        session,
        QuizAttempt(
          authUserId: authUserId,
          challengeId: challengeId,
          selectedOption: trimmedSelection,
          isCorrect: isCorrect,
          attemptedAt: DateTime.now().toUtc(),
        ),
      );

      final attempts = await QuizAttempt.db.find(
        session,
        where: (t) => t.authUserId.equals(authUserId),
        orderByList: (t) => [t.attemptedAt.asc(), t.id.asc()],
      );
      stats = _resolvedQuizService.computeQuizStats(attempts);
    }

    return QuizSubmissionResult(
      isCorrect: isCorrect,
      correctOption: challenge.correctOption,
      explanation: challenge.explanation,
      powerWordPack: decodePowerWordPack(challenge.powerWordPackJson),
      stats: stats,
    );
  }

  /// Returns persisted quiz statistics for the authenticated caller.
  Future<QuizStats> getQuizStats(Session session) async {
    final authUserId = _requireAuthUserId(session);
    final attempts = await QuizAttempt.db.find(
      session,
      where: (t) => t.authUserId.equals(authUserId),
      orderByList: (t) => [t.attemptedAt.asc(), t.id.asc()],
    );
    return _resolvedQuizService.computeQuizStats(attempts);
  }

  /// Returns the structured Upgrade Cheat Sheet entries, optionally filtered by
  /// [difficulty].
  Future<List<CheatSheetEntry>> getUpgradeCheatSheet(
    Session session, {
    String? difficulty,
  }) async {
    await _resolvedQuizService.ensureCuratedBankSeeded(session);

    String? normalizedDifficulty;
    final trimmedDifficulty = difficulty?.trim();
    if (trimmedDifficulty != null && trimmedDifficulty.isNotEmpty) {
      normalizedDifficulty = QuizGenerationService.validateDifficulty(
        trimmedDifficulty,
      );
    }

    final challenges = await UpgradeChallenge.db.find(
      session,
      where: normalizedDifficulty != null
          ? (t) => t.difficulty.equals(normalizedDifficulty!)
          : null,
      orderBy: (t) => t.id,
    );

    return challenges
        .map(
          (c) => CheatSheetEntry(
            basicWord: c.basicWord,
            difficulty: c.difficulty,
            upgrades: decodePowerWordPack(c.powerWordPackJson),
          ),
        )
        .toList();
  }
}
