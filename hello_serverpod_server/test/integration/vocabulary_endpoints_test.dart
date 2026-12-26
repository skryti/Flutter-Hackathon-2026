@Tags(['integration'])
library;

import 'package:hello_serverpod_server/src/data/curated_discovery_seeds.dart';
import 'package:hello_serverpod_server/src/endpoints/collection_endpoint.dart';
import 'package:hello_serverpod_server/src/endpoints/discovery_endpoint.dart';
import 'package:hello_serverpod_server/src/endpoints/quiz_endpoint.dart';
import 'package:hello_serverpod_server/src/endpoints/word_endpoint.dart';
import 'package:hello_serverpod_server/src/generated/protocol.dart';
import 'package:hello_serverpod_server/src/services/ai_enrichment_provider.dart';
import 'package:hello_serverpod_server/src/services/free_dictionary_client.dart';
import 'package:hello_serverpod_server/src/services/quiz_generation_service.dart';
import 'package:hello_serverpod_server/src/services/word_json_codec.dart';
import 'package:hello_serverpod_server/src/services/word_lookup_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

class _FakeDictionaryClient implements FreeDictionaryClient {
  int lookupCount = 0;
  final List<String> requestedWords = [];
  final Set<String> missWords = {'perspicacious', 'missingword'};
  final Map<String, String> posByWord = {};

  @override
  Future<DictionaryLookupResult?> lookup(String normalizedWord) async {
    lookupCount++;
    requestedWords.add(normalizedWord);
    if (missWords.contains(normalizedWord)) {
      return null;
    }

    final pos = posByWord[normalizedWord] ?? 'adjective';
    return DictionaryLookupResult(
      word: normalizedWord,
      ipa: '/test.$normalizedWord/',
      audioUrl: 'https://audio.example.com/$normalizedWord.mp3',
      meanings: [
        WordMeaningGroup(
          partOfSpeech: pos,
          definitions: [
            WordMeaningItem(
              definition: 'Dictionary definition for $normalizedWord.',
              example: 'Dictionary example using $normalizedWord.',
            ),
          ],
        ),
      ],
    );
  }
}

class _FakeAiEnrichmentProvider implements AiEnrichmentProvider {
  int enrichCalls = 0;
  int generateChallengeCalls = 0;
  int suggestDiscoveryCalls = 0;

  final Map<String, String> posByWord = {};
  final Map<String, String> explanationByWord = {};

  WordLookupException? enrichException;
  WordLookupException? challengeException;
  WordLookupException? discoveryException;
  String discoverySuggestion = 'luminance';

  @override
  Future<AiWordEnrichment> enrichWord(
    Session session, {
    required String normalizedWord,
    DictionaryLookupResult? dictionaryHint,
  }) async {
    enrichCalls++;
    if (enrichException != null) {
      throw enrichException!;
    }

    final pos = posByWord[normalizedWord] ?? 'adjective';
    final display = normalizedWord.isEmpty
        ? normalizedWord
        : '${normalizedWord[0].toUpperCase()}${normalizedWord.substring(1)}';

    return AiWordEnrichment(
      displayWord: display,
      primaryPos: pos,
      ipa: dictionaryHint?.ipa ?? '/ai.$normalizedWord/',
      hindiMeaning: 'सटीक उदाहरण अर्थ',
      hindiTransliteration: 'sateek udaaharan arth',
      simpleExplanation:
          explanationByWord[normalizedWord] ??
          'Clear learner-friendly explanation for $normalizedWord.',
      meanings: dictionaryHint?.meanings.isNotEmpty == true
          ? dictionaryHint!.meanings
          : [
              WordMeaningGroup(
                partOfSpeech: pos,
                definitions: [
                  WordMeaningItem(
                    definition: 'AI definition for $normalizedWord.',
                    example: 'AI example sentence with $normalizedWord.',
                  ),
                ],
              ),
            ],
      synonyms: List.generate(
        4,
        (i) => WordRelation(
          word: '${normalizedWord}_syn_$i',
          meaning: 'Synonym meaning $i',
        ),
      ),
      antonyms: List.generate(
        3,
        (i) => WordRelation(
          word: '${normalizedWord}_ant_$i',
          meaning: 'Antonym meaning $i',
        ),
      ),
      easierAlternatives: List.generate(
        2,
        (i) => WordRelation(
          word: '${normalizedWord}_easy_$i',
          meaning: 'Easier alternative $i',
        ),
      ),
      relatedWords: List.generate(
        4,
        (i) => WordRelation(
          word: '${normalizedWord}_rel_$i',
          meaning: 'Related meaning $i',
          relationship: 'related form',
        ),
      ),
      examples: [
        'First example featuring $normalizedWord.',
        'Second example featuring $normalizedWord.',
        'Third example featuring $normalizedWord.',
      ],
      usageNote: 'Use $normalizedWord thoughtfully in context.',
      toneNote: 'Expressive and articulate register.',
      confusedWordsNote: 'Distinct from simpler everyday alternatives.',
    );
  }

