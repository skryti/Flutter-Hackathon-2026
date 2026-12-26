import 'dart:convert';

import 'package:hello_serverpod_server/src/generated/protocol.dart';
import 'package:hello_serverpod_server/src/services/ai_enrichment_provider.dart';
import 'package:hello_serverpod_server/src/services/quiz_generation_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

class _FakeSession implements Session {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _validChallengeMap({
  String difficulty = 'medium',
  List<String>? options,
  String correctOption = 'lucid',
  String explanation = '"Lucid" conveys crystal-clear explanation.',
  int packCount = 3,
  String hindiMeaning = 'सुस्पष्ट',
}) {
  return <String, dynamic>{
    'basicWord': 'clear',
    'contextSentence': 'Her ___ explanation made the complex rule intuitive.',
    'options': options ?? ['lucid', 'cryptic', 'vague', 'muddled'],
    'correctOption': correctOption,
    'explanation': explanation,
    'difficulty': difficulty,
    'powerWordPack': List.generate(
      packCount,
      (i) => {
        'word': i == 0 ? 'lucid' : 'power_$i',
        'shortMeaning': 'Clear and easy to understand ($i)',
        'hindiMeaning': hindiMeaning,
        'hindiTransliteration': 'suspasht',
      },
    ),
  };
}

String _geminiSuccessEnvelope(String text) {
  return jsonEncode({
    'candidates': [
      {
        'content': {
          'parts': [
            {'text': text},
          ],
        },
      },
    ],
  });
}

void main() {
  final fakeSession = _FakeSession();
  final testUserId = UuidValue.fromString(
    '00000000-0000-4000-8000-000000000001',
  );

  QuizAttempt makeAttempt({
    required int id,
    required bool isCorrect,
    required DateTime attemptedAt,
  }) {
    return QuizAttempt(
      id: id,
      authUserId: testUserId,
      challengeId: 1,
      selectedOption: isCorrect ? 'lucid' : 'vague',
      isCorrect: isCorrect,
      attemptedAt: attemptedAt,
    );
  }

  group('QuizGenerationService.validateDifficulty', () {
    test('accepts easy, medium, and advanced with trimming and any case', () {
      expect(QuizGenerationService.validateDifficulty('easy'), equals('easy'));
      expect(
        QuizGenerationService.validateDifficulty('  EASY  '),
        equals('easy'),
      );
      expect(
        QuizGenerationService.validateDifficulty('Medium'),
        equals('medium'),
      );
      expect(
        QuizGenerationService.validateDifficulty('\tADVANCED\n'),
        equals('advanced'),
      );
    });

    test('rejects invalid difficulty strings with invalid_input', () {
      for (final raw in ['', '   ', 'hard', 'beginner', 'expert', '1']) {
        expect(
          () => QuizGenerationService.validateDifficulty(raw),
          throwsA(
            isA<WordLookupException>()
                .having((e) => e.code, 'code', 'invalid_input')
                .having((e) => e.retryable, 'retryable', isFalse),
          ),
        );
      }
    });
  });

  group('GeminiEnrichmentProvider.parseAndValidateUpgradeChallenge', () {
    test(
      'parses valid challenge with 4 options, explanation, and 3-5 PowerWordItems',
      () {
        final raw3 = jsonEncode(_validChallengeMap(packCount: 3));
        final parsed3 =
            GeminiEnrichmentProvider.parseAndValidateUpgradeChallenge(
              '```json\n$raw3\n```',
              'medium',
            );

        expect(parsed3.basicWord, equals('clear'));
        expect(
          parsed3.options,
          equals(['lucid', 'cryptic', 'vague', 'muddled']),
        );
        expect(parsed3.correctOption, equals('lucid'));
        expect(parsed3.explanation, isNotEmpty);
        expect(parsed3.difficulty, equals('medium'));
        expect(parsed3.powerWordPack, hasLength(3));
        expect(parsed3.powerWordPack.first.hindiMeaning, equals('सुस्पष्ट'));

        final raw5 = jsonEncode(
          _validChallengeMap(packCount: 5, difficulty: 'advanced'),
        );
        final parsed5 =
            GeminiEnrichmentProvider.parseAndValidateUpgradeChallenge(
              raw5,
              'advanced',
            );
        expect(parsed5.powerWordPack, hasLength(5));
        expect(parsed5.difficulty, equals('advanced'));
      },
    );

    test(
      'rejects invalid options count, duplicates, or missing correctOption',
      () {
        final invalidCases = <Map<String, dynamic>>[
          _validChallengeMap(options: ['lucid', 'cryptic', 'vague']),
          _validChallengeMap(
            options: ['lucid', 'cryptic', 'vague', 'muddled', 'extra'],
          ),
          _validChallengeMap(options: ['lucid', 'Lucid', 'vague', 'muddled']),
          _validChallengeMap(
            options: ['clearer', 'cryptic', 'vague', 'muddled'],
            correctOption: 'lucid',
          ),
        ];

        for (final map in invalidCases) {
          expect(
            () => GeminiEnrichmentProvider.parseAndValidateUpgradeChallenge(
              jsonEncode(map),
              'medium',
            ),
            throwsA(
              isA<WordLookupException>()
                  .having((e) => e.code, 'code', 'malformed_ai_response')
                  .having((e) => e.retryable, 'retryable', isTrue),
            ),
          );
        }
      },
    );

    test(
      'rejects empty explanation, mismatched difficulty, and invalid powerWordPack',
      () {
        final invalidCases = <Map<String, dynamic>>[
          _validChallengeMap(explanation: '   '),
          _validChallengeMap(difficulty: 'easy'),
          _validChallengeMap(packCount: 2),
          _validChallengeMap(packCount: 6),
          _validChallengeMap(hindiMeaning: 'clear meaning'),
          _validChallengeMap(hindiMeaning: 'अ' * 81),
        ];

        for (final map in invalidCases) {
          expect(
            () => GeminiEnrichmentProvider.parseAndValidateUpgradeChallenge(
              jsonEncode(map),
              'medium',
            ),
            throwsA(
              isA<WordLookupException>()
                  .having((e) => e.code, 'code', 'malformed_ai_response')
                  .having((e) => e.retryable, 'retryable', isTrue),
            ),
          );
        }
      },
    );

    test(
      'generateUpgradeChallenge rejects invalid difficulty and supports 1-retry recovery',
      () async {
        final invalidDifficultyProvider = GeminiEnrichmentProvider(
          apiKeyResolver: (_) => 'test-key',
          client: MockClient(
            (_) async => throw StateError('Should not call HTTP'),
          ),
        );

        await expectLater(
          () => invalidDifficultyProvider.generateUpgradeChallenge(
            fakeSession,
            difficulty: 'impossible',
            excludeBasicWords: const [],
          ),
          throwsA(
            isA<WordLookupException>()
                .having((e) => e.code, 'code', 'invalid_input')
                .having((e) => e.retryable, 'retryable', isFalse),
          ),
        );

        var attempts = 0;
        final retryProvider = GeminiEnrichmentProvider(
          apiKeyResolver: (_) => 'test-key',
          client: MockClient((_) async {
            attempts++;
            if (attempts == 1) {
              return http.Response(
                _geminiSuccessEnvelope(
                  jsonEncode(_validChallengeMap(packCount: 1)),
                ),
                200,
                headers: const {
                  'content-type': 'application/json; charset=utf-8',
                },
              );
            }
            return http.Response(
              _geminiSuccessEnvelope(
                jsonEncode(
                  _validChallengeMap(difficulty: 'easy', packCount: 3),
                ),
              ),
              200,
              headers: const {
                'content-type': 'application/json; charset=utf-8',
              },
            );
          }),
        );

        final generated = await retryProvider.generateUpgradeChallenge(
          fakeSession,
          difficulty: '  EASY ',
          excludeBasicWords: const ['happy'],
        );
        expect(attempts, equals(2));
        expect(generated.difficulty, equals('easy'));
        expect(generated.powerWordPack, hasLength(3));
      },
    );
  });

  group('QuizGenerationService.computeQuizStats', () {
    final service = QuizGenerationService();

    test('returns zeroed stats for empty attempts', () {
      final stats = service.computeQuizStats(const []);

      expect(stats.totalAttempts, equals(0));
      expect(stats.correctAttempts, equals(0));
      expect(stats.currentStreak, equals(0));
      expect(stats.bestStreak, equals(0));
      expect(stats.accuracyPercent, equals(0.0));
    });

    test(
      'computes currentStreak, bestStreak, and accuracyPercent for mixed sequences',
      () {
        final t0 = DateTime.utc(2026, 2, 1, 10);
        final attempts = [
          makeAttempt(id: 1, isCorrect: true, attemptedAt: t0),
          makeAttempt(
            id: 2,
            isCorrect: true,
            attemptedAt: t0.add(const Duration(minutes: 1)),
          ),
          makeAttempt(
            id: 3,
            isCorrect: false,
            attemptedAt: t0.add(const Duration(minutes: 2)),
          ),
          makeAttempt(
            id: 4,
            isCorrect: true,
            attemptedAt: t0.add(const Duration(minutes: 3)),
          ),
          makeAttempt(
            id: 5,
            isCorrect: true,
            attemptedAt: t0.add(const Duration(minutes: 4)),
          ),
          makeAttempt(
            id: 6,
            isCorrect: true,
            attemptedAt: t0.add(const Duration(minutes: 5)),
          ),
          makeAttempt(
            id: 7,
            isCorrect: false,
            attemptedAt: t0.add(const Duration(minutes: 6)),
          ),
          makeAttempt(
            id: 8,
            isCorrect: true,
            attemptedAt: t0.add(const Duration(minutes: 7)),
          ),
        ];

        final stats = service.computeQuizStats(attempts);

        expect(stats.totalAttempts, equals(8));
        expect(stats.correctAttempts, equals(6));
        expect(stats.bestStreak, equals(3));
        expect(stats.currentStreak, equals(1));
        expect(stats.accuracyPercent, closeTo(75.0, 0.0001));
      },
    );

    test(
      'uses deterministic (attemptedAt ASC, id ASC) ordering and tie-breaking',
      () {
        final sameTime = DateTime.utc(2026, 2, 1, 12);
        final earlierTime = DateTime.utc(2026, 2, 1, 11);

        // Chronological order after sorting by (attemptedAt ASC, id ASC):
        // id=10 (earlierTime, true)  -> streak 1, best 1
        // id=1  (sameTime, true)     -> streak 2, best 2
        // id=2  (sameTime, false)    -> streak 0, best 2
        // id=3  (sameTime, true)     -> streak 1, best 2
        final unsortedAttempts = [
          makeAttempt(id: 3, isCorrect: true, attemptedAt: sameTime),
          makeAttempt(id: 2, isCorrect: false, attemptedAt: sameTime),
          makeAttempt(id: 10, isCorrect: true, attemptedAt: earlierTime),
          makeAttempt(id: 1, isCorrect: true, attemptedAt: sameTime),
        ];

        final stats = service.computeQuizStats(unsortedAttempts);

        expect(stats.totalAttempts, equals(4));
        expect(stats.correctAttempts, equals(3));
        expect(stats.bestStreak, equals(2));
        expect(stats.currentStreak, equals(1));
        expect(stats.accuracyPercent, closeTo(75.0, 0.0001));

        // Flipping id tie-break at sameTime: id=1 false, id=2 true, id=3 true
        // -> currentStreak becomes 2 instead of 1.
        final flippedTieBreak = [
          makeAttempt(id: 3, isCorrect: true, attemptedAt: sameTime),
          makeAttempt(id: 1, isCorrect: false, attemptedAt: sameTime),
          makeAttempt(id: 10, isCorrect: true, attemptedAt: earlierTime),
          makeAttempt(id: 2, isCorrect: true, attemptedAt: sameTime),
        ];

        final flippedStats = service.computeQuizStats(flippedTieBreak);
        expect(flippedStats.bestStreak, equals(2));
        expect(flippedStats.currentStreak, equals(2));
      },
    );

    test('handles all-correct and all-incorrect sequences', () {
      final t0 = DateTime.utc(2026, 2, 1, 14);
      final allCorrect = [
        makeAttempt(id: 1, isCorrect: true, attemptedAt: t0),
        makeAttempt(
          id: 2,
          isCorrect: true,
          attemptedAt: t0.add(const Duration(seconds: 10)),
        ),
        makeAttempt(
          id: 3,
          isCorrect: true,
          attemptedAt: t0.add(const Duration(seconds: 20)),
        ),
      ];
      final correctStats = service.computeQuizStats(allCorrect);
      expect(correctStats.totalAttempts, equals(3));
      expect(correctStats.correctAttempts, equals(3));
      expect(correctStats.currentStreak, equals(3));
      expect(correctStats.bestStreak, equals(3));
      expect(correctStats.accuracyPercent, equals(100.0));

      final allWrong = [
        makeAttempt(id: 1, isCorrect: false, attemptedAt: t0),
        makeAttempt(
          id: 2,
          isCorrect: false,
          attemptedAt: t0.add(const Duration(seconds: 10)),
        ),
      ];
      final wrongStats = service.computeQuizStats(allWrong);
      expect(wrongStats.totalAttempts, equals(2));
      expect(wrongStats.correctAttempts, equals(0));
      expect(wrongStats.currentStreak, equals(0));
      expect(wrongStats.bestStreak, equals(0));
      expect(wrongStats.accuracyPercent, equals(0.0));
    });
  });
}
