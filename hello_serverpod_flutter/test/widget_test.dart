import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_serverpod/main.dart';
import 'package:hello_serverpod/src/core/pronunciation_player.dart';
import 'package:hello_serverpod/src/data/vocabulary_repository.dart';
import 'package:hello_serverpod/src/theme/lexicon_theme.dart';
import 'package:hello_serverpod/src/widgets/lexicon_hero.dart';
import 'package:hello_serverpod/src/widgets/word_detail_view.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';
// ignore: depend_on_referenced_packages
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

/// Records any [FlutterError]s (including `RenderFlex` overflow errors) during
/// a widget test, restores [FlutterError.onError] in `finally`, and asserts
/// zero errors occurred.
Future<void> runWithCleanFlutterErrors(
  Future<void> Function() body,
) async {
  final errorMessages = <String>[];
  final previousOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    errorMessages.add(details.exceptionAsString());
  };
  try {
    await body();
  } finally {
    FlutterError.onError = previousOnError;
  }
  expect(
    errorMessages,
    isEmpty,
    reason: errorMessages.isEmpty
        ? null
        : 'Unexpected Flutter errors: ${errorMessages.join('\n')}',
  );
}

class _AuthNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

WordLookupException _unauthorizedException() => WordLookupException(
  code: 'forbidden',
  message: 'Please sign in to access your personal collection and history.',
  retryable: false,
);

/// Deterministic in-memory [VocabularyRepository] backed by real
/// `hello_serverpod_client` models for widget and journey tests.
class FakeVocabularyRepository implements VocabularyRepository {
  FakeVocabularyRepository({
    bool authenticated = false,
    String? userEmail,
    this.returnNullWordOfTheDay = false,
    List<SavedWordView>? initialSavedWords,
    List<SearchHistoryItem>? initialSearchHistory,
    List<DiscoveryHistoryItem>? initialDiscoveryHistory,
    List<Book>? initialBooks,
  }) : _isAuthenticated = authenticated,
       _currentUserEmail = authenticated
           ? (userEmail ?? 'reader@wordkeep.dev')
           : null {
    _seedFixtures();
    if (initialSavedWords != null) {
      for (final item in initialSavedWords) {
        final id = item.details.entry.id;
        if (id != null) {
          _savedByEntryId[id] = item.savedWord;
          _nextSavedWordId = (_nextSavedWordId <= (item.savedWord.id ?? 0))
              ? (item.savedWord.id ?? 0) + 1
              : _nextSavedWordId;
        }
      }
    }
    if (initialSearchHistory != null) {
      _searchHistory.addAll(initialSearchHistory);
      _nextSearchHistoryId = initialSearchHistory.length + 10;
    }
    if (initialDiscoveryHistory != null) {
      _discoveryHistory.addAll(initialDiscoveryHistory);
      _nextDiscoveryHistoryId = initialDiscoveryHistory.length + 10;
    }
    if (initialBooks != null) {
      _books.addAll(initialBooks);
      _nextBookId = initialBooks.length + 10;
    }
  }

  final _AuthNotifier _authNotifier = _AuthNotifier();
  final UuidValue _testUserId = UuidValue.fromString(
    '00000000-0000-4000-8000-000000000001',
  );

  bool _isAuthenticated;
  String? _currentUserEmail;
  String? _pendingRegEmail;
  bool returnNullWordOfTheDay;

  /// Optional one-shot exception thrown on the next [searchWord] call.
  Object? nextSearchError;

  /// Optional completer to hold [searchWord] in loading state until completed.
  Completer<void>? pendingSearchGate;

  /// Recorded search calls for verifying `recordHistory` flags.
  final List<({String word, bool recordHistory})> searchCalls =
      <({String word, bool recordHistory})>[];

  /// Recorded `saveWordByName` calls for verifying `source` metadata.
  final List<({String word, String source})> saveByNameCalls =
      <({String word, String source})>[];

  /// Recorded `setDiscoveryAction` calls.
  final List<({int wordEntryId, String action})> discoveryActionCalls =
      <({int wordEntryId, String action})>[];

  final Map<String, WordDetails> _catalogByWord = <String, WordDetails>{};
  final Map<int, WordDetails> _catalogById = <int, WordDetails>{};
  final List<int> _discoveryPoolIds = <int>[];
  int _discoveryCursor = 0;

  final Map<int, SavedWord> _savedByEntryId = <int, SavedWord>{};
  final List<SearchHistoryItem> _searchHistory = <SearchHistoryItem>[];
  final List<DiscoveryHistoryItem> _discoveryHistory = <DiscoveryHistoryItem>[];
  final List<Book> _books = <Book>[];

  final Map<String, List<UpgradeChallengeView>> _challengesByDifficulty =
      <String, List<UpgradeChallengeView>>{};
  final Map<int, ({String correctOption, String explanation})> _answerKey =
      <int, ({String correctOption, String explanation})>{};
  final List<CheatSheetEntry> _cheatSheet = <CheatSheetEntry>[];

  int _totalQuizAttempts = 0;
  int _correctQuizAttempts = 0;
  int _currentQuizStreak = 0;
  int _bestQuizStreak = 0;

  int _nextSavedWordId = 100;
  int _nextSearchHistoryId = 200;
  int _nextDiscoveryHistoryId = 300;
  int _nextBookId = 400;

  bool? get lastSearchRecordHistory =>
      searchCalls.isEmpty ? null : searchCalls.last.recordHistory;