  @override
  Future<AiUpgradeChallengePayload> generateUpgradeChallenge(
    Session session, {
    required String difficulty,
    required List<String> excludeBasicWords,
  }) async {
    generateChallengeCalls++;
    if (challengeException != null) {
      throw challengeException!;
    }

    return AiUpgradeChallengePayload(
      basicWord: 'bright',
      contextSentence:
          'Her ___ ideas transformed the quiet discussion into a breakthrough.',
      options: const ['incandescent', 'dim', 'sluggish', 'mundane'],
      correctOption: 'incandescent',
      explanation:
          '"Incandescent" conveys brilliant, radiant intellect far beyond "bright".',
      difficulty: difficulty,
      powerWordPack: [
        PowerWordItem(
          word: 'incandescent',
          shortMeaning: 'Brilliant and strikingly radiant',
          hindiMeaning: 'अत्यंत तेजस्वी',
          hindiTransliteration: 'atyant tejasvi',
        ),
        PowerWordItem(
          word: 'luminous',
          shortMeaning: 'Glowing clearly with insight',
          hindiMeaning: 'प्रकाशमान',
          hindiTransliteration: 'prakaashmaan',
        ),
        PowerWordItem(
          word: 'resplendent',
          shortMeaning: 'Impressively dazzling and vivid',
          hindiMeaning: 'दीप्तिमान',
          hindiTransliteration: 'deeptimaan',
        ),
      ],
    );
  }

  @override
  Future<String> suggestDiscoveryWord(
    Session session, {
    required List<String> excludeWords,
  }) async {
    suggestDiscoveryCalls++;
    if (discoveryException != null) {
      throw discoveryException!;
    }
    return discoverySuggestion;
  }
}

