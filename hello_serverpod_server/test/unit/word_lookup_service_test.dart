import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:hello_serverpod_server/src/data/curated_discovery_seeds.dart';
import 'package:hello_serverpod_server/src/generated/protocol.dart';
import 'package:hello_serverpod_server/src/services/ai_enrichment_provider.dart';
import 'package:hello_serverpod_server/src/services/free_dictionary_client.dart';
import 'package:hello_serverpod_server/src/services/word_json_codec.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

class _FakeSession implements Session {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _validEnrichmentMap({
  String displayWord = 'Serendipity',
  String hindiMeaning = 'अप्रत्याशित सुखद संयोग',
  int synonymsCount = 4,
  int antonymsCount = 3,
  int easierCount = 2,
  int relatedCount = 4,
  int examplesCount = 3,
  bool includeRelationship = true,
}) {
  return <String, dynamic>{
    'validWord': true,
    'displayWord': displayWord,
    'primaryPos': 'noun',
    'ipa': '/ˌsɛr.ənˈdɪp.ə.ti/',
    'hindiMeaning': hindiMeaning,
    'hindiTransliteration': 'apratyaashit sukhad sanyog',
    'simpleExplanation':
        'Finding something good or valuable purely by happy chance.',
    'meanings': [
      {
        'partOfSpeech': 'noun',
        'definitions': [
          {
            'definition': 'The occurrence of finding pleasant things by luck.',
            'example': 'Meeting her on the train was pure serendipity.',
          },
        ],
      },
    ],
    'synonyms': List.generate(
      synonymsCount,
      (i) => {
        'word': 'synonym_$i',
        'meaning': 'Synonym meaning $i',
      },
    ),
    'antonyms': List.generate(
      antonymsCount,
      (i) => {
        'word': 'antonym_$i',
        'meaning': 'Antonym meaning $i',
      },
    ),
    'easierAlternatives': List.generate(
      easierCount,
      (i) => {
        'word': 'easy_$i',
        'meaning': 'Easier meaning $i',
      },
    ),
    'relatedWords': List.generate(
      relatedCount,
      (i) => {
        'word': 'related_$i',
        'meaning': 'Related meaning $i',
        if (includeRelationship) 'relationship': 'adjective form',
      },
    ),
    'examples': List.generate(
      examplesCount,
      (i) => 'Example sentence number $i using the word naturally.',
    ),
    'usageNote': 'Use for fortunate, pleasant surprises.',
    'toneNote': 'Warm and literary.',
    'confusedWordsNote': 'Differs from coincidence, which can be neutral.',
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

  group('validateWordInput', () {
    test('trims, lowercases, and collapses internal whitespace', () {
      expect(validateWordInput('  Serendipity  '), equals('serendipity'));
      expect(validateWordInput('  Ice   Cream  '), equals('ice cream'));
      expect(validateWordInput('\tWell-Known\n'), equals('well-known'));
      expect(validateWordInput("  Don't  "), equals("don't"));
      expect(validateWordInput('a' * 64), equals('a' * 64));
    });

    test('rejects empty and whitespace-only strings', () {
      for (final raw in ['', '   ', '\t\n  ']) {
        expect(
          () => validateWordInput(raw),
          throwsA(
            isA<WordLookupException>()
                .having((e) => e.code, 'code', 'invalid_input')
                .having((e) => e.retryable, 'retryable', isFalse),
          ),
        );
      }
    });

    test('rejects inputs longer than 64 characters', () {
      expect(
        () => validateWordInput('a' * 65),
        throwsA(
          isA<WordLookupException>()
              .having((e) => e.code, 'code', 'invalid_input')
              .having((e) => e.retryable, 'retryable', isFalse),
        ),
      );
    });

    test('rejects numbers, symbols, and invalid leading characters', () {
      for (final raw in [
        'hello123',
        '12345',
        'hello!',
        'word@home',
        '-dash',
        "'quote",
        'foo_bar',
      ]) {
        expect(
          () => validateWordInput(raw),
          throwsA(
            isA<WordLookupException>()
                .having((e) => e.code, 'code', 'invalid_input')
                .having((e) => e.retryable, 'retryable', isFalse),
          ),
        );
      }
    });
  });

  group('wordEntryToDetails', () {
    final now = DateTime.utc(2026, 2, 1, 12);
    final entry = WordEntry(
      id: 42,
      word: 'eloquent',
      displayWord: 'Eloquent',
      ipa: '/ˈɛl.ə.kwənt/',
      audioUrl: 'https://example.com/eloquent.mp3',
      primaryPos: 'adjective',
      hindiMeaning: 'प्रभावशाली वक्ता',
      hindiTransliteration: 'prabhavshaali vakta',
      simpleExplanation: 'Speaking clearly and persuasively.',
      meaningsJson: encodeMeanings([
        WordMeaningGroup(
          partOfSpeech: 'adjective',
          definitions: [
            WordMeaningItem(
              definition: 'Fluent and persuasive in speaking or writing.',
              example: 'She gave an eloquent speech.',
            ),
          ],
        ),
      ]),
      synonymsJson: encodeRelations([
        WordRelation(word: 'articulate', meaning: 'Speaking clearly'),
      ]),
      antonymsJson: encodeRelations([
        WordRelation(word: 'inarticulate', meaning: 'Unclear in speech'),
      ]),
      easierAlternativesJson: encodeRelations([
        WordRelation(word: 'clear', meaning: 'Easy to understand'),
      ]),
      relatedWordsJson: encodeRelations([
        WordRelation(
          word: 'eloquence',
          meaning: 'Persuasive speech',
          relationship: 'noun form',
        ),
      ]),
      examplesJson: encodeExamples([
        'His eloquent reply won over the skeptics.',
      ]),
      usageNote: 'Used for speakers and writing.',
      toneNote: 'Refined and complimentary.',
      confusedWordsNote: 'Unlike verbose, it implies conciseness and grace.',
      verificationStatus: 'dictionary_and_ai',
      isSeedWord: true,
      createdAt: now,
      updatedAt: now,
    );

    test('decodes JSON fields and reflects unsaved cache miss state', () {
      final details = wordEntryToDetails(entry, cacheHit: false);

      expect(details.entry.word, equals('eloquent'));
      expect(details.cacheHit, isFalse);
      expect(details.isSaved, isFalse);
      expect(details.savedWordId, isNull);
      expect(details.savedNote, isNull);
      expect(details.savedAt, isNull);

      expect(details.meanings, hasLength(1));
      expect(details.meanings.first.partOfSpeech, equals('adjective'));
      expect(
        details.meanings.first.definitions.first.definition,
        equals('Fluent and persuasive in speaking or writing.'),
      );
      expect(
        details.meanings.first.definitions.first.example,
        equals('She gave an eloquent speech.'),
      );
      expect(details.synonyms.single.word, equals('articulate'));
      expect(details.antonyms.single.word, equals('inarticulate'));
      expect(details.easierAlternatives.single.word, equals('clear'));
      expect(details.relatedWords.single.word, equals('eloquence'));
      expect(details.relatedWords.single.relationship, equals('noun form'));
      expect(
        details.examples,
        equals(['His eloquent reply won over the skeptics.']),
      );
    });

    test('reflects cacheHit true and SavedWord metadata when provided', () {
      final savedAt = DateTime.utc(2026, 2, 2, 8, 30);
      final savedWord = SavedWord(
        id: 99,
        authUserId: UuidValue.fromString(
          '00000000-0000-4000-8000-000000000001',
        ),
        wordEntryId: 42,
        note: 'Great for presentations',
        source: 'explore',
        savedAt: savedAt,
        updatedAt: savedAt,
      );

      final details = wordEntryToDetails(
        entry,
        savedWord: savedWord,
        cacheHit: true,
      );

      expect(details.cacheHit, isTrue);
      expect(details.isSaved, isTrue);
      expect(details.savedWordId, equals(99));
      expect(details.savedNote, equals('Great for presentations'));
      expect(details.savedAt, equals(savedAt));
    });
  });

  group('HttpFreeDictionaryClient', () {
    test(
      'parses valid Dictionary API JSON and upgrades audio to https',
      () async {
        final payload = jsonEncode([
          {
            'word': 'Serendipity',
            'phonetic': '',
            'phonetics': [
              {
                'text': '/ˌsɛr.ənˈdɪp.ə.ti/',
                'audio':
                    '//ssl.gstatic.com/dictionary/static/sounds/serendipity.mp3',
              },
              {
                'text': '/sɛrənˈdɪpɪti/',
                'audio': 'http://example.com/fallback.mp3',
              },
            ],
            'meanings': [
              {
                'partOfSpeech': 'Noun',
                'definitions': [
                  {
                    'definition':
                        'The occurrence of finding pleasant things by chance.',
                    'example': 'Meeting here was pure serendipity.',
                  },
                  {
                    'definition':
                        'The occurrence of finding pleasant things by chance.',
                    'example': 'Duplicate should be ignored.',
                  },
                ],
              },
            ],
          },
        ]);

        final client = HttpFreeDictionaryClient(
          client: MockClient((request) async {
            expect(
              request.url.toString(),
              equals(
                'https://api.dictionaryapi.dev/api/v2/entries/en/serendipity',
              ),
            );
            return http.Response(
              payload,
              200,
              headers: const {
                'content-type': 'application/json; charset=utf-8',
              },
            );
          }),
        );

        final result = await client.lookup('serendipity');
        expect(result, isNotNull);
        expect(result!.word, equals('serendipity'));
        expect(result.ipa, equals('/ˌsɛr.ənˈdɪp.ə.ti/'));
        expect(
          result.audioUrl,
          equals(
            'https://ssl.gstatic.com/dictionary/static/sounds/serendipity.mp3',
          ),
        );
        expect(result.meanings, hasLength(1));
        expect(result.meanings.first.partOfSpeech, equals('noun'));
        expect(result.meanings.first.definitions, hasLength(1));
        expect(
          result.meanings.first.definitions.first.example,
          equals('Meeting here was pure serendipity.'),
        );
      },
    );

    test('upgrades http:// audio URL to https://', () async {
      final payload = jsonEncode([
        {
          'word': 'test',
          'phonetics': [
            {'text': '/tɛst/', 'audio': 'http://audio.example.com/test.mp3'},
          ],
          'meanings': [
            {
              'partOfSpeech': 'noun',
              'definitions': [
                {'definition': 'A procedure to evaluate quality.'},
              ],
            },
          ],
        },
      ]);

      final client = HttpFreeDictionaryClient(
        client: MockClient(
          (_) async => http.Response(
            payload,
            200,
            headers: const {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      );

      final result = await client.lookup('test');
      expect(result, isNotNull);
      expect(result!.audioUrl, equals('https://audio.example.com/test.mp3'));
    });

    test('returns null on 404, 500, and malformed JSON', () async {
      final notFoundClient = HttpFreeDictionaryClient(
        client: MockClient(
          (_) async => http.Response('{"title":"No Definitions Found"}', 404),
        ),
      );
      expect(await notFoundClient.lookup('unknownword'), isNull);

      final serverErrorClient = HttpFreeDictionaryClient(
        client: MockClient(
          (_) async => http.Response('Internal Server Error', 500),
        ),
      );
      expect(await serverErrorClient.lookup('serendipity'), isNull);

      final malformedClient = HttpFreeDictionaryClient(
        client: MockClient((_) async => http.Response('{not valid json', 200)),
      );
      expect(await malformedClient.lookup('serendipity'), isNull);

      final emptyListClient = HttpFreeDictionaryClient(
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      expect(await emptyListClient.lookup('serendipity'), isNull);
    });

    test(
      'returns null on client exceptions, socket errors, and timeouts',
      () async {
        final clientExClient = HttpFreeDictionaryClient(
          client: MockClient(
            (_) async => throw http.ClientException('Network down'),
          ),
        );
        expect(await clientExClient.lookup('serendipity'), isNull);

        final socketExClient = HttpFreeDictionaryClient(
          client: MockClient(
            (_) async => throw const SocketException('No route'),
          ),
        );
        expect(await socketExClient.lookup('serendipity'), isNull);

        final timeoutClient = HttpFreeDictionaryClient(
          timeout: const Duration(milliseconds: 20),
          client: MockClient((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 100));
            return http.Response('[]', 200);
          }),
        );
        expect(await timeoutClient.lookup('serendipity'), isNull);
      },
    );
  });

  group('GeminiEnrichmentProvider', () {
    test(
      'stripMarkdownCodeFences strips json fences, plain fences, and leaves plain JSON',
      () {
        const jsonBody = '{"displayWord": "Calm"}';
        expect(
          GeminiEnrichmentProvider.stripMarkdownCodeFences(
            '```json\n$jsonBody\n```',
          ),
          equals(jsonBody),
        );
        expect(
          GeminiEnrichmentProvider.stripMarkdownCodeFences(
            '```\r\n$jsonBody\r\n```',
          ),
          equals(jsonBody),
        );
        expect(
          GeminiEnrichmentProvider.stripMarkdownCodeFences('  $jsonBody  '),
          equals(jsonBody),
        );
      },
    );

    test('parseAndValidateWordEnrichment accepts valid payload and bounds', () {
      final raw = jsonEncode(
        _validEnrichmentMap(
          synonymsCount: 6,
          antonymsCount: 5,
          easierCount: 5,
          relatedCount: 6,
          examplesCount: 4,
        ),
      );

      final parsed = GeminiEnrichmentProvider.parseAndValidateWordEnrichment(
        '```json\n$raw\n```',
        'serendipity',
      );

      expect(parsed.displayWord, equals('Serendipity'));
      expect(parsed.primaryPos, equals('noun'));
      expect(parsed.hindiMeaning, equals('अप्रत्याशित सुखद संयोग'));
      expect(parsed.synonyms, hasLength(6));
      expect(parsed.antonyms, hasLength(5));
      expect(parsed.easierAlternatives, hasLength(5));
      expect(parsed.relatedWords, hasLength(6));
      expect(parsed.examples, hasLength(4));
    });

    test(
      'parseAndValidateWordEnrichment throws word_not_found when validWord is false',
      () {
        final raw = jsonEncode({
          'validWord': false,
          'reason': '"zxqvv" is not a recognized English word.',
        });

        expect(
          () => GeminiEnrichmentProvider.parseAndValidateWordEnrichment(
            raw,
            'zxqvv',
          ),
          throwsA(
            isA<WordLookupException>()
                .having((e) => e.code, 'code', 'word_not_found')
                .having((e) => e.retryable, 'retryable', isFalse),
          ),
        );
      },
    );

    test(
      'parseAndValidateWordEnrichment enforces Devanagari Hindi and <= 80 char limit',
      () {
        final nonDevanagari = jsonEncode(
          _validEnrichmentMap(hindiMeaning: 'happy coincidence'),
        );
        expect(
          () => GeminiEnrichmentProvider.parseAndValidateWordEnrichment(
            nonDevanagari,
            'serendipity',
          ),
          throwsA(
            isA<WordLookupException>()
                .having((e) => e.code, 'code', 'malformed_ai_response')
                .having((e) => e.retryable, 'retryable', isTrue),
          ),
        );

        final longHindi = jsonEncode(
          _validEnrichmentMap(hindiMeaning: 'अ' * 81),
        );
        expect(
          () => GeminiEnrichmentProvider.parseAndValidateWordEnrichment(
            longHindi,
            'serendipity',
          ),
          throwsA(
            isA<WordLookupException>().having(
              (e) => e.code,
              'code',
              'malformed_ai_response',
            ),
          ),
        );
      },
    );

    test(
      'parseAndValidateWordEnrichment enforces exact list bounds and required fields',
      () {
        final invalidCases = <Map<String, dynamic>>[
          _validEnrichmentMap(synonymsCount: 3),
          _validEnrichmentMap(synonymsCount: 7),
          _validEnrichmentMap(antonymsCount: 2),
          _validEnrichmentMap(antonymsCount: 6),
          _validEnrichmentMap(easierCount: 1),
          _validEnrichmentMap(easierCount: 6),
          _validEnrichmentMap(relatedCount: 3),
          _validEnrichmentMap(relatedCount: 7),
          _validEnrichmentMap(relatedCount: 4, includeRelationship: false),
          _validEnrichmentMap(examplesCount: 2),
          _validEnrichmentMap(examplesCount: 5),
          _validEnrichmentMap()..['usageNote'] = '   ',
          _validEnrichmentMap()..['meanings'] = <dynamic>[],
        ];

        for (final invalidMap in invalidCases) {
          expect(
            () => GeminiEnrichmentProvider.parseAndValidateWordEnrichment(
              jsonEncode(invalidMap),
              'serendipity',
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
      'enrichWord throws missing_api_key when key is empty or placeholder',
      () async {
        for (final key in [
          '',
          '   ',
          '<YOUR_KEY>',
          'REPLACE_WITH_GEMINI_KEY',
        ]) {
          final provider = GeminiEnrichmentProvider(
            client: MockClient(
              (_) async => throw StateError('Should not call HTTP'),
            ),
            apiKeyResolver: (_) => key,
          );

          await expectLater(
            () =>
                provider.enrichWord(fakeSession, normalizedWord: 'serendipity'),
            throwsA(
              isA<WordLookupException>()
                  .having((e) => e.code, 'code', 'missing_api_key')
                  .having((e) => e.retryable, 'retryable', isFalse),
            ),
          );
        }
      },
    );

    test(
      'enrichWord recovers on single retry when first response is malformed JSON',
      () async {
        var callCount = 0;
        String? secondPrompt;
        final validJson = jsonEncode(_validEnrichmentMap());

        final provider = GeminiEnrichmentProvider(
          apiKeyResolver: (_) => 'test-gemini-key',
          client: MockClient((request) async {
            callCount++;
            final requestMap = jsonDecode(request.body) as Map<String, dynamic>;
            final promptText =
                (((requestMap['contents'] as List).first as Map)['parts']
                            as List)
                        .first['text']
                    as String;

            if (callCount == 1) {
              return http.Response(
                _geminiSuccessEnvelope('{"displayWord": "Broken",'),
                200,
                headers: const {
                  'content-type': 'application/json; charset=utf-8',
                },
              );
            }

            secondPrompt = promptText;
            return http.Response(
              _geminiSuccessEnvelope(validJson),
              200,
              headers: const {
                'content-type': 'application/json; charset=utf-8',
              },
            );
          }),
        );

        final result = await provider.enrichWord(
          fakeSession,
          normalizedWord: 'serendipity',
        );

        expect(callCount, equals(2));
        expect(secondPrompt, contains('failed validation'));
        expect(result.displayWord, equals('Serendipity'));
        expect(result.hindiMeaning, equals('अप्रत्याशित सुखद संयोग'));
      },
    );

    test(
      'enrichWord throws malformed_ai_response when both attempts fail',
      () async {
        var callCount = 0;
        final provider = GeminiEnrichmentProvider(
          apiKeyResolver: (_) => 'test-gemini-key',
          client: MockClient((_) async {
            callCount++;
            return http.Response(
              _geminiSuccessEnvelope('{"displayWord": "Incomplete"}'),
              200,
              headers: const {
                'content-type': 'application/json; charset=utf-8',
              },
            );
          }),
        );

        await expectLater(
          () => provider.enrichWord(fakeSession, normalizedWord: 'serendipity'),
          throwsA(
            isA<WordLookupException>()
                .having((e) => e.code, 'code', 'malformed_ai_response')
                .having((e) => e.retryable, 'retryable', isTrue),
          ),
        );
        expect(callCount, equals(2));
      },
    );

    test(
      'enrichWord does not retry when first response marks validWord false',
      () async {
        var callCount = 0;
        final provider = GeminiEnrichmentProvider(
          apiKeyResolver: (_) => 'test-gemini-key',
          client: MockClient((_) async {
            callCount++;
            return http.Response(
              _geminiSuccessEnvelope(
                jsonEncode({'validWord': false, 'reason': 'Gibberish input.'}),
              ),
              200,
              headers: const {
                'content-type': 'application/json; charset=utf-8',
              },
            );
          }),
        );

        await expectLater(
          () => provider.enrichWord(fakeSession, normalizedWord: 'asdfqwer'),
          throwsA(
            isA<WordLookupException>().having(
              (e) => e.code,
              'code',
              'word_not_found',
            ),
          ),
        );
        expect(callCount, equals(1));
      },
    );
  });

  group('CuratedDiscoverySeeds', () {
    final devanagariPattern = RegExp(r'[\u0900-\u097F]');

    test('contains >= 100 unique lowercase valid English words', () {
      const words = CuratedDiscoverySeeds.words;
      expect(words.length, greaterThanOrEqualTo(100));
      expect(words.toSet().length, equals(words.length));
      for (final word in words) {
        expect(word, equals(word.trim().toLowerCase()));
        expect(validateWordInput(word), equals(word));
      }
    });

    test(
      'contains 5 complete starter WordEntry records with concise Devanagari Hindi',
      () {
        final starters = CuratedDiscoverySeeds.starterWordEntries;
        expect(starters, hasLength(5));

        for (final entry in starters) {
          expect(CuratedDiscoverySeeds.words, contains(entry.word));
          expect(entry.isSeedWord, isTrue);
          expect(devanagariPattern.hasMatch(entry.hindiMeaning), isTrue);
          expect(entry.hindiMeaning.length, lessThanOrEqualTo(80));
          expect(entry.hindiTransliteration.trim(), isNotEmpty);
          expect(entry.hindiTransliteration.length, lessThanOrEqualTo(80));

          final details = wordEntryToDetails(entry);
          expect(details.meanings, isNotEmpty);
          expect(details.synonyms.length, inInclusiveRange(4, 6));
          expect(details.antonyms.length, inInclusiveRange(3, 5));
          expect(details.easierAlternatives.length, inInclusiveRange(2, 5));
          expect(details.relatedWords.length, inInclusiveRange(4, 6));
          expect(details.examples.length, inInclusiveRange(3, 4));
        }
      },
    );

    test(
      'contains >= 15 curated UpgradeChallenge items across easy, medium, advanced',
      () {
        final challenges = CuratedDiscoverySeeds.starterUpgradeChallenges;
        expect(challenges.length, greaterThanOrEqualTo(15));

        final countByDifficulty = <String, int>{};
        for (final challenge in challenges) {
          countByDifficulty[challenge.difficulty] =
              (countByDifficulty[challenge.difficulty] ?? 0) + 1;

          final options = decodeOptions(challenge.optionsJson);
          expect(options, hasLength(4));
          expect(options.toSet(), hasLength(4));
          expect(options, contains(challenge.correctOption));
          expect(challenge.explanation.trim(), isNotEmpty);

          final pack = decodePowerWordPack(challenge.powerWordPackJson);
          expect(pack.length, inInclusiveRange(3, 5));
          for (final item in pack) {
            expect(item.word.trim(), isNotEmpty);
            expect(item.shortMeaning.trim(), isNotEmpty);
            expect(devanagariPattern.hasMatch(item.hindiMeaning), isTrue);
            expect(item.hindiMeaning.length, lessThanOrEqualTo(80));
            expect(item.hindiTransliteration.trim(), isNotEmpty);
            expect(item.hindiTransliteration.length, lessThanOrEqualTo(80));
          }
        }

        expect(countByDifficulty['easy'], greaterThanOrEqualTo(5));
        expect(countByDifficulty['medium'], greaterThanOrEqualTo(5));
        expect(countByDifficulty['advanced'], greaterThanOrEqualTo(5));
      },
    );
  });
}