  void _seedFixtures() {
    final now = DateTime.utc(2026, 12, 20, 10, 30);

    void addWord(WordDetails details, {bool inDiscoverPool = true}) {
      final entry = details.entry;
      _catalogByWord[entry.word] = details;
      if (entry.id != null) {
        _catalogById[entry.id!] = details;
        if (inDiscoverPool) {
          _discoveryPoolIds.add(entry.id!);
        }
      }
    }

    addWord(
      buildFixtureWordDetails(
        id: 1,
        word: 'serendipity',
        displayWord: 'Serendipity',
        ipa: '/ˌsɛr.ənˈdɪp.ə.ti/',
        audioUrl: 'https://audio.wordkeep.test/serendipity.mp3',
        primaryPos: 'noun',
        hindiMeaning: 'सौभाग्य से मिली अच्छी चीज़',
        hindiTransliteration: 'saubhagya se mili acchi cheez',
        simpleExplanation:
            'Finding something valuable or delightful purely by happy chance.',
        meanings: <WordMeaningGroup>[
          WordMeaningGroup(
            partOfSpeech: 'noun',
            definitions: <WordMeaningItem>[
              WordMeaningItem(
                definition:
                    'The occurrence of finding pleasant or useful discoveries by luck.',
                example:
                    'Meeting my co-founder on a delayed train was pure serendipity.',
              ),
            ],
          ),
        ],
        synonyms: <WordRelation>[
          WordRelation(word: 'fortuity', meaning: 'a fortunate chance event'),
          WordRelation(word: 'providence', meaning: 'timely good fortune'),
        ],
        antonyms: <WordRelation>[
          WordRelation(word: 'misfortune', meaning: 'bad luck or adversity'),
        ],
        easierAlternatives: <WordRelation>[
          WordRelation(word: 'happy accident', meaning: 'lucky surprise'),
        ],
        relatedWords: <WordRelation>[
          WordRelation(
            word: 'eloquent',
            meaning: 'fluent and persuasive in speech',
            relationship: 'literary tone',
          ),
        ],
        examples: const <String>[
          'Their archival breakthrough came through serendipity rather than design.',
          'Walking down an unfamiliar lane led to a moment of serendipity.',
        ],
        usageNote: 'Often used to celebrate unplanned discoveries.',
        toneNote: 'Warm, reflective, and slightly literary.',
        confusedWordsNote:
            'Unlike plain luck, serendipity highlights wisdom in noticing the surprise.',
        createdAt: now,
      ),
    );

    addWord(
      buildFixtureWordDetails(
        id: 2,
        word: 'eloquent',
        displayWord: 'Eloquent',
        ipa: '/ˈɛl.ə.kwənt/',
        audioUrl: 'https://audio.wordkeep.test/eloquent.mp3',
        primaryPos: 'adjective',
        hindiMeaning: 'वाक्पटु और प्रभावशाली',
        hindiTransliteration: 'vaakpatu aur prabhavshali',
        simpleExplanation:
            'Speaking or writing in a clear, moving, and persuasive way.',
        meanings: <WordMeaningGroup>[
          WordMeaningGroup(
            partOfSpeech: 'adjective',
            definitions: <WordMeaningItem>[
              WordMeaningItem(
                definition: 'Fluent, expressive, and persuasive in speech.',
                example:
                    'She delivered an eloquent defense of public libraries.',
              ),
            ],
          ),
          WordMeaningGroup(
            partOfSpeech: 'noun',
            definitions: <WordMeaningItem>[
              WordMeaningItem(
                definition:
                    'A speaker noted for poised and expressive rhetoric (archaic).',
              ),
            ],
          ),
        ],
        synonyms: <WordRelation>[
          WordRelation(
            word: 'articulate',
            meaning: 'able to express ideas clearly',
          ),
          WordRelation(
            word: 'lucid',
            meaning: 'expressed clearly and easy to understand',
          ),
        ],
        antonyms: <WordRelation>[
          WordRelation(
            word: 'inarticulate',
            meaning: 'unable to express thoughts clearly',
          ),
        ],
        easierAlternatives: <WordRelation>[
          WordRelation(word: 'well-spoken', meaning: 'clear and polite'),
        ],
        relatedWords: <WordRelation>[
          WordRelation(
            word: 'persuasive',
            meaning: 'able to convince listeners',
            relationship: 'rhetoric',
          ),
        ],
        examples: const <String>[
          'His eloquent closing remarks hushed the entire hall.',
          'Even a brief, eloquent silence can carry weight.',
        ],
        usageNote: 'Common in reviews of speeches, essays, and testimony.',
        toneNote: 'Admiring, poised, and formal.',
        confusedWordsNote:
            'Do not confuse with verbose, which implies using too many words.',
        createdAt: now.add(const Duration(minutes: 1)),
      ),
    );

    addWord(
      buildFixtureWordDetails(
        id: 3,
        word: 'lucid',
        displayWord: 'Lucid',
        ipa: '/ˈluː.sɪd/',
        audioUrl: 'https://audio.wordkeep.test/lucid.mp3',
        primaryPos: 'adjective',
        hindiMeaning: 'स्पष्ट और सुबोध',
        hindiTransliteration: 'spasht aur subodh',
        simpleExplanation:
            'Clear, calm, and easy for any reader or listener to follow.',
        meanings: <WordMeaningGroup>[
          WordMeaningGroup(
            partOfSpeech: 'adjective',
            definitions: <WordMeaningItem>[
              WordMeaningItem(
                definition: 'Expressed clearly; easy to understand.',
                example: 'The textbook gives a lucid overview of acoustics.',
              ),
            ],
          ),
        ],
        synonyms: <WordRelation>[
          WordRelation(word: 'clear', meaning: 'easy to perceive'),
          WordRelation(word: 'cogent', meaning: 'clear, logical, convincing'),
        ],
        antonyms: <WordRelation>[
          WordRelation(word: 'obscure', meaning: 'hard to understand'),
        ],
        easierAlternatives: <WordRelation>[
          WordRelation(word: 'plain', meaning: 'simple and direct'),
        ],
        relatedWords: <WordRelation>[
          WordRelation(
            word: 'ephemeral',
            meaning: 'lasting a very short time',
            relationship: 'paired study word',
          ),
        ],
        examples: const <String>[
          'Her lucid explanation cleared up the confusion in seconds.',
        ],
        usageNote: 'Frequently praises explanations, prose, and thinking.',
        toneNote: 'Crisp and intellectual.',
        confusedWordsNote:
            'Lucid refers to clarity of thought, not merely brightness.',
        createdAt: now.add(const Duration(minutes: 2)),
      ),
    );

    addWord(
      buildFixtureWordDetails(
        id: 4,
        word: 'ephemeral',
        displayWord: 'Ephemeral',
        ipa: '/ɪˈfɛm.ər.əl/',
        audioUrl: 'https://audio.wordkeep.test/ephemeral.mp3',
        primaryPos: 'adjective',
        hindiMeaning: 'क्षणभंगुर',
        hindiTransliteration: 'kshanbhangur',
        simpleExplanation: 'Lasting for only a brief moment before fading.',
        meanings: <WordMeaningGroup>[
          WordMeaningGroup(
            partOfSpeech: 'adjective',
            definitions: <WordMeaningItem>[
              WordMeaningItem(
                definition: 'Lasting for a very short time.',
                example: 'Morning mist over the river is ephemeral.',
              ),
            ],
          ),
        ],
        synonyms: <WordRelation>[
          WordRelation(word: 'fleeting', meaning: 'passing quickly'),
          WordRelation(word: 'transient', meaning: 'temporary'),
        ],
        antonyms: <WordRelation>[
          WordRelation(word: 'enduring', meaning: 'continuing long-term'),
        ],
        easierAlternatives: <WordRelation>[
          WordRelation(word: 'short-lived', meaning: 'lasting briefly'),
        ],
        relatedWords: <WordRelation>[
          WordRelation(
            word: 'candor',
            meaning: 'open honesty',
            relationship: 'editorial pair',
          ),
        ],
        examples: const <String>[
          'Social trends are often ephemeral compared with classic craft.',
        ],
        usageNote: 'Ideal for describing seasonal or momentary beauty.',
        toneNote: 'Poetic and contemplative.',
        confusedWordsNote:
            'Ephemeral emphasizes brevity rather than fragility.',
        createdAt: now.add(const Duration(minutes: 3)),
      ),
    );

    addWord(
      buildFixtureWordDetails(
        id: 5,
        word: 'ameliorate',
        displayWord: 'Ameliorate',
        ipa: '/əˈmiː.li.ə.reɪt/',
        audioUrl: 'https://audio.wordkeep.test/ameliorate.mp3',
        primaryPos: 'verb',
        hindiMeaning: 'सुधारना',
        hindiTransliteration: 'sudharna',
        simpleExplanation:
            'To make a difficult or unsatisfactory situation better.',
        meanings: <WordMeaningGroup>[
          WordMeaningGroup(
            partOfSpeech: 'verb',
            definitions: <WordMeaningItem>[
              WordMeaningItem(
                definition: 'Make something bad or unsatisfactory better.',
                example: 'New transit lanes helped ameliorate congestion.',
              ),
            ],
          ),
        ],
        synonyms: <WordRelation>[
          WordRelation(word: 'alleviate', meaning: 'ease pain or severity'),
          WordRelation(word: 'mitigate', meaning: 'make less severe'),
        ],
        antonyms: <WordRelation>[
          WordRelation(word: 'aggravate', meaning: 'make worse'),
        ],
        easierAlternatives: <WordRelation>[
          WordRelation(word: 'improve', meaning: 'make better'),
        ],
        relatedWords: <WordRelation>[
          WordRelation(
            word: 'bolster',
            meaning: 'strengthen or support',
            relationship: 'power verb',
          ),
        ],
        examples: const <String>[
          'Community grants can ameliorate gaps in local schooling.',
        ],
        usageNote: 'Used with problems, conditions, or hardships—not skills.',
        toneNote: 'Formal and policy-oriented.',
        confusedWordsNote:
            'You ameliorate a bad situation; you enhance a good one.',
        createdAt: now.add(const Duration(minutes: 4)),
      ),
    );

    addWord(
      buildFixtureWordDetails(
        id: 6,
        word: 'bolster',
        displayWord: 'Bolster',
        ipa: '/ˈboʊl.stər/',
        audioUrl: null,
        primaryPos: 'verb',
        hindiMeaning: 'मज़बूत करना',
        hindiTransliteration: 'mazboot karna',
        simpleExplanation: 'To support, reinforce, or strengthen an idea.',
        meanings: <WordMeaningGroup>[
          WordMeaningGroup(
            partOfSpeech: 'verb',
            definitions: <WordMeaningItem>[
              WordMeaningItem(
                definition: 'Support or strengthen; prop up.',
                example: 'Fresh data helped bolster her argument.',
              ),
            ],
          ),
        ],
        synonyms: <WordRelation>[
          WordRelation(word: 'fortify', meaning: 'strengthen defensively'),
        ],
        antonyms: <WordRelation>[
          WordRelation(word: 'undermine', meaning: 'weaken gradually'),
        ],
        easierAlternatives: <WordRelation>[
          WordRelation(word: 'support', meaning: 'give strength to'),
        ],
        relatedWords: <WordRelation>[
          WordRelation(
            word: 'ameliorate',
            meaning: 'make a bad state better',
            relationship: 'upgrade verb',
          ),
        ],
        examples: const <String>[
          'Clear examples bolster every persuasive essay.',
        ],
        usageNote: 'Great upgrade for "support" or "boost".',
        toneNote: 'Confident and journalistic.',
        confusedWordsNote:
            'Unlike boast, bolster means to reinforce something.',
        createdAt: now.add(const Duration(minutes: 5)),
      ),
    );

    // Seed Game Lab challenges across all 3 difficulties.
    final easyPack = <PowerWordItem>[
      PowerWordItem(
        word: 'lucid',
        shortMeaning: 'Clear and effortless to understand',
        hindiMeaning: 'स्पष्ट',
        hindiTransliteration: 'spasht',
      ),
      PowerWordItem(
        word: 'eloquent',
        shortMeaning: 'Fluent and persuasive in expression',
        hindiMeaning: 'वाक्पटु',
        hindiTransliteration: 'vaakpatu',
      ),
    ];

    final mediumPack = <PowerWordItem>[
      PowerWordItem(
        word: 'bolster',
        shortMeaning: 'Strengthen or reinforce with evidence',
        hindiMeaning: 'मज़बूत करना',
        hindiTransliteration: 'mazboot karna',
      ),
    ];

    final advancedPack = <PowerWordItem>[
      PowerWordItem(
        word: 'ameliorate',
        shortMeaning: 'Make a difficult situation better',
        hindiMeaning: 'सुधारना',
        hindiTransliteration: 'sudharna',
      ),
    ];

    _challengesByDifficulty['easy'] = <UpgradeChallengeView>[
      UpgradeChallengeView(
        id: 101,
        basicWord: 'clear',
        contextSentence:
            'Her [clear] explanation helped the entire team grasp the plan.',
        options: const <String>['lucid', 'vague', 'hasty', 'fragile'],
        difficulty: 'easy',
        powerWordPack: easyPack,
      ),
      UpgradeChallengeView(
        id: 102,
        basicWord: 'lucky',
        contextSentence:
            'Finding the out-of-print edition at a flea market was pure [lucky chance].',
        options: const <String>['serendipity', 'apathy', 'inertia', 'friction'],
        difficulty: 'easy',
        powerWordPack: easyPack,
      ),
    ];
    _answerKey[101] = (
      correctOption: 'lucid',
      explanation:
          '“Lucid” specifically praises clarity of thought and expression.',
    );
    _answerKey[102] = (
      correctOption: 'serendipity',
      explanation:
          '“Serendipity” captures a fortunate discovery made by chance.',
    );

    _challengesByDifficulty['medium'] = <UpgradeChallengeView>[
      UpgradeChallengeView(
        id: 201,
        basicWord: 'support',
        contextSentence:
            'The researchers added three case studies to [support] their thesis.',
        options: const <String>['bolster', 'erode', 'neglect', 'scatter'],
        difficulty: 'medium',
        powerWordPack: mediumPack,
      ),
    ];
    _answerKey[201] = (
      correctOption: 'bolster',
      explanation:
          '“Bolster” means to reinforce or strengthen an argument with proof.',
    );

    _challengesByDifficulty['advanced'] = <UpgradeChallengeView>[
      UpgradeChallengeView(
        id: 301,
        basicWord: 'improve',
        contextSentence:
            'Targeted mentorship can [improve] disparities in first-year retention.',
        options: const <String>[
          'ameliorate',
          'exacerbate',
          'trivialize',
          'ossify',
        ],
        difficulty: 'advanced',
        powerWordPack: advancedPack,
      ),
    ];
    _answerKey[301] = (
      correctOption: 'ameliorate',
      explanation:
          '“Ameliorate” is the precise formal verb for making a bad condition better.',
    );

    _cheatSheet.addAll(<CheatSheetEntry>[
      CheatSheetEntry(
        basicWord: 'clear',
        difficulty: 'easy',
        upgrades: easyPack,
      ),
      CheatSheetEntry(
        basicWord: 'support',
        difficulty: 'medium',
        upgrades: mediumPack,
      ),
      CheatSheetEntry(
        basicWord: 'improve',
        difficulty: 'advanced',
        upgrades: advancedPack,
      ),
    ]);
  }

