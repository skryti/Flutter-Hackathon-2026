import 'dart:convert';

import 'package:hello_serverpod_client/hello_serverpod_client.dart';

/// Isolated, in-memory session state used exclusively when a judge or visitor
/// enters **Explore Demo Mode** from the Sign-In sheet.
///
/// Never writes to PostgreSQL, never calls authenticated endpoints with spoofed
/// credentials, and is discarded completely on **Exit Demo** or real sign-in.
class DemoSessionState {
  DemoSessionState() {
    _seedInitialData();
  }

  static final UuidValue _demoUserId = UuidValue.fromString(
    '00000000-0000-4000-8000-00000000d330',
  );

  int _nextSavedId = 9001;
  int _nextHistoryId = 9101;
  int _nextDiscoveryId = 9201;
  int _nextBookId = 9301;

  final List<SavedWordView> savedWords = <SavedWordView>[];
  final List<SearchHistoryItem> searchHistory = <SearchHistoryItem>[];
  final List<DiscoveryHistoryItem> discoveryHistory = <DiscoveryHistoryItem>[];
  final List<Book> books = <Book>[];
  final List<DateTime> _quizActivityDates = <DateTime>[];

  // Sample Game Lab progress snapshot so the dashboard feels alive immediately.
  int totalAttempts = 6;
  int correctAttempts = 5;
  int currentStreak = 3;
  int bestStreak = 4;

  QuizStats get quizStats => QuizStats(
    totalAttempts: totalAttempts,
    correctAttempts: correctAttempts,
    currentStreak: currentStreak,
    bestStreak: bestStreak,
    accuracyPercent: totalAttempts == 0
        ? 0.0
        : (correctAttempts / totalAttempts) * 100.0,
  );

  void recordQuizAttempt({required bool isCorrect}) {
    _quizActivityDates.add(DateTime.now().toUtc());
    totalAttempts += 1;
    if (isCorrect) {
      correctAttempts += 1;
      currentStreak += 1;
      if (currentStreak > bestStreak) {
        bestStreak = currentStreak;
      }
    } else {
      currentStreak = 0;
    }
  }

  /// Builds real-time GitHub-style activity calendar data for Demo Mode.
  ///
  /// [savedWords] strictly contains ONLY words saved in Collection on that
  /// local calendar day; never includes searches, views, or skips.
  List<ActivityCalendarDay> buildActivityCalendar({
    int? year,
    int tzOffsetMinutes = 0,
  }) {
    final safeOffset = Duration(minutes: tzOffsetMinutes.clamp(-840, 840));
    String toKey(DateTime dt) {
      final local = dt.toUtc().add(safeOffset);
      final y = local.year.toString().padLeft(4, '0');
      final m = local.month.toString().padLeft(2, '0');
      final d = local.day.toString().padLeft(2, '0');
      return '$y-$m-$d';
    }

    bool matchesYear(DateTime dt) {
      if (year == null) return true;
      return dt.toUtc().add(safeOffset).year == year;
    }

    final savedByDay = <String, List<CalendarSavedWord>>{};
    final searchedByDay = <String, int>{};
    final discoveryByDay = <String, int>{};
    final gameByDay = <String, int>{};
    final keys = <String>{};

    for (final item in savedWords) {
      final dt = item.savedWord.savedAt;
      if (!matchesYear(dt)) continue;
      final key = toKey(dt);
      keys.add(key);
      final entry = item.details.entry;
      savedByDay.putIfAbsent(key, () => <CalendarSavedWord>[]).add(
        CalendarSavedWord(
          wordEntryId: entry.id ?? item.savedWord.wordEntryId,
          word: entry.word,
          displayWord: entry.displayWord,
          primaryPos: entry.primaryPos,
          hindiMeaning: entry.hindiMeaning,
        ),
      );
    }

    for (final row in searchHistory) {
      if (!matchesYear(row.searchedAt)) continue;
      final key = toKey(row.searchedAt);
      keys.add(key);
      searchedByDay[key] = (searchedByDay[key] ?? 0) + 1;
    }

    for (final row in discoveryHistory) {
      if (!matchesYear(row.discoveredAt)) continue;
      final key = toKey(row.discoveredAt);
      keys.add(key);
      discoveryByDay[key] = (discoveryByDay[key] ?? 0) + 1;
    }

    for (final dt in _quizActivityDates) {
      if (!matchesYear(dt)) continue;
      final key = toKey(dt);
      keys.add(key);
      gameByDay[key] = (gameByDay[key] ?? 0) + 1;
    }

    final sorted = keys.toList()..sort();
    return sorted.map((key) {
      final savedList = savedByDay[key] ?? const <CalendarSavedWord>[];
      final searchedCount = searchedByDay[key] ?? 0;
      final discoveryCount = discoveryByDay[key] ?? 0;
      final gameCount = gameByDay[key] ?? 0;
      return ActivityCalendarDay(
        dateKey: key,
        savedCount: savedList.length,
        searchedCount: searchedCount,
        discoveryCount: discoveryCount,
        gameCount: gameCount,
        totalCount:
            savedList.length + searchedCount + discoveryCount + gameCount,
        savedWords: savedList,
      );
    }).toList(growable: false);
  }