WordEntry _buildSeedWordEntry(String word) {
  final now = DateTime.utc(2026, 1, 1);
  return WordEntry(
    word: word,
    displayWord: '${word[0].toUpperCase()}${word.substring(1)}',
    ipa: '/$word/',
    audioUrl: null,
    primaryPos: 'noun',
    hindiMeaning: 'प्रारंभिक शब्द अर्थ',
    hindiTransliteration: 'praarambhik shabd arth',
    simpleExplanation: 'Seeded explanation for $word.',
    meaningsJson: encodeMeanings([
      WordMeaningGroup(
        partOfSpeech: 'noun',
        definitions: [
          WordMeaningItem(
            definition: 'Seeded definition for $word.',
            example: 'Seeded example using $word.',
          ),
        ],
      ),
    ]),
    synonymsJson: encodeRelations([
      WordRelation(word: '${word}_s1', meaning: 'Synonym 1'),
      WordRelation(word: '${word}_s2', meaning: 'Synonym 2'),
      WordRelation(word: '${word}_s3', meaning: 'Synonym 3'),
      WordRelation(word: '${word}_s4', meaning: 'Synonym 4'),
    ]),
    antonymsJson: encodeRelations([
      WordRelation(word: '${word}_a1', meaning: 'Antonym 1'),
      WordRelation(word: '${word}_a2', meaning: 'Antonym 2'),
      WordRelation(word: '${word}_a3', meaning: 'Antonym 3'),
    ]),
    easierAlternativesJson: encodeRelations([
      WordRelation(word: '${word}_e1', meaning: 'Easier 1'),
      WordRelation(word: '${word}_e2', meaning: 'Easier 2'),
    ]),
    relatedWordsJson: encodeRelations([
      WordRelation(
        word: '${word}_r1',
        meaning: 'Related 1',
        relationship: 'related form',
      ),
      WordRelation(
        word: '${word}_r2',
        meaning: 'Related 2',
        relationship: 'related form',
      ),
      WordRelation(
        word: '${word}_r3',
        meaning: 'Related 3',
        relationship: 'related form',
      ),
      WordRelation(
        word: '${word}_r4',
        meaning: 'Related 4',
        relationship: 'related form',
      ),
    ]),
    examplesJson: encodeExamples([
      'First example sentence for $word.',
      'Second example sentence for $word.',
      'Third example sentence for $word.',
    ]),
    usageNote: 'Usage note for $word.',
    toneNote: 'Tone note for $word.',
    confusedWordsNote: 'Confused words note for $word.',
    verificationStatus: 'dictionary_and_ai',
    isSeedWord: true,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  withServerpod('Given Wordkeep endpoints', (sessionBuilder, endpoints) {
    final guest = sessionBuilder;
    final userA = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        '11111111-1111-4111-8111-111111111111',
        {},
      ),
    );
    final userB = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        '22222222-2222-4222-8222-222222222222',
        {},
      ),
    );

    late _FakeDictionaryClient fakeDict;
    late _FakeAiEnrichmentProvider fakeAi;

    setUp(() {
      fakeDict = _FakeDictionaryClient();
      fakeAi = _FakeAiEnrichmentProvider();
      final lookupService = WordLookupService(
        dictionaryClient: fakeDict,
        aiProvider: fakeAi,
      );
      final quizService = QuizGenerationService(aiProvider: fakeAi);

      WordEndpoint.testLookupServiceOverride = lookupService;
      CollectionEndpoint.testLookupServiceOverride = lookupService;
      DiscoveryEndpoint.testLookupServiceOverride = lookupService;
      DiscoveryEndpoint.testAiProviderOverride = fakeAi;
      QuizEndpoint.testQuizServiceOverride = quizService;
    });

    tearDown(() {
      WordEndpoint.testLookupServiceOverride = null;
      CollectionEndpoint.testLookupServiceOverride = null;
      DiscoveryEndpoint.testLookupServiceOverride = null;
      DiscoveryEndpoint.testAiProviderOverride = null;
      QuizEndpoint.testQuizServiceOverride = null;
    });

    Future<T> withDbSession<T>(Future<T> Function(Session session) body) async {
      final session = sessionBuilder.build();
      try {
        return await body(session);
      } finally {
        await session.close();
      }
    }

    final unauthenticatedMatcher = anyOf(
      isA<ServerpodUnauthenticatedException>(),
      isA<WordLookupException>().having((e) => e.code, 'code', 'forbidden'),
    );

    group('1. Caching, Normalization & Lookup Modes', () {
      test(
        'normalizes word, caches in PostgreSQL, and handles dictionary_and_ai, ai_only, and AI failures',
        () async {
          final first = await endpoints.word.searchWord(
            guest,
            '  Ebullient  ',
            recordHistory: true,
          );
          expect(first.entry.word, equals('ebullient'));
          expect(first.entry.displayWord, equals('Ebullient'));
          expect(first.cacheHit, isFalse);
          expect(first.entry.verificationStatus, equals('dictionary_and_ai'));
          expect(first.entry.ipa, equals('/test.ebullient/'));
          expect(
            first.entry.audioUrl,
            equals('https://audio.example.com/ebullient.mp3'),
          );
          expect(first.isSaved, isFalse);
          expect(fakeDict.lookupCount, equals(1));
          expect(fakeAi.enrichCalls, equals(1));

          final repeat = await endpoints.word.searchWord(
            userA,
            'EBULLIENT',
            recordHistory: true,
          );
          expect(repeat.entry.id, equals(first.entry.id));
          expect(repeat.entry.word, equals('ebullient'));
          expect(repeat.cacheHit, isTrue);
          expect(fakeDict.lookupCount, equals(1));
          expect(fakeAi.enrichCalls, equals(1));

          // ai_only fallback when Free Dictionary returns null
          final aiOnly = await endpoints.word.searchWord(
            guest,
            'perspicacious',
            recordHistory: true,
          );
          expect(aiOnly.entry.word, equals('perspicacious'));
          expect(aiOnly.entry.verificationStatus, equals('ai_only'));
          expect(aiOnly.entry.audioUrl, isNull);
          expect(aiOnly.cacheHit, isFalse);

          // missing_api_key failure never caches fake data
          fakeAi.enrichException = WordLookupException(
            code: 'missing_api_key',
            message: 'Gemini API key is missing.',
            retryable: false,
          );
          await expectLater(
            () => endpoints.word.searchWord(
              guest,
              'quixotic',
              recordHistory: true,
            ),
            throwsA(
              isA<WordLookupException>()
                  .having((e) => e.code, 'code', 'missing_api_key')
                  .having((e) => e.retryable, 'retryable', isFalse),
            ),
          );

          // malformed_ai_response failure never caches fake data
          fakeAi.enrichException = WordLookupException(
            code: 'malformed_ai_response',
            message: 'AI returned invalid JSON.',
            retryable: true,
          );
          await expectLater(
            () => endpoints.word.searchWord(
              guest,
              'quixotic',
              recordHistory: true,
            ),
            throwsA(
              isA<WordLookupException>()
                  .having((e) => e.code, 'code', 'malformed_ai_response')
                  .having((e) => e.retryable, 'retryable', isTrue),
            ),
          );

          final cachedQuixotic = await withDbSession(
            (session) => WordEntry.db.findFirstRow(
              session,
              where: (t) => t.word.equals('quixotic'),
            ),
          );
          expect(cachedQuixotic, isNull);

          // invalid_input rejection
          await expectLater(
            () => endpoints.word.searchWord(
              guest,
              '   ',
              recordHistory: true,
            ),
            throwsA(
              isA<WordLookupException>().having(
                (e) => e.code,
                'code',
                'invalid_input',
              ),
            ),
          );
        },
      );
    });

    group('2. Guest vs Signed-In SearchHistory', () {
      test(
        'guest never writes SearchHistory; signed-in writes only when recordHistory is true',
        () async {
          await endpoints.word.searchWord(
            guest,
            'ebullient',
            recordHistory: true,
          );
          final afterGuest = await withDbSession(
            (session) => SearchHistory.db.find(session),
          );
          expect(afterGuest, isEmpty);

          await endpoints.word.searchWord(
            userA,
            'ebullient',
            recordHistory: false,
          );
          final afterNoRecord = await endpoints.collection.getSearchHistory(
            userA,
            limit: 30,
          );
          expect(afterNoRecord, isEmpty);

          await endpoints.word.searchWord(
            userA,
            '  Ebullient ',
            recordHistory: true,
          );
          final afterRecord = await endpoints.collection.getSearchHistory(
            userA,
            limit: 30,
          );
          expect(afterRecord, hasLength(1));
          expect(afterRecord.single.queryWord, equals('ebullient'));
          expect(afterRecord.single.wordEntry.word, equals('ebullient'));
          expect(afterRecord.single.isSaved, isFalse);
        },
      );
    });

    group('3. Word of the Day', () {
      test(
        'returns seeded starter word offline without Gemini key and tracks saved state',
        () async {
          fakeAi.enrichException = WordLookupException(
            code: 'missing_api_key',
            message: 'No Gemini key configured.',
            retryable: false,
          );

          final wotdGuest = await endpoints.word.getWordOfTheDay(guest);
          expect(wotdGuest, isNotNull);
          expect(wotdGuest!.entry.id, isNotNull);
          expect(wotdGuest.cacheHit, isTrue);
          expect(wotdGuest.isSaved, isFalse);
          expect(wotdGuest.meanings, isNotEmpty);
          expect(wotdGuest.synonyms.length, inInclusiveRange(4, 6));
          expect(wotdGuest.examples.length, inInclusiveRange(3, 4));
          expect(
            RegExp(r'[\u0900-\u097F]').hasMatch(wotdGuest.entry.hindiMeaning),
            isTrue,
          );

          await endpoints.collection.saveWord(
            userA,
            wotdGuest.entry.id!,
            source: 'explore',
          );
          final wotdUserA = await endpoints.word.getWordOfTheDay(userA);
          expect(wotdUserA, isNotNull);
          expect(wotdUserA!.entry.id, equals(wotdGuest.entry.id));
          expect(wotdUserA.isSaved, isTrue);
        },
      );
    });

    group('4. Authentication Enforcement', () {
      test(
        'blocks unauthenticated callers on protected collection, discovery, quiz, and book endpoints',
        () async {
          final seeded = await endpoints.word.searchWord(
            guest,
            'ebullient',
            recordHistory: true,
          );
          final entryId = seeded.entry.id!;

          await expectLater(
            () => endpoints.collection.saveWord(
              guest,
              entryId,
              source: 'explore',
            ),
            throwsA(unauthenticatedMatcher),
          );
          await expectLater(
            () => endpoints.collection.getSavedWords(
              guest,
              sortBy: 'newest',
              limit: 20,
              offset: 0,
            ),
            throwsA(unauthenticatedMatcher),
          );
          await expectLater(
            () => endpoints.collection.getSearchHistory(guest, limit: 30),
            throwsA(unauthenticatedMatcher),
          );
          await expectLater(
            () => endpoints.collection.clearSearchHistory(guest),
            throwsA(unauthenticatedMatcher),
          );
          await expectLater(
            () => endpoints.discovery.setDiscoveryAction(
              guest,
              entryId,
              'saved',
            ),
            throwsA(unauthenticatedMatcher),
          );
          await expectLater(
            () => endpoints.discovery.getDiscoveryHistory(guest, limit: 30),
            throwsA(unauthenticatedMatcher),
          );
          await expectLater(
            () => endpoints.quiz.getQuizStats(guest),
            throwsA(unauthenticatedMatcher),
          );
          await expectLater(
            () => endpoints.book.listBooks(guest),
            throwsA(unauthenticatedMatcher),
          );
          await expectLater(
            () => endpoints.book.createBook(guest, 'Guest Book'),
            throwsA(unauthenticatedMatcher),
          );
        },
      );
    });

    group('5. Duplicate-Save Prevention', () {
      test(
        'saving the same wordEntryId twice returns existing SavedWordView with count == 1',
        () async {
          final details = await endpoints.word.searchWord(
            userA,
            'ebullient',
            recordHistory: true,
          );
          final entryId = details.entry.id!;

          final firstSave = await endpoints.collection.saveWord(
            userA,
            entryId,
            source: 'explore',
            note: 'Initial note',
          );
          final secondSave = await endpoints.collection.saveWord(
            userA,
            entryId,
            source: 'discover',
            note: 'Duplicate attempt note',
          );

          expect(secondSave.savedWord.id, equals(firstSave.savedWord.id));
          expect(secondSave.savedWord.source, equals('explore'));
          expect(secondSave.savedWord.note, equals('Initial note'));

          final userAUuid = UuidValue.fromString(
            '11111111-1111-4111-8111-111111111111',
          );
          final count = await withDbSession(
            (session) => SavedWord.db.count(
              session,
              where: (t) =>
                  t.authUserId.equals(userAUuid) &
                  t.wordEntryId.equals(entryId),
            ),
          );
          expect(count, equals(1));

          final byId = await endpoints.word.getWordById(userA, entryId);
          expect(byId.isSaved, isTrue);
          expect(byId.savedWordId, equals(firstSave.savedWord.id));
          expect(byId.savedNote, equals('Initial note'));
        },
      );
    });

    group('6. Collection Filters, Sort, Pagination & Notes CRUD', () {
      test(
        'supports note CRUD, query/pos/source filtering, sorting, pagination, and removal',
        () async {
          fakeDict.posByWord['alpha'] = 'noun';
          fakeAi.posByWord['alpha'] = 'noun';
          fakeAi.explanationByWord['alpha'] = 'Beginning or primary element.';

          fakeDict.posByWord['brisk'] = 'adjective';
          fakeAi.posByWord['brisk'] = 'adjective';
          fakeAi.explanationByWord['brisk'] = 'Quick, active, and energetic.';

          fakeDict.posByWord['clarify'] = 'verb';
          fakeAi.posByWord['clarify'] = 'verb';
          fakeAi.explanationByWord['clarify'] =
              'Make a statement easier to understand.';

          final alphaDetails = await endpoints.word.searchWord(
            userA,
            'alpha',
            recordHistory: false,
          );
          final clarifyDetails = await endpoints.word.searchWord(
            userA,
            'clarify',
            recordHistory: false,
          );

          final savedAlpha = await endpoints.collection.saveWord(
            userA,
            alphaDetails.entry.id!,
            source: 'explore',
            note: 'greek letter',
          );
          await Future<void>.delayed(const Duration(milliseconds: 10));

          final savedBrisk = await endpoints.collection.saveWordByName(
            userA,
            'brisk',
            source: 'game_lab',
            note: 'morning walk weather',
          );
          await Future<void>.delayed(const Duration(milliseconds: 10));

          final savedClarify = await endpoints.collection.saveWord(
            userA,
            clarifyDetails.entry.id!,
            source: 'explore',
            note: 'meeting phrase',
          );

          // saveWordByName must not write SearchHistory
          expect(
            await endpoints.collection.getSearchHistory(userA, limit: 30),
            isEmpty,
          );

          // Notes CRUD: update and clear
          final updatedBrisk = await endpoints.collection.updateNote(
            userA,
            savedBrisk.savedWord.id!,
            '  Crisp autumn breeze  ',
          );
          expect(updatedBrisk.savedWord.note, equals('Crisp autumn breeze'));
          expect(updatedBrisk.details.savedNote, equals('Crisp autumn breeze'));

          final clearedBrisk = await endpoints.collection.updateNote(
            userA,
            savedBrisk.savedWord.id!,
            '   ',
          );
          expect(clearedBrisk.savedWord.note, isNull);
          expect(clearedBrisk.details.savedNote, isNull);

          // Restore note for query filtering
          await endpoints.collection.updateNote(
            userA,
            savedBrisk.savedWord.id!,
            'morning walk weather',
          );

          // Filter by query across word, simpleExplanation, and note
          final byWordQuery = await endpoints.collection.getSavedWords(
            userA,
            query: 'clar',
            sortBy: 'newest',
            limit: 20,
            offset: 0,
          );
          expect(
            byWordQuery.items.map((e) => e.details.entry.word),
            equals(['clarify']),
          );

          final byExplanationQuery = await endpoints.collection.getSavedWords(
            userA,
            query: 'energetic',
            sortBy: 'newest',
            limit: 20,
            offset: 0,
          );
          expect(
            byExplanationQuery.items.map((e) => e.details.entry.word),
            equals(['brisk']),
          );

          final byNoteQuery = await endpoints.collection.getSavedWords(
            userA,
            query: 'greek',
            sortBy: 'newest',
            limit: 20,
            offset: 0,
          );
          expect(
            byNoteQuery.items.map((e) => e.details.entry.word),
            equals(['alpha']),
          );

          // Filter by pos and source
          final verbFilter = await endpoints.collection.getSavedWords(
            userA,
            pos: 'verb',
            sortBy: 'newest',
            limit: 20,
            offset: 0,
          );
          expect(verbFilter.totalCount, equals(1));
          expect(verbFilter.items.single.details.entry.word, equals('clarify'));

          final gameLabFilter = await endpoints.collection.getSavedWords(
            userA,
            source: 'game_lab',
            sortBy: 'newest',
            limit: 20,
            offset: 0,
          );
          expect(gameLabFilter.totalCount, equals(1));
          expect(
            gameLabFilter.items.single.details.entry.word,
            equals('brisk'),
          );

          // Sorting: newest, oldest, alpha_asc, alpha_desc
          final newest = await endpoints.collection.getSavedWords(
            userA,
            sortBy: 'newest',
            limit: 20,
            offset: 0,
          );
          expect(
            newest.items.map((e) => e.details.entry.word).toList(),
            equals(['clarify', 'brisk', 'alpha']),
          );

          final oldest = await endpoints.collection.getSavedWords(
            userA,
            sortBy: 'oldest',
            limit: 20,
            offset: 0,
          );
          expect(
            oldest.items.map((e) => e.details.entry.word).toList(),
            equals(['alpha', 'brisk', 'clarify']),
          );

          final alphaAsc = await endpoints.collection.getSavedWords(
            userA,
            sortBy: 'alpha_asc',
            limit: 20,
            offset: 0,
          );
          expect(
            alphaAsc.items.map((e) => e.details.entry.word).toList(),
            equals(['alpha', 'brisk', 'clarify']),
          );

          final alphaDesc = await endpoints.collection.getSavedWords(
            userA,
            sortBy: 'alpha_desc',
            limit: 20,
            offset: 0,
          );
          expect(
            alphaDesc.items.map((e) => e.details.entry.word).toList(),
            equals(['clarify', 'brisk', 'alpha']),
          );

          // Pagination: limit 1, offset 1, hasMore
          final page2 = await endpoints.collection.getSavedWords(
            userA,
            sortBy: 'alpha_asc',
            limit: 1,
            offset: 1,
          );
          expect(page2.totalCount, equals(3));
          expect(page2.hasMore, isTrue);
          expect(page2.items, hasLength(1));
          expect(page2.items.single.details.entry.word, equals('brisk'));

          final page3 = await endpoints.collection.getSavedWords(
            userA,
            sortBy: 'alpha_asc',
            limit: 1,
            offset: 2,
          );
          expect(page3.totalCount, equals(3));
          expect(page3.hasMore, isFalse);
          expect(page3.items.single.details.entry.word, equals('clarify'));

          // Remove saved word
          final removed = await endpoints.collection.removeSavedWord(
            userA,
            savedAlpha.details.entry.id!,
          );
          expect(removed, isTrue);
          final removedAgain = await endpoints.collection.removeSavedWord(
            userA,
            savedAlpha.details.entry.id!,
          );
          expect(removedAgain, isFalse);

          final remaining = await endpoints.collection.getSavedWords(
            userA,
            sortBy: 'newest',
            limit: 20,
            offset: 0,
          );
          expect(remaining.totalCount, equals(2));
          expect(
            remaining.items.map((e) => e.savedWord.id),
            containsAll([savedBrisk.savedWord.id, savedClarify.savedWord.id]),
          );
        },
      );
    });

    group('7. SearchHistory vs SavedWord vs DiscoveryHistory Isolation', () {
      test(
        'clearSearchHistory deletes only user SearchHistory while preserving SavedWord and DiscoveryHistory',
        () async {
          final searched = await endpoints.word.searchWord(
            userA,
            'ebullient',
            recordHistory: true,
          );
          await endpoints.collection.saveWord(
            userA,
            searched.entry.id!,
            source: 'explore',
          );
          final discovered = await endpoints.discovery.getRandomWord(
            userA,
            excludeWordEntryIds: const [],
          );
          expect(discovered.entry.word, isNot(equals('ebullient')));

          expect(
            await endpoints.collection.getSearchHistory(userA, limit: 30),
            hasLength(1),
          );
          expect(
            (await endpoints.collection.getSavedWords(
              userA,
              sortBy: 'newest',
              limit: 20,
              offset: 0,
            )).totalCount,
            equals(1),
          );
          expect(
            await endpoints.discovery.getDiscoveryHistory(userA, limit: 30),
            hasLength(1),
          );

          final deletedCount = await endpoints.collection.clearSearchHistory(
            userA,
          );
          expect(deletedCount, equals(1));

          expect(
            await endpoints.collection.getSearchHistory(userA, limit: 30),
            isEmpty,
          );
          expect(
            (await endpoints.collection.getSavedWords(
              userA,
              sortBy: 'newest',
              limit: 20,
              offset: 0,
            )).totalCount,
            equals(1),
          );
          expect(
            await endpoints.discovery.getDiscoveryHistory(userA, limit: 30),
            hasLength(1),
          );
        },
      );
    });

    group('8. Multi-User Data Isolation', () {
      test(
        'isolates saved words, search/discovery history, quiz stats, and books between userA and userB',
        () async {
          final word = await endpoints.word.searchWord(
            userA,
            'ebullient',
            recordHistory: true,
          );
          final savedA = await endpoints.collection.saveWord(
            userA,
            word.entry.id!,
            source: 'explore',
            note: 'User A secret note',
          );
          await endpoints.discovery.getRandomWord(
            userA,
            excludeWordEntryIds: const [],
          );

          final challenge = await endpoints.quiz.getNextChallenge(
            userA,
            'easy',
            excludeChallengeIds: const [],
          );
          await endpoints.quiz.submitAnswer(
            userA,
            challenge.id,
            challenge.options.first,
          );

          final bookA = await endpoints.book.createBook(
            userA,
            'User A Reading List',
            author: 'Author A',
          );
          await endpoints.book.attachWordToBook(
            userA,
            bookA.id!,
            word.entry.id!,
          );

          // userB sees none of userA's data
          final savedB = await endpoints.collection.getSavedWords(
            userB,
            sortBy: 'newest',
            limit: 20,
            offset: 0,
          );
          expect(savedB.totalCount, equals(0));
          expect(savedB.items, isEmpty);
          expect(
            await endpoints.collection.getSearchHistory(userB, limit: 30),
            isEmpty,
          );
          expect(
            await endpoints.discovery.getDiscoveryHistory(userB, limit: 30),
            isEmpty,
          );

          final statsB = await endpoints.quiz.getQuizStats(userB);
          expect(statsB.totalAttempts, equals(0));
          expect(statsB.correctAttempts, equals(0));
          expect(statsB.currentStreak, equals(0));
          expect(statsB.bestStreak, equals(0));

          expect(await endpoints.book.listBooks(userB), isEmpty);

          final wordSeenByB = await endpoints.word.getWordById(
            userB,
            word.entry.id!,
          );
          expect(wordSeenByB.isSaved, isFalse);
          expect(wordSeenByB.savedWordId, isNull);
          expect(wordSeenByB.savedNote, isNull);

          // userB cannot mutate or read userA's records
          await expectLater(
            () => endpoints.collection.updateNote(
              userB,
              savedA.savedWord.id!,
              'Tampered',
            ),
            throwsA(
              isA<WordLookupException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          expect(
            await endpoints.collection.removeSavedWord(userB, word.entry.id!),
            isFalse,
          );
          expect(
            (await endpoints.collection.getSavedWords(
              userA,
              sortBy: 'newest',
              limit: 20,
              offset: 0,
            )).totalCount,
            equals(1),
          );

          await expectLater(
            () => endpoints.book.attachWordToBook(
              userB,
              bookA.id!,
              word.entry.id!,
            ),
            throwsA(
              isA<WordLookupException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          await expectLater(
            () => endpoints.book.getBookWords(userB, bookA.id!),
            throwsA(
              isA<WordLookupException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );

          await expectLater(
            () => endpoints.collection.updateNote(userB, 999999, 'Missing'),
            throwsA(
              isA<WordLookupException>().having(
                (e) => e.code,
                'code',
                'not_found',
              ),
            ),
          );
        },
      );
    });

    group('9. Discovery Random Word Avoidance & Action Updates', () {
      test(
        'avoids SearchHistory and DiscoveryHistory, updates viewed -> saved/skipped cleanly, and handles seed exhaustion',
        () async {
          final userAUuid = UuidValue.fromString(
            '11111111-1111-4111-8111-111111111111',
          );

          // Put 'serendipity' in userA's SearchHistory
          await endpoints.word.searchWord(
            userA,
            'serendipity',
            recordHistory: true,
          );

          // Populate 118 of the 120 seeds into DiscoveryHistory (leaving only 'zenith')
          final seedsToPrevisit = CuratedDiscoverySeeds.words
              .where((w) => w != 'serendipity' && w != 'zenith')
              .toList();

          await withDbSession((session) async {
            final entries = await WordEntry.db.insert(
              session,
              seedsToPrevisit.map(_buildSeedWordEntry).toList(),
            );
            final baseTime = DateTime.utc(2026, 2, 1);
            final historyRows = <DiscoveryHistory>[];
            for (var i = 0; i < entries.length; i++) {
              historyRows.add(
                DiscoveryHistory(
                  authUserId: userAUuid,
                  wordEntryId: entries[i].id!,
                  action: i.isEven ? 'viewed' : 'skipped',
                  discoveredAt: baseTime.add(Duration(minutes: i)),
                ),
              );
            }
            await DiscoveryHistory.db.insert(session, historyRows);
          });

          // Only 'zenith' remains unvisited and unsearched
          final picked = await endpoints.discovery.getRandomWord(
            userA,
            excludeWordEntryIds: const [],
          );
          expect(picked.entry.word, equals('zenith'));
          expect(picked.isSaved, isFalse);

          // Update 'viewed' -> 'saved' without duplicating DiscoveryHistory row
          final savedOk = await endpoints.discovery.setDiscoveryAction(
            userA,
            picked.entry.id!,
            'saved',
          );
          expect(savedOk, isTrue);

          final historyAfterSave = await endpoints.discovery
              .getDiscoveryHistory(
                userA,
                limit: 10,
              );
          final zenithRows = historyAfterSave
              .where((h) => h.wordEntry.id == picked.entry.id)
              .toList();
          expect(zenithRows, hasLength(1));
          expect(zenithRows.single.action, equals('saved'));
          expect(zenithRows.single.isSaved, isTrue);

          // Idempotently saved into SavedWord with source 'discover'
          final discoverSaved = await endpoints.collection.getSavedWords(
            userA,
            source: 'discover',
            sortBy: 'newest',
            limit: 20,
            offset: 0,
          );
          expect(discoverSaved.totalCount, equals(1));
          expect(
            discoverSaved.items.single.details.entry.word,
            equals('zenith'),
          );

          // Repeating 'saved' keeps SavedWord count == 1
          await endpoints.discovery.setDiscoveryAction(
            userA,
            picked.entry.id!,
            'saved',
          );
          expect(
            (await endpoints.collection.getSavedWords(
              userA,
              source: 'discover',
              sortBy: 'newest',
              limit: 20,
              offset: 0,
            )).totalCount,
            equals(1),
          );

          // Now all 120 seeds are exhausted -> AI suggests a new word
          fakeAi.discoverySuggestion = 'luminance';
          final aiPicked = await endpoints.discovery.getRandomWord(
            userA,
            excludeWordEntryIds: const [],
          );
          expect(aiPicked.entry.word, equals('luminance'));
          expect(fakeAi.suggestDiscoveryCalls, equals(1));

          // Mark AI-discovered word as 'skipped' -> updates 'viewed' -> 'skipped'
          final skippedOk = await endpoints.discovery.setDiscoveryAction(
            userA,
            aiPicked.entry.id!,
            'skipped',
          );
          expect(skippedOk, isTrue);

          final historyAfterSkip = await endpoints.discovery
              .getDiscoveryHistory(
                userA,
                limit: 10,
              );
          final luminanceRows = historyAfterSkip
              .where((h) => h.wordEntry.id == aiPicked.entry.id)
              .toList();
          expect(luminanceRows, hasLength(1));
          expect(luminanceRows.single.action, equals('skipped'));
          expect(luminanceRows.single.isSaved, isFalse);

          // If AI is unavailable after pool exhaustion, fallback picks least-recently-seen
          // DiscoveryHistory word and NEVER picks SearchHistory word ('serendipity')
          fakeAi.discoveryException = WordLookupException(
            code: 'missing_api_key',
            message: 'No Gemini key.',
            retryable: false,
          );
          final fallback = await endpoints.discovery.getRandomWord(
            userA,
            excludeWordEntryIds: const [],
          );
          expect(fallback.entry.word, equals(seedsToPrevisit.first));
          expect(fallback.entry.word, isNot(equals('serendipity')));
        },
      );
    });

    group('10. Game Lab Quiz Play, Stats, Cheat Sheet & Failure Mode', () {
      test(
        'serves curated challenges & cheat sheet, updates stats for signed-in users, and throws typed exception on exhausted bank + AI failure',
        () async {
          // Cheat sheet works for guest across all and filtered difficulties
          final allCheatSheet = await endpoints.quiz.getUpgradeCheatSheet(
            guest,
          );
          expect(allCheatSheet.length, greaterThanOrEqualTo(15));

          final easyCheatSheet = await endpoints.quiz.getUpgradeCheatSheet(
            guest,
            difficulty: 'easy',
          );
          expect(easyCheatSheet.length, greaterThanOrEqualTo(5));
          expect(
            easyCheatSheet.every((entry) => entry.difficulty == 'easy'),
            isTrue,
          );
          expect(easyCheatSheet.first.upgrades.length, inInclusiveRange(3, 5));

          // Guest quiz play returns evaluation + pack with stats == null
          final guestChallenge = await endpoints.quiz.getNextChallenge(
            guest,
            'easy',
            excludeChallengeIds: const [],
          );
          expect(guestChallenge.options, hasLength(4));
          expect(guestChallenge.powerWordPack.length, inInclusiveRange(3, 5));

          final guestResult = await endpoints.quiz.submitAnswer(
            guest,
            guestChallenge.id,
            guestChallenge.options.first,
          );
          expect(guestResult.explanation, isNotEmpty);
          expect(guestResult.powerWordPack.length, inInclusiveRange(3, 5));
          expect(guestResult.stats, isNull);

          final attemptsInDb = await withDbSession(
            (session) => QuizAttempt.db.find(session),
          );
          expect(attemptsInDb, isEmpty);

          // Signed-in userA answers 1 wrong then 2 right -> streak & accuracy update
          final c1 = await endpoints.quiz.getNextChallenge(
            userA,
            'easy',
            excludeChallengeIds: const [],
          );
          final c1Row = await withDbSession(
            (session) => UpgradeChallenge.db.findById(session, c1.id),
          );
          final wrongOption = c1.options.firstWhere(
            (o) => o != c1Row!.correctOption,
          );
          final r1 = await endpoints.quiz.submitAnswer(
            userA,
            c1.id,
            wrongOption,
          );
          expect(r1.isCorrect, isFalse);
          expect(r1.correctOption, equals(c1Row!.correctOption));
          expect(r1.stats, isNotNull);
          expect(r1.stats!.totalAttempts, equals(1));
          expect(r1.stats!.correctAttempts, equals(0));
          expect(r1.stats!.currentStreak, equals(0));
          expect(r1.stats!.bestStreak, equals(0));
          expect(r1.stats!.accuracyPercent, equals(0.0));

          final c2 = await endpoints.quiz.getNextChallenge(
            userA,
            'easy',
            excludeChallengeIds: const [],
          );
          expect(c2.id, isNot(equals(c1.id)));
          final c2Row = await withDbSession(
            (session) => UpgradeChallenge.db.findById(session, c2.id),
          );
          final r2 = await endpoints.quiz.submitAnswer(
            userA,
            c2.id,
            c2Row!.correctOption,
          );
          expect(r2.isCorrect, isTrue);
          expect(r2.stats!.totalAttempts, equals(2));
          expect(r2.stats!.correctAttempts, equals(1));
          expect(r2.stats!.currentStreak, equals(1));
          expect(r2.stats!.bestStreak, equals(1));
          expect(r2.stats!.accuracyPercent, closeTo(50.0, 0.001));

          final c3 = await endpoints.quiz.getNextChallenge(
            userA,
            'easy',
            excludeChallengeIds: const [],
          );
          final c3Row = await withDbSession(
            (session) => UpgradeChallenge.db.findById(session, c3.id),
          );
          final r3 = await endpoints.quiz.submitAnswer(
            userA,
            c3.id,
            c3Row!.correctOption,
          );
          expect(r3.isCorrect, isTrue);
          expect(r3.stats!.totalAttempts, equals(3));
          expect(r3.stats!.correctAttempts, equals(2));
          expect(r3.stats!.currentStreak, equals(2));
          expect(r3.stats!.bestStreak, equals(2));
          expect(r3.stats!.accuracyPercent, closeTo(66.6667, 0.01));

          final fetchedStats = await endpoints.quiz.getQuizStats(userA);
          expect(fetchedStats.totalAttempts, equals(3));
          expect(fetchedStats.correctAttempts, equals(2));
          expect(fetchedStats.currentStreak, equals(2));
          expect(fetchedStats.bestStreak, equals(2));

          // Exhaust all curated 'advanced' challenges and simulate missing_api_key
          fakeAi.challengeException = WordLookupException(
            code: 'missing_api_key',
            message: 'Gemini API key is missing.',
            retryable: false,
          );

          final advancedChallenges = await withDbSession(
            (session) => UpgradeChallenge.db.find(
              session,
              where: (t) => t.difficulty.equals('advanced'),
            ),
          );
          final allAdvancedIds = advancedChallenges.map((c) => c.id!).toList();

          await expectLater(
            () => endpoints.quiz.getNextChallenge(
              userA,
              'advanced',
              excludeChallengeIds: allAdvancedIds,
            ),
            throwsA(
              isA<WordLookupException>()
                  .having((e) => e.code, 'code', 'missing_api_key')
                  .having((e) => e.retryable, 'retryable', isFalse),
            ),
          );

          // When AI recovers, a new challenge is generated and persisted
          fakeAi.challengeException = null;
          final generated = await endpoints.quiz.getNextChallenge(
            userA,
            'advanced',
            excludeChallengeIds: allAdvancedIds,
          );
          expect(generated.basicWord, equals('bright'));
          expect(generated.difficulty, equals('advanced'));
          expect(generated.options, hasLength(4));
          expect(fakeAi.generateChallengeCalls, greaterThanOrEqualTo(1));
        },
      );
    });

    group('11. BookEndpoint Phase 2 Stubs', () {
      test(
        'supports createBook, listBooks, attachWordToBook (idempotent), and getBookWords with user isolation',
        () async {
          final word = await endpoints.word.searchWord(
            userA,
            'ebullient',
            recordHistory: false,
          );

          await expectLater(
            () => endpoints.book.createBook(userA, '   '),
            throwsA(
              isA<WordLookupException>().having(
                (e) => e.code,
                'code',
                'invalid_input',
              ),
            ),
          );

          final book = await endpoints.book.createBook(
            userA,
            '  Atomic Habits  ',
            author: '  James Clear  ',
          );
          expect(book.id, isNotNull);
          expect(book.title, equals('Atomic Habits'));
          expect(book.author, equals('James Clear'));

          final booksA = await endpoints.book.listBooks(userA);
          expect(booksA, hasLength(1));
          expect(booksA.single.id, equals(book.id));

          final attached = await endpoints.book.attachWordToBook(
            userA,
            book.id!,
            word.entry.id!,
            pageNumber: 42,
            contextSnippet: '  Small habits compound.  ',
          );
          expect(attached.bookId, equals(book.id));
          expect(attached.wordEntryId, equals(word.entry.id));
          expect(attached.pageNumber, equals(42));
          expect(attached.contextSnippet, equals('Small habits compound.'));

          // Idempotent re-attach returns existing BookWord
          final reattached = await endpoints.book.attachWordToBook(
            userA,
            book.id!,
            word.entry.id!,
            pageNumber: 99,
          );
          expect(reattached.id, equals(attached.id));

          final bookWords = await endpoints.book.getBookWords(userA, book.id!);
          expect(bookWords, hasLength(1));
          expect(bookWords.single.wordEntryId, equals(word.entry.id));

          // userB isolation
          expect(await endpoints.book.listBooks(userB), isEmpty);
          await expectLater(
            () => endpoints.book.attachWordToBook(
              userB,
              book.id!,
              word.entry.id!,
            ),
            throwsA(
              isA<WordLookupException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );
          await expectLater(
            () => endpoints.book.getBookWords(userB, book.id!),
            throwsA(
              isA<WordLookupException>().having(
                (e) => e.code,
                'code',
                'forbidden',
              ),
            ),
          );
        },
      );
    });
  });
}