  WordDetails _materializeDetails(WordDetails base) {
    if (!_isAuthenticated || base.entry.id == null) {
      return base.copyWith(
        isSaved: false,
        savedWordId: null,
        savedNote: null,
        savedAt: null,
      );
    }
    final saved = _savedByEntryId[base.entry.id!];
    if (saved == null) {
      return base.copyWith(
        isSaved: false,
        savedWordId: null,
        savedNote: null,
        savedAt: null,
      );
    }
    return base.copyWith(
      isSaved: true,
      savedWordId: saved.id,
      savedNote: saved.note,
      savedAt: saved.savedAt,
    );
  }

  @override
  bool get isAuthenticated => _isAuthenticated;

  @override
  bool get isDemoMode => false;

  @override
  bool get isLocalDevServer => true;

  @override
  void enterDemoMode() {}

  @override
  void exitDemoMode() {}

  @override
  Future<UuidValue> startOtpLogin(String email) async {
    _pendingRegEmail = email.trim();
    return UuidValue.fromString('33333333-3333-4333-8333-333333333333');
  }

  @override
  Future<EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required UuidValue otpLoginRequestId,
    required String verificationCode,
  }) async {
    return EmailAccountOtpVerificationResult(
      token: 'otp-token-${verificationCode.trim()}',
      accountExists: true,
      allowPassword: false,
    );
  }

  @override
  Future<void> finishOtpLogin({required String otpLoginToken}) async {
    _isAuthenticated = true;
    _currentUserEmail = _pendingRegEmail ?? 'otp@wordkeep.dev';
    _authNotifier.notify();
  }

  @override
  Future<void> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) async {
    _isAuthenticated = true;
    _currentUserEmail = _pendingRegEmail ?? 'otp-new@wordkeep.dev';
    _authNotifier.notify();
  }

  @override
  String? get currentUserEmail => _isAuthenticated ? _currentUserEmail : null;

  @override
  Listenable get authListenable => _authNotifier;

  @override
  Future<UuidValue> startRegistration(String email) async {
    _pendingRegEmail = email.trim();
    return UuidValue.fromString('11111111-1111-4111-8111-111111111111');
  }

  @override
  Future<String> verifyRegistrationCode({
    required UuidValue accountRequestId,
    required String verificationCode,
  }) async {
    return 'reg-token-${verificationCode.trim()}';
  }

  @override
  Future<void> finishRegistration({
    required String registrationToken,
    required String password,
  }) async {
    _isAuthenticated = true;
    _currentUserEmail = _pendingRegEmail ?? 'newuser@wordkeep.dev';
    _pendingRegEmail = null;
    _authNotifier.notify();
  }

  @override
  Future<void> login({
    required String email,
    required String password,
  }) async {
    _isAuthenticated = true;
    _currentUserEmail = email.trim();
    _authNotifier.notify();
  }

  @override
  Future<UuidValue> startPasswordReset(String email) async {
    return UuidValue.fromString('22222222-2222-4222-8222-222222222222');
  }

  @override
  Future<String> verifyPasswordResetCode({
    required UuidValue passwordResetRequestId,
    required String verificationCode,
  }) async {
    return 'reset-token-${verificationCode.trim()}';
  }

  @override
  Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) async {}

  @override
  Future<void> signOut() async {
    _isAuthenticated = false;
    _currentUserEmail = null;
    _authNotifier.notify();
  }

  @override
  Future<WordDetails> searchWord(
    String word, {
    bool recordHistory = true,
  }) async {
    searchCalls.add((word: word, recordHistory: recordHistory));

    if (pendingSearchGate != null) {
      await pendingSearchGate!.future;
    }

    if (nextSearchError != null) {
      final err = nextSearchError!;
      nextSearchError = null;
      throw err;
    }

    final normalized = word.trim().toLowerCase();
    if (normalized.isEmpty) {
      throw WordLookupException(
        code: 'invalid_input',
        message: 'Please enter a valid English word.',
        retryable: false,
      );
    }

    final found = _catalogByWord[normalized];
    if (found == null) {
      throw WordLookupException(
        code: 'word_not_found',
        message: 'Could not find "$normalized" in the lexicon.',
        retryable: false,
      );
    }

    final materialized = _materializeDetails(found);
    if (_isAuthenticated && recordHistory) {
      _searchHistory.insert(
        0,
        SearchHistoryItem(
          id: _nextSearchHistoryId++,
          queryWord: normalized,
          searchedAt: DateTime.utc(2026, 12, 25, 12, _searchHistory.length),
          wordEntry: materialized.entry,
          isSaved: materialized.isSaved,
        ),
      );
    }
    return materialized;
  }

  @override
  Future<WordDetails> getWordById(int wordEntryId) async {
    final found = _catalogById[wordEntryId];
    if (found == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Word entry not found.',
        retryable: false,
      );
    }
    return _materializeDetails(found);
  }

  @override
  Future<WordDetails?> getWordOfTheDay() async {
    if (returnNullWordOfTheDay) return null;
    final wotd = _catalogByWord['serendipity'];
    return wotd == null ? null : _materializeDetails(wotd);
  }

  @override
  Future<SavedWordView> saveWord(
    int wordEntryId, {
    String source = 'explore',
    String? note,
  }) async {
    if (!_isAuthenticated) {
      throw _unauthorizedException();
    }
    final base = _catalogById[wordEntryId];
    if (base == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Word not found.',
        retryable: false,
      );
    }

    final existing = _savedByEntryId[wordEntryId];
    if (existing != null) {
      return SavedWordView(
        savedWord: existing,
        details: _materializeDetails(base),
      );
    }

    final now = DateTime.utc(2026, 12, 25, 14, _nextSavedWordId % 60);
    final saved = SavedWord(
      id: _nextSavedWordId++,
      authUserId: _testUserId,
      wordEntryId: wordEntryId,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      source: source,
      savedAt: now,
      updatedAt: now,
    );
    _savedByEntryId[wordEntryId] = saved;
    return SavedWordView(
      savedWord: saved,
      details: _materializeDetails(base),
    );
  }

  @override
  Future<SavedWordView> saveWordByName(
    String word, {
    String source = 'game_lab',
    String? note,
  }) async {
    saveByNameCalls.add((word: word, source: source));
    if (!_isAuthenticated) {
      throw _unauthorizedException();
    }
    final normalized = word.trim().toLowerCase();
    final found = _catalogByWord[normalized];
    if (found == null || found.entry.id == null) {
      throw WordLookupException(
        code: 'word_not_found',
        message: 'Could not find "$normalized".',
        retryable: false,
      );
    }
    return saveWord(found.entry.id!, source: source, note: note);
  }

  @override
  Future<bool> removeSavedWord(int wordEntryId) async {
    if (!_isAuthenticated) throw _unauthorizedException();
    return _savedByEntryId.remove(wordEntryId) != null;
  }

  @override
  Future<SavedWordView> updateNote(int savedWordId, String note) async {
    if (!_isAuthenticated) throw _unauthorizedException();
    final entry = _savedByEntryId.entries
        .where((e) => e.value.id == savedWordId)
        .firstOrNull;
    if (entry == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Saved word not found.',
        retryable: false,
      );
    }
    final trimmed = note.trim();
    final updated = entry.value.copyWith(
      note: trimmed.isEmpty ? null : trimmed,
      updatedAt: DateTime.utc(2026, 12, 25, 16, 0),
    );
    _savedByEntryId[entry.key] = updated;
    final details = _materializeDetails(_catalogById[entry.key]!);
    return SavedWordView(savedWord: updated, details: details);
  }

  @override
  Future<PaginatedSavedWords> getSavedWords({
    String? query,
    String? pos,
    String? source,
    String sortBy = 'newest',
    int limit = 20,
    int offset = 0,
  }) async {
    if (!_isAuthenticated) throw _unauthorizedException();

    var items = _savedByEntryId.entries.map((e) {
      final details = _materializeDetails(_catalogById[e.key]!);
      return SavedWordView(savedWord: e.value, details: details);
    }).toList();

    final q = query?.trim().toLowerCase() ?? '';
    if (q.isNotEmpty) {
      items = items.where((item) {
        final entry = item.details.entry;
        final note = item.savedWord.note?.toLowerCase() ?? '';
        return entry.word.contains(q) ||
            entry.simpleExplanation.toLowerCase().contains(q) ||
            note.contains(q);
      }).toList();
    }

    if (pos != null && pos.isNotEmpty) {
      items = items
          .where((item) => item.details.entry.primaryPos.toLowerCase() == pos)
          .toList();
    }

    if (source != null && source.isNotEmpty) {
      items = items
          .where((item) => item.savedWord.source.toLowerCase() == source)
          .toList();
    }

    items.sort((a, b) {
      return switch (sortBy) {
        'oldest' => a.savedWord.savedAt.compareTo(b.savedWord.savedAt),
        'alpha_asc' => a.details.entry.word.compareTo(b.details.entry.word),
        'alpha_desc' => b.details.entry.word.compareTo(a.details.entry.word),
        _ => b.savedWord.savedAt.compareTo(a.savedWord.savedAt),
      };
    });

    final totalCount = items.length;
    final paged = items.skip(offset).take(limit).toList(growable: false);
    return PaginatedSavedWords(
      items: paged,
      totalCount: totalCount,
      hasMore: offset + paged.length < totalCount,
    );
  }

  @override
  Future<List<SearchHistoryItem>> getSearchHistory({int limit = 30}) async {
    if (!_isAuthenticated) throw _unauthorizedException();
    return _searchHistory
        .take(limit)
        .map(
          (item) => item.copyWith(
            isSaved: _savedByEntryId.containsKey(item.wordEntry.id),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<bool> deleteSearchHistoryEntry(int historyId) async {
    if (!_isAuthenticated) throw _unauthorizedException();
    final before = _searchHistory.length;
    _searchHistory.removeWhere((row) => row.id == historyId);
    return _searchHistory.length < before;
  }

  @override
  Future<int> clearSearchHistory() async {
    if (!_isAuthenticated) throw _unauthorizedException();
    final count = _searchHistory.length;
    _searchHistory.clear();
    return count;
  }

  @override
  Future<List<ActivityCalendarDay>> getActivityCalendar({
    int? year,
    int tzOffsetMinutes = 0,
  }) async {
    if (!_isAuthenticated) throw _unauthorizedException();
    return const <ActivityCalendarDay>[];
  }

  @override
  Future<WordDetails> getRandomWord({
    List<int> excludeWordEntryIds = const <int>[],
  }) async {
    int? chosenId;
    for (var i = 0; i < _discoveryPoolIds.length; i++) {
      final idx = (_discoveryCursor + i) % _discoveryPoolIds.length;
      final candidate = _discoveryPoolIds[idx];
      if (!excludeWordEntryIds.contains(candidate)) {
        chosenId = candidate;
        _discoveryCursor = (idx + 1) % _discoveryPoolIds.length;
        break;
      }
    }
    chosenId ??=
        _discoveryPoolIds[_discoveryCursor++ % _discoveryPoolIds.length];

    final details = _materializeDetails(_catalogById[chosenId]!);
    if (_isAuthenticated) {
      _discoveryHistory.insert(
        0,
        DiscoveryHistoryItem(
          id: _nextDiscoveryHistoryId++,
          action: 'viewed',
          discoveredAt: DateTime.utc(
            2026,
            12,
            25,
            15,
            _discoveryHistory.length,
          ),
          wordEntry: details.entry,
          isSaved: details.isSaved,
        ),
      );
    }
    return details;
  }

  @override
  Future<bool> setDiscoveryAction(int wordEntryId, String action) async {
    if (!_isAuthenticated) throw _unauthorizedException();
    discoveryActionCalls.add((wordEntryId: wordEntryId, action: action));
    final base = _catalogById[wordEntryId];
    if (base == null) return false;

    final existingIdx = _discoveryHistory.indexWhere(
      (item) => item.wordEntry.id == wordEntryId,
    );
    if (existingIdx >= 0) {
      _discoveryHistory[existingIdx] = _discoveryHistory[existingIdx].copyWith(
        action: action,
        isSaved: action == 'saved'
            ? true
            : _savedByEntryId.containsKey(wordEntryId),
      );
    } else {
      _discoveryHistory.insert(
        0,
        DiscoveryHistoryItem(
          id: _nextDiscoveryHistoryId++,
          action: action,
          discoveredAt: DateTime.utc(2026, 12, 25, 15, 30),
          wordEntry: base.entry,
          isSaved: action == 'saved',
        ),
      );
    }

    if (action == 'saved') {
      await saveWord(wordEntryId, source: 'discover');
    }
    return true;
  }

  @override
  Future<List<DiscoveryHistoryItem>> getDiscoveryHistory({
    int limit = 30,
  }) async {
    if (!_isAuthenticated) throw _unauthorizedException();
    return _discoveryHistory
        .take(limit)
        .map(
          (item) => item.copyWith(
            isSaved: _savedByEntryId.containsKey(item.wordEntry.id),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<UpgradeChallengeView> getNextChallenge(
    String difficulty, {
    List<int> excludeChallengeIds = const <int>[],
  }) async {
    final pool =
        _challengesByDifficulty[difficulty] ?? _challengesByDifficulty['easy']!;
    final unseen = pool
        .where((c) => !excludeChallengeIds.contains(c.id))
        .toList();
    return unseen.isNotEmpty ? unseen.first : pool.first;
  }

  @override
  Future<QuizSubmissionResult> submitAnswer(
    int challengeId,
    String selectedOption,
  ) async {
    final key = _answerKey[challengeId]!;
    final isCorrect = selectedOption == key.correctOption;

    QuizStats? stats;
    if (_isAuthenticated) {
      _totalQuizAttempts += 1;
      if (isCorrect) {
        _correctQuizAttempts += 1;
        _currentQuizStreak += 1;
        if (_currentQuizStreak > _bestQuizStreak) {
          _bestQuizStreak = _currentQuizStreak;
        }
      } else {
        _currentQuizStreak = 0;
      }
      stats = await getQuizStats();
    }

    final challenge = _challengesByDifficulty.values
        .expand((list) => list)
        .firstWhere((c) => c.id == challengeId);

    return QuizSubmissionResult(
      isCorrect: isCorrect,
      correctOption: key.correctOption,
      explanation: key.explanation,
      powerWordPack: challenge.powerWordPack,
      stats: stats,
    );
  }

  @override
  Future<QuizStats> getQuizStats() async {
    if (!_isAuthenticated) throw _unauthorizedException();
    final accuracy = _totalQuizAttempts == 0
        ? 0.0
        : (_correctQuizAttempts / _totalQuizAttempts) * 100.0;
    return QuizStats(
      totalAttempts: _totalQuizAttempts,
      correctAttempts: _correctQuizAttempts,
      currentStreak: _currentQuizStreak,
      bestStreak: _bestQuizStreak,
      accuracyPercent: accuracy,
    );
  }

  @override
  Future<List<CheatSheetEntry>> getUpgradeCheatSheet({
    String? difficulty,
  }) async {
    if (difficulty == null || difficulty.isEmpty) {
      return List<CheatSheetEntry>.unmodifiable(_cheatSheet);
    }
    return _cheatSheet
        .where((entry) => entry.difficulty == difficulty)
        .toList(growable: false);
  }

  @override
  Future<List<Book>> listBooks() async {
    if (!_isAuthenticated) throw _unauthorizedException();
    return List<Book>.unmodifiable(_books);
  }

  @override
  Future<Book> createBook(String title, {String? author}) async {
    if (!_isAuthenticated) throw _unauthorizedException();
    final book = Book(
      id: _nextBookId++,
      authUserId: _testUserId,
      title: title.trim(),
      author: author?.trim().isEmpty == true ? null : author?.trim(),
      createdAt: DateTime.utc(2026, 12, 25, 17, 0),
    );
    _books.insert(0, book);
    return book;
  }
}

/// Builds a complete [WordDetails] fixture backed by real `hello_serverpod_client`
/// model constructors.
WordDetails buildFixtureWordDetails({
  required int id,
  required String word,
  required String displayWord,
  String? ipa,
  String? audioUrl,
  required String primaryPos,
  required String hindiMeaning,
  required String hindiTransliteration,
  required String simpleExplanation,
  required List<WordMeaningGroup> meanings,
  required List<WordRelation> synonyms,
  required List<WordRelation> antonyms,
  required List<WordRelation> easierAlternatives,
  required List<WordRelation> relatedWords,
  required List<String> examples,
  required String usageNote,
  required String toneNote,
  required String confusedWordsNote,
  String verificationStatus = 'dictionary_and_ai',
  bool isSeedWord = true,
  bool isSaved = false,
  int? savedWordId,
  String? savedNote,
  DateTime? savedAt,
  bool cacheHit = false,
  DateTime? createdAt,
}) {
  final stamp = createdAt ?? DateTime.utc(2026, 12, 20, 10, 0);
  final entry = WordEntry(
    id: id,
    word: word,
    displayWord: displayWord,
    ipa: ipa,
    audioUrl: audioUrl,
    primaryPos: primaryPos,
    hindiMeaning: hindiMeaning,
    hindiTransliteration: hindiTransliteration,
    simpleExplanation: simpleExplanation,
    meaningsJson: jsonEncode(
      meanings.map((g) => g.toJson()).toList(growable: false),
    ),
    synonymsJson: jsonEncode(
      synonyms.map((r) => r.toJson()).toList(growable: false),
    ),
    antonymsJson: jsonEncode(
      antonyms.map((r) => r.toJson()).toList(growable: false),
    ),
    easierAlternativesJson: jsonEncode(
      easierAlternatives.map((r) => r.toJson()).toList(growable: false),
    ),
    relatedWordsJson: jsonEncode(
      relatedWords.map((r) => r.toJson()).toList(growable: false),
    ),
    examplesJson: jsonEncode(examples),
    usageNote: usageNote,
    toneNote: toneNote,
    confusedWordsNote: confusedWordsNote,
    verificationStatus: verificationStatus,
    isSeedWord: isSeedWord,
    createdAt: stamp,
    updatedAt: stamp,
  );

  return WordDetails(
    entry: entry,
    meanings: meanings,
    synonyms: synonyms,
    antonyms: antonyms,
    easierAlternatives: easierAlternatives,
    relatedWords: relatedWords,
    examples: examples,
    isSaved: isSaved,
    savedWordId: savedWordId,
    savedNote: savedNote,
    savedAt: savedAt,
    cacheHit: cacheHit,
  );
}

Future<void> pumpApp(
  WidgetTester tester, {
  required FakeVocabularyRepository repository,
  required NoopPronunciationPlayer player,
  Size viewport = const Size(1440, 900),
  bool disableAnimations = false,
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: viewport,
        disableAnimations: disableAnimations,
      ),
      child: WordkeepApp(
        key: ValueKey<VocabularyRepository>(repository),
        repository: repository,
        pronunciationPlayer: player,
        forceDisableAnimations: disableAnimations ? true : null,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 150));
}

void main() {
  setUpAll(() {
    LexiconTheme.configureForTest();
  });

  testWidgets(
    'Guest immediate Explore access: renders VocabExplore, 3D LexiconHero, WOTD, and full WordDetails search',
    (tester) async {
      await runWithCleanFlutterErrors(() async {
        final repo = FakeVocabularyRepository();
        final player = NoopPronunciationPlayer();

        await pumpApp(
          tester,
          repository: repo,
          player: player,
          viewport: const Size(1440, 900),
        );

        expect(find.text('VocabExplore'), findsWidgets);
        expect(find.byType(LexiconHero), findsOneWidget);
        expect(find.text('WORD OF THE DAY'), findsOneWidget);
        expect(find.text('Serendipity'), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey<String>('explore_search_input')),
          'eloquent',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('explore_search_submit')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(WordDetailView), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(WordDetailView),
            matching: find.text('Eloquent'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(LexiconHero),
            matching: find.text('Eloquent'),
          ),
          findsOneWidget,
        );
        expect(find.text('/ˈɛl.ə.kwənt/'), findsOneWidget);
        expect(find.text('वाक्पटु और प्रभावशाली'), findsOneWidget);
        expect(find.text('vaakpatu aur prabhavshali'), findsOneWidget);
        expect(
          find.text(
            'Speaking or writing in a clear, moving, and persuasive way.',
          ),
          findsOneWidget,
        );
        expect(find.text('Meanings by Part of Speech'), findsOneWidget);
        expect(
          find.text('Fluent, expressive, and persuasive in speech.'),
          findsOneWidget,
        );
        expect(find.text('SYNONYMS'), findsOneWidget);
        expect(find.text('ANTONYMS'), findsOneWidget);
        expect(find.text('EASIER ALTERNATIVES'), findsOneWidget);
        expect(find.text('RELATED WORDS'), findsOneWidget);
        expect(find.text('“Eloquent” in Sentences'), findsOneWidget);
        expect(find.text('USAGE CONTEXT'), findsOneWidget);
        expect(find.text('TONE & REGISTER'), findsOneWidget);
        expect(find.text('CONFUSED WORDS'), findsOneWidget);
      });
    },
  );

  testWidgets(
    'Explore gracefully handles null Word of the Day without error',
    (tester) async {
      await runWithCleanFlutterErrors(() async {
        final repo = FakeVocabularyRepository(returnNullWordOfTheDay: true);
        final player = NoopPronunciationPlayer();

        await pumpApp(
          tester,
          repository: repo,
          player: player,
          viewport: const Size(1440, 900),
        );

        expect(find.text('WORD OF THE DAY'), findsNothing);
        expect(find.text('THREE-LAYER LEXICON ENGINE'), findsOneWidget);
        expect(find.byType(WordErrorCard), findsNothing);
      });
    },
  );

  testWidgets(
    'Audio pronunciation micro-state calls NoopPronunciationPlayer and clicking related word triggers lookup',
    (tester) async {
      await runWithCleanFlutterErrors(() async {
        final repo = FakeVocabularyRepository();
        final player = NoopPronunciationPlayer();

        await pumpApp(
          tester,
          repository: repo,
          player: player,
          viewport: const Size(1440, 900),
        );

        // Inspect Word of the Day (serendipity).
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('explore_wotd_button')),
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('explore_wotd_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Serendipity'), findsWidgets);
        expect(find.text('Listen'), findsOneWidget);

        // Tap pronunciation button -> calls player.play and shows micro-state.
        final audioButton = find.byKey(
          const ValueKey<String>('word_detail_audio_button'),
        );
        await tester.ensureVisible(audioButton);
        await tester.tap(audioButton);
        await tester.pump();

        expect(
          player.playedUrls,
          <String>['https://audio.wordkeep.test/serendipity.mp3'],
        );
        expect(find.text('Playing…'), findsOneWidget);

        // Let the 2200ms reset timer complete cleanly before proceeding.
        await tester.pump(const Duration(milliseconds: 2300));
        expect(find.text('Listen'), findsOneWidget);

        // Tap related word chip ('eloquent') to look it up directly.
        final relatedChip = find.text('eloquent').last;
        await tester.ensureVisible(relatedChip);
        await tester.tap(relatedChip);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(
          find.descendant(
            of: find.byType(WordDetailView),
            matching: find.text('Eloquent'),
          ),
          findsOneWidget,
        );
        expect(repo.searchCalls.last.word, 'eloquent');
      });
    },
  );

  testWidgets(
    'API failure displays WordErrorCard with Retry recovery, and empty/invalid input shows typed error',
    (tester) async {
      await runWithCleanFlutterErrors(() async {
        final repo = FakeVocabularyRepository();
        final player = NoopPronunciationPlayer();

        await pumpApp(
          tester,
          repository: repo,
          player: player,
          viewport: const Size(1440, 900),
        );

        // 1. Empty input validation.
        await tester.tap(
          find.byKey(const ValueKey<String>('explore_search_submit')),
        );
        await tester.pump();
        expect(find.byKey(const ValueKey<String>('word_error_card')), findsOne);
        expect(find.text('Enter a word'), findsOneWidget);

        // 2. Simulated upstream WordLookupException + Retry recovery.
        repo.nextSearchError = WordLookupException(
          code: 'upstream_error',
          message: 'Dictionary API timed out. Please retry.',
          retryable: true,
        );

        await tester.enterText(
          find.byKey(const ValueKey<String>('explore_search_input')),
          'lucid',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('explore_search_submit')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(WordErrorCard), findsOneWidget);
        expect(
          find.text('Dictionary API timed out. Please retry.'),
          findsOneWidget,
        );

        final retryButton = find.byKey(
          const ValueKey<String>('word_error_retry_button'),
        );
        await tester.ensureVisible(retryButton);
        await tester.tap(retryButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(WordErrorCard), findsNothing);
        expect(
          find.descendant(
            of: find.byType(WordDetailView),
            matching: find.text('Lucid'),
          ),
          findsOneWidget,
        );
        expect(find.text('/ˈluː.sɪd/'), findsOneWidget);

        // 3. Unknown gibberish word shows typed error state without crashing.
        await tester.enterText(
          find.byKey(const ValueKey<String>('explore_search_input')),
          'xqzvblorf',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('explore_search_submit')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(WordErrorCard), findsOneWidget);
        expect(
          find.text('Could not find "xqzvblorf" in the lexicon.'),
          findsOneWidget,
        );
      });
    },
  );

  testWidgets(
    'Responsive viewports (desktop 1440x900, tablet 834x1112, mobile 390x844) & reduced motion render with zero overflow errors',
    (tester) async {
      await runWithCleanFlutterErrors(() async {
        // Desktop 1440x900 -> extended NavigationRail + 3D hero stage.
        await pumpApp(
          tester,
          repository: FakeVocabularyRepository(),
          player: NoopPronunciationPlayer(),
          viewport: const Size(1440, 900),
        );
        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.text('Lexicon Atelier'), findsOneWidget);

        // Tablet 834x1112 -> compact NavigationRail, zero overflows.
        await pumpApp(
          tester,
          repository: FakeVocabularyRepository(),
          player: NoopPronunciationPlayer(),
          viewport: const Size(834, 1112),
        );
        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);

        // Mobile 390x844 -> NavigationBar + 2.5D compact hero fallback ('Go' button).
        await pumpApp(
          tester,
          repository: FakeVocabularyRepository(),
          player: NoopPronunciationPlayer(),
          viewport: const Size(390, 844),
        );
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
        expect(find.text('Go'), findsOneWidget);

        // Reduced motion (MediaQuery.disableAnimations: true) settles cleanly.
        await pumpApp(
          tester,
          repository: FakeVocabularyRepository(),
          player: NoopPronunciationPlayer(),
          viewport: const Size(390, 844),
          disableAnimations: true,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(LexiconHero), findsOneWidget);
      });
    },
  );
}