  SavedWordView? findSavedByEntryId(int wordEntryId) {
    for (final item in savedWords) {
      if (item.details.entry.id == wordEntryId) return item;
    }
    return null;
  }

  WordDetails overlaySavedState(WordDetails details) {
    final entryId = details.entry.id;
    final saved = entryId == null ? null : findSavedByEntryId(entryId);
    if (saved == null) {
      return details.copyWith(
        isSaved: false,
        savedWordId: null,
        savedNote: null,
        savedAt: null,
      );
    }
    return details.copyWith(
      isSaved: true,
      savedWordId: saved.savedWord.id,
      savedNote: saved.savedWord.note,
      savedAt: saved.savedWord.savedAt,
    );
  }

  SavedWordView saveDetails(
    WordDetails details, {
    required String source,
    String? note,
  }) {
    final entryId = details.entry.id ?? _nextSavedId;
    final existing = findSavedByEntryId(entryId);
    if (existing != null) return existing;

    final now = DateTime.now().toUtc();
    final savedId = _nextSavedId++;
    final cleanNote = (note?.trim().isEmpty ?? true) ? null : note!.trim();
    final normalizedEntry = details.entry.id == null
        ? details.entry.copyWith(id: entryId)
        : details.entry;

    final savedWord = SavedWord(
      id: savedId,
      authUserId: _demoUserId,
      wordEntryId: entryId,
      source: source,
      note: cleanNote,
      savedAt: now,
      updatedAt: now,
    );

    final view = SavedWordView(
      savedWord: savedWord,
      details: details.copyWith(
        entry: normalizedEntry,
        isSaved: true,
        savedWordId: savedId,
        savedNote: cleanNote,
        savedAt: now,
      ),
    );
    savedWords.insert(0, view);
    _syncHistorySavedFlags(entryId, isSaved: true);
    return view;
  }

  bool removeSavedWord(int wordEntryId) {
    final before = savedWords.length;
    savedWords.removeWhere((item) => item.details.entry.id == wordEntryId);
    final removed = savedWords.length < before;
    if (removed) {
      _syncHistorySavedFlags(wordEntryId, isSaved: false);
    }
    return removed;
  }

