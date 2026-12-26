import 'package:serverpod/serverpod.dart';

import '../data/curated_discovery_seeds.dart';
import '../generated/protocol.dart';
import 'ai_enrichment_provider.dart';
import 'word_json_codec.dart';

/// Manages Game Lab "Upgrade Your Word" challenge seeding, selection, AI
/// generation, and deterministic quiz statistics computation.
class QuizGenerationService {
  QuizGenerationService({
    AiEnrichmentProvider? aiProvider,
  }) : _aiProvider = aiProvider ?? GeminiEnrichmentProvider();

  final AiEnrichmentProvider _aiProvider;

  static const Set<String> validDifficulties = {'easy', 'medium', 'advanced'};

  /// Validates and normalizes a quiz difficulty string.
  static String validateDifficulty(String rawDifficulty) {
    final normalized = rawDifficulty.trim().toLowerCase();
    if (!validDifficulties.contains(normalized)) {
      throw WordLookupException(
        code: 'invalid_input',
        message: 'Difficulty must be one of: easy, medium, advanced.',
        retryable: false,
      );
    }
    return normalized;
  }

  /// Idempotently seeds missing curated [UpgradeChallenge] items keyed by
  /// normalized `(basicWord, difficulty)`.
  Future<void> ensureCuratedBankSeeded(Session session) async {
    final existing = await UpgradeChallenge.db.find(session);
    final existingKeys = existing
        .map(
          (row) => _challengeKey(
            row.basicWord,
            row.difficulty,
          ),
        )
        .toSet();

    final now = DateTime.now().toUtc();
    final toInsert = <UpgradeChallenge>[];
    for (final seed in CuratedDiscoverySeeds.starterUpgradeChallenges) {
      final key = _challengeKey(seed.basicWord, seed.difficulty);
      if (existingKeys.add(key)) {
        toInsert.add(seed.copyWith(createdAt: now));
      }
    }

    if (toInsert.isNotEmpty) {
      await UpgradeChallenge.db.insert(session, toInsert);
    }
  }

  /// Returns the next unseen [UpgradeChallenge] for [difficulty].
  ///
  /// When fewer than 2 unseen challenges remain, attempts AI generation to
  /// replenish the bank. Falls back to any remaining unseen curated challenge if
  /// AI is unavailable, or throws a typed [WordLookupException] if no unseen
  /// challenge exists and AI fails.
  Future<UpgradeChallenge> getNextChallenge(
    Session session, {
    required String difficulty,
    UuidValue? authUserId,
    List<int> excludeChallengeIds = const [],
  }) async {
    final normalizedDifficulty = validateDifficulty(difficulty);

    await ensureCuratedBankSeeded(session);

    final excludedIds = <int>{...excludeChallengeIds};
    if (authUserId != null) {
      final attempts = await QuizAttempt.db.find(
        session,
        where: (t) => t.authUserId.equals(authUserId),
      );
      for (final attempt in attempts) {
        excludedIds.add(attempt.challengeId);
      }
    }

    final candidates = await UpgradeChallenge.db.find(
      session,
      where: (t) => t.difficulty.equals(normalizedDifficulty),
      orderBy: (t) => t.id,
    );

    final unseen = candidates
        .where((c) => c.id != null && !excludedIds.contains(c.id))
        .toList();

    if (unseen.length < 2) {
      final excludeBasicWords = candidates
          .map((c) => normalizeWordInput(c.basicWord))
          .toSet()
          .toList();

      try {
        return await generateAndStoreChallenge(
          session,
          difficulty: normalizedDifficulty,
          excludeBasicWords: excludeBasicWords,
        );
      } on WordLookupException {
        if (unseen.isNotEmpty) {
          return unseen.first;
        }
        rethrow;
      }
    }

    return unseen.first;
  }

  /// Explicitly generates a new challenge via [AiEnrichmentProvider] and persists
  /// it in PostgreSQL. Never fabricates a challenge when AI fails or key is absent.
  Future<UpgradeChallenge> generateAndStoreChallenge(
    Session session, {
    required String difficulty,
    List<String> excludeBasicWords = const [],
  }) async {
    final normalizedDifficulty = validateDifficulty(difficulty);

    final payload = await _aiProvider.generateUpgradeChallenge(
      session,
      difficulty: normalizedDifficulty,
      excludeBasicWords: excludeBasicWords,
    );

    final challenge = UpgradeChallenge(
      basicWord: normalizeWordInput(payload.basicWord),
      contextSentence: payload.contextSentence,
      optionsJson: encodeOptions(payload.options),
      correctOption: payload.correctOption,
      explanation: payload.explanation,
      difficulty: normalizedDifficulty,
      powerWordPackJson: encodePowerWordPack(payload.powerWordPack),
      createdAt: DateTime.now().toUtc(),
    );

    return UpgradeChallenge.db.insertRow(session, challenge);
  }

  /// Computes deterministic [QuizStats] from [attempts] ordered by
  /// `(attemptedAt ASC, id ASC)`.
  QuizStats computeQuizStats(List<QuizAttempt> attempts) {
    if (attempts.isEmpty) {
      return QuizStats(
        totalAttempts: 0,
        correctAttempts: 0,
        currentStreak: 0,
        bestStreak: 0,
        accuracyPercent: 0.0,
      );
    }

    final sorted = List<QuizAttempt>.from(attempts)
      ..sort((a, b) {
        final timeCmp = a.attemptedAt.compareTo(b.attemptedAt);
        if (timeCmp != 0) return timeCmp;
        return (a.id ?? 0).compareTo(b.id ?? 0);
      });

    var totalAttempts = 0;
    var correctAttempts = 0;
    var currentStreak = 0;
    var bestStreak = 0;

    for (final attempt in sorted) {
      totalAttempts++;
      if (attempt.isCorrect) {
        correctAttempts++;
        currentStreak++;
        if (currentStreak > bestStreak) {
          bestStreak = currentStreak;
        }
      } else {
        currentStreak = 0;
      }
    }

    final accuracyPercent = (correctAttempts / totalAttempts) * 100.0;

    return QuizStats(
      totalAttempts: totalAttempts,
      correctAttempts: correctAttempts,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      accuracyPercent: accuracyPercent,
    );
  }

  static String _challengeKey(String basicWord, String difficulty) {
    return '${normalizeWordInput(basicWord)}::${difficulty.trim().toLowerCase()}';
  }
}