  SavedWordView updateNote(int savedWordId, String note) {
    final index = savedWords.indexWhere((i) => i.savedWord.id == savedWordId);
    if (index < 0) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Saved demo word not found.',
        retryable: false,
      );
    }
    final cleanNote = note.trim().isEmpty ? null : note.trim();
    final current = savedWords[index];
    final updatedSaved = current.savedWord.copyWith(
      note: cleanNote,
      updatedAt: DateTime.now().toUtc(),
    );
    final updatedView = SavedWordView(
      savedWord: updatedSaved,
      details: current.details.copyWith(savedNote: cleanNote),
    );
    savedWords[index] = updatedView;
    return updatedView;
  }

  void recordSearch(WordDetails details) {
    final entry = details.entry;
    final entryId = entry.id;
    final isSaved = entryId != null && findSavedByEntryId(entryId) != null;
    searchHistory.insert(
      0,
      SearchHistoryItem(
        id: _nextHistoryId++,
        queryWord: entry.word,
        searchedAt: DateTime.now().toUtc(),
        wordEntry: entry,
        isSaved: isSaved,
      ),
    );
  }

  bool deleteSearchHistoryEntry(int historyId) {
    final before = searchHistory.length;
    searchHistory.removeWhere((row) => row.id == historyId);
    return searchHistory.length < before;
  }

  int clearSearchHistory() {
    final count = searchHistory.length;
    searchHistory.clear();
    return count;
  }

  void recordDiscoveryAction(WordEntry entry, String action) {
    final entryId = entry.id ?? -1;
    discoveryHistory.removeWhere(
      (row) => row.wordEntry.id == entryId && row.action == 'viewed',
    );
    discoveryHistory.insert(
      0,
      DiscoveryHistoryItem(
        id: _nextDiscoveryId++,
        wordEntry: entry,
        action: action,
        discoveredAt: DateTime.now().toUtc(),
        isSaved: action == 'saved' || findSavedByEntryId(entryId) != null,
      ),
    );
    if (action == 'saved') {
      final exists = savedWords.any((i) => i.details.entry.id == entryId);
      if (!exists) {
        saveDetails(
          WordDetails(
            entry: entry,
            meanings: const <WordMeaningGroup>[],
            synonyms: const <WordRelation>[],
            antonyms: const <WordRelation>[],
            easierAlternatives: const <WordRelation>[],
            relatedWords: const <WordRelation>[],
            examples: const <String>[],
            isSaved: false,
            cacheHit: true,
          ),
          source: 'discover',
        );
      }
    }
  }

  PaginatedSavedWords querySavedWords({
    String? query,
    String? pos,
    String? source,
    String sortBy = 'newest',
    int limit = 20,
    int offset = 0,
  }) {
    var list = List<SavedWordView>.of(savedWords);

    final q = query?.trim().toLowerCase() ?? '';
    if (q.isNotEmpty) {
      list = list.where((view) {
        final entry = view.details.entry;
        return entry.word.toLowerCase().contains(q) ||
            entry.displayWord.toLowerCase().contains(q) ||
            entry.simpleExplanation.toLowerCase().contains(q) ||
            entry.hindiMeaning.toLowerCase().contains(q) ||
            (view.savedWord.note?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    final p = pos?.trim().toLowerCase() ?? '';
    if (p.isNotEmpty) {
      list = list
          .where((view) => view.details.entry.primaryPos.toLowerCase() == p)
          .toList();
    }

    final s = source?.trim().toLowerCase() ?? '';
    if (s.isNotEmpty) {
      list = list
          .where((view) => view.savedWord.source.toLowerCase() == s)
          .toList();
    }

    switch (sortBy.trim().toLowerCase()) {
      case 'oldest':
        list.sort((a, b) => a.savedWord.savedAt.compareTo(b.savedWord.savedAt));
      case 'alpha_asc':
        list.sort(
          (a, b) => a.details.entry.word.compareTo(b.details.entry.word),
        );
      case 'alpha_desc':
        list.sort(
          (a, b) => b.details.entry.word.compareTo(a.details.entry.word),
        );
      default:
        list.sort((a, b) => b.savedWord.savedAt.compareTo(a.savedWord.savedAt));
    }

    final total = list.length;
    final start = offset.clamp(0, total);
    final end = (start + limit).clamp(start, total);
    final page = list.sublist(start, end);
    return PaginatedSavedWords(
      items: page,
      totalCount: total,
      hasMore: end < total,
    );
  }

  Book addBook(String title, {String? author}) {
    final now = DateTime.now().toUtc();
    final book = Book(
      id: _nextBookId++,
      authUserId: _demoUserId,
      title: title.trim(),
      author: (author?.trim().isEmpty ?? true) ? null : author!.trim(),
      createdAt: now,
    );
    books.insert(0, book);
    return book;
  }

  void _syncHistorySavedFlags(int wordEntryId, {required bool isSaved}) {
    for (var i = 0; i < searchHistory.length; i++) {
      final row = searchHistory[i];
      if (row.wordEntry.id == wordEntryId) {
        searchHistory[i] = row.copyWith(isSaved: isSaved);
      }
    }
  }

  void _seedInitialData() {
    final now = DateTime.now().toUtc();

    final serendipity = _buildDemoDetails(
      id: -101,
      word: 'serendipity',
      displayWord: 'Serendipity',
      pos: 'noun',
      ipa: '/ˌser.ənˈdɪp.ɪ.ti/',
      hindi: 'सुखद संयोग',
      translit: 'sukhad sanyog',
      simple:
          'Finding something genuinely wonderful or useful by happy accident when you were not even looking for it.',
      usage:
          'Use it in storytelling, essays, and warm everyday conversation about fortunate discoveries.',
      tone: 'Warm, reflective, and slightly literary.',
      confused: 'Luck (broad chance) vs. serendipity (a fortunate, unexpected discovery).',
      savedAt: now.subtract(const Duration(hours: 2)),
    );

    final ephemeral = _buildDemoDetails(
      id: -102,
      word: 'ephemeral',
      displayWord: 'Ephemeral',
      pos: 'adjective',
      ipa: '/ɪˈfem.ər.əl/',
      hindi: 'क्षणभंगुर',
      translit: 'kshanbhangur',
      simple: 'Lasting for only a very short time before fading away.',
      usage: 'Great for describing fleeting trends, light, seasons, or moods.',
      tone: 'Thoughtful, evocative, and slightly formal.',
      confused: 'Temporary (can last weeks) vs. ephemeral (brief and delicate).',
      savedAt: now.subtract(const Duration(days: 1)),
    );

    final eloquent = _buildDemoDetails(
      id: -103,
      word: 'eloquent',
      displayWord: 'Eloquent',
      pos: 'adjective',
      ipa: '/ˈel.ə.kwənt/',
      hindi: 'वाक्पटु',
      translit: 'vaakpatu',
      simple: 'Able to express ideas clearly, smoothly, and persuasively.',
      usage: 'Use for speakers, essays, speeches, or even expressive silence.',
      tone: 'Admiring, articulate, and polished.',
      confused: 'Talkative (speaks a lot) vs. eloquent (speaks persuasively and well).',
      savedAt: now.subtract(const Duration(days: 2)),
    );

    final lucid = _buildDemoDetails(
      id: -104,
      word: 'lucid',
      displayWord: 'Lucid',
      pos: 'adjective',
      ipa: '/ˈluː.sɪd/',
      hindi: 'स्पष्ट',
      translit: 'spasht',
      simple: 'Expressed so clearly that anyone can understand it effortlessly.',
      usage: 'Ideal for praising explanations, writing, or calm thinking.',
      tone: 'Clear, analytical, and professional.',
      confused: 'Loud (volume) vs. lucid (clarity of thought or writing).',
      savedAt: now.subtract(const Duration(days: 3)),
    );

    final resilient = _buildDemoDetails(
      id: -105,
      word: 'resilient',
      displayWord: 'Resilient',
      pos: 'adjective',
      ipa: '/rɪˈzɪl.jənt/',
      hindi: 'लचीला, जुझारू',
      translit: 'lachila, jujhaaru',
      simple: 'Quick to recover and adapt after difficulties or setbacks.',
      usage: 'Common in everyday encouragement, psychology, and leadership writing.',
      tone: 'Positive, strong, and modern.',
      confused: 'Stubborn (refuses to change) vs. resilient (adapts and bounces back).',
      savedAt: now.subtract(const Duration(days: 4)),
    );

    final pragmatic = _buildDemoDetails(
      id: -106,
      word: 'pragmatic',
      displayWord: 'Pragmatic',
      pos: 'adjective',
      ipa: '/præɡˈmæt.ɪk/',
      hindi: 'व्यावहारिक',
      translit: 'vyavaharik',
      simple:
          'Dealing with things sensibly and realistically based on what actually works.',
      usage: 'Strong choice in product reviews, teamwork, and everyday decisions.',
      tone: 'Balanced, thoughtful, and professional.',
      confused: 'Idealistic (guided by ideals) vs. pragmatic (guided by practical results).',
      savedAt: now.subtract(const Duration(days: 5)),
    );

    final candid = _buildDemoDetails(
      id: -107,
      word: 'candid',
      displayWord: 'Candid',
      pos: 'adjective',
      ipa: '/ˈkæn.dɪd/',
      hindi: 'स्पष्टवादी',
      translit: 'spashtavadi',
      simple: 'Truthful, direct, and honest—especially about something delicate.',
      usage: 'Use for open feedback, honest interviews, or unposed photography.',
      tone: 'Direct, sincere, and trustworthy.',
      confused: 'Rude (harsh/disrespectful) vs. candid (honest and respectful).',
      savedAt: now.subtract(const Duration(days: 6)),
    );

    // Seed 5 Saved Words with 2 personal notes (spread over recent dates).
    _seedSavedWithDate(
      serendipity,
      source: 'explore',
      note: 'Heard this in a bookshop story — great word for unexpected wins.',
      savedAt: now.subtract(const Duration(hours: 2)),
    );
    _seedSavedWithDate(
      ephemeral,
      source: 'discover',
      note: 'Pair with "fleeting" when describing monsoon rainbows or trends.',
      savedAt: now.subtract(const Duration(days: 1)),
    );
    _seedSavedWithDate(
      eloquent,
      source: 'game_lab',
      savedAt: now.subtract(const Duration(days: 3)),
    );
    _seedSavedWithDate(
      lucid,
      source: 'explore',
      savedAt: now.subtract(const Duration(days: 6)),
    );
    _seedSavedWithDate(
      resilient,
      source: 'discover',
      savedAt: now.subtract(const Duration(days: 11)),
    );

    // Seed sample game-play activity spread across the past ~10 weeks
    // (including active-but-zero-saved dates so judges can test that popup).
    const quizDayOffsets = <int>[
      1, 2, 2, 5, 5, 5, 8, 9, 14, 15, 19, 22, 22, 27, 31, 35, 39, 44, 48, 52,
      58, 63, 68, 72,
    ];
    for (final offset in quizDayOffsets) {
      _quizActivityDates.add(now.subtract(Duration(days: offset)));
    }

    // Seed 4 Search History entries (note: separate from Saved Words!).
    searchHistory.addAll(<SearchHistoryItem>[
      SearchHistoryItem(
        id: _nextHistoryId++,
        queryWord: 'pragmatic',
        searchedAt: now.subtract(const Duration(hours: 1)),
        wordEntry: pragmatic.entry,
        isSaved: false,
      ),
      SearchHistoryItem(
        id: _nextHistoryId++,
        queryWord: 'candid',
        searchedAt: now.subtract(const Duration(hours: 3)),
        wordEntry: candid.entry,
        isSaved: false,
      ),
      SearchHistoryItem(
        id: _nextHistoryId++,
        queryWord: 'ephemeral',
        searchedAt: now.subtract(const Duration(days: 1)),
        wordEntry: ephemeral.entry,
        isSaved: true,
      ),
      SearchHistoryItem(
        id: _nextHistoryId++,
        queryWord: 'resilient',
        searchedAt: now.subtract(const Duration(days: 2)),
        wordEntry: resilient.entry,
        isSaved: true,
      ),
    ]);

    // Seed 3 Discovery History entries.
    discoveryHistory.addAll(<DiscoveryHistoryItem>[
      DiscoveryHistoryItem(
        id: _nextDiscoveryId++,
        wordEntry: ephemeral.entry,
        action: 'saved',
        discoveredAt: now.subtract(const Duration(hours: 4)),
        isSaved: true,
      ),
      DiscoveryHistoryItem(
        id: _nextDiscoveryId++,
        wordEntry: pragmatic.entry,
        action: 'viewed',
        discoveredAt: now.subtract(const Duration(days: 1)),
        isSaved: false,
      ),
      DiscoveryHistoryItem(
        id: _nextDiscoveryId++,
        wordEntry: candid.entry,
        action: 'skipped',
        discoveredAt: now.subtract(const Duration(days: 2)),
        isSaved: false,
      ),
    ]);

    // Seed 1 Reading Companion teaser book.
    books.add(
      Book(
        id: _nextBookId++,
        authUserId: _demoUserId,
        title: 'The Art of Clear Writing',
        author: 'Sample Shelf · Demo Mode',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    );
  }

  void _seedSavedWithDate(
    WordDetails details, {
    required String source,
    String? note,
    required DateTime savedAt,
  }) {
    final view = saveDetails(details, source: source, note: note);
    final idx = savedWords.indexWhere((i) => i.savedWord.id == view.savedWord.id);
    if (idx >= 0) {
      savedWords[idx] = SavedWordView(
        savedWord: view.savedWord.copyWith(savedAt: savedAt, updatedAt: savedAt),
        details: view.details.copyWith(savedAt: savedAt),
      );
    }
  }

  WordDetails _buildDemoDetails({
    required int id,
    required String word,
    required String displayWord,
    required String pos,
    required String ipa,
    required String hindi,
    required String translit,
    required String simple,
    required String usage,
    required String tone,
    required String confused,
    required DateTime savedAt,
  }) {
    final meanings = <WordMeaningGroup>[
      WordMeaningGroup(
        partOfSpeech: pos,
        definitions: <WordMeaningItem>[
          WordMeaningItem(
            definition: simple,
            example: 'Demo example featuring "$word" in clear context.',
          ),
        ],
      ),
    ];

    final entry = WordEntry(
      id: id,
      word: word,
      displayWord: displayWord,
      primaryPos: pos,
      ipa: ipa,
      audioUrl: null,
      hindiMeaning: hindi,
      hindiTransliteration: translit,
      simpleExplanation: simple,
      meaningsJson: jsonEncode(
        meanings
            .map(
              (g) => <String, Object?>{
                'partOfSpeech': g.partOfSpeech,
                'definitions': g.definitions
                    .map(
                      (d) => <String, Object?>{
                        'definition': d.definition,
                        'example': d.example,
                      },
                    )
                    .toList(),
              },
            )
            .toList(),
      ),
      synonymsJson: '[]',
      antonymsJson: '[]',
      easierAlternativesJson: '[]',
      relatedWordsJson: '[]',
      examplesJson: '[]',
      usageNote: usage,
      toneNote: tone,
      confusedWordsNote: confused,
      verificationStatus: 'dictionary_and_ai',
      isSeedWord: true,
      createdAt: savedAt,
      updatedAt: savedAt,
    );

    return WordDetails(
      entry: entry,
      meanings: meanings,
      synonyms: const <WordRelation>[],
      antonyms: const <WordRelation>[],
      easierAlternatives: const <WordRelation>[],
      relatedWords: const <WordRelation>[],
      examples: const <String>[],
      isSaved: false,
      cacheHit: true,
    );
  }
}
