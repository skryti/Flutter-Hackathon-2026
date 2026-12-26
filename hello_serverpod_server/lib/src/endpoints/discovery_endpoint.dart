import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../data/curated_discovery_seeds.dart';
import '../generated/protocol.dart';
import '../services/ai_enrichment_provider.dart';
import '../services/word_json_codec.dart';
import '../services/word_lookup_service.dart';

/// Curated + AI-backed Discover feed and separate Discovery History endpoints.
class DiscoveryEndpoint extends Endpoint {
  DiscoveryEndpoint({
    this.lookupService,
    this.aiProvider,
  });

  /// Optional test overrides used by integration tests via `withServerpod`.
  static WordLookupService? testLookupServiceOverride;
  static AiEnrichmentProvider? testAiProviderOverride;

  final WordLookupService? lookupService;
  final AiEnrichmentProvider? aiProvider;

  static final Random _random = Random.secure();
  static const Set<String> _validActions = {'saved', 'skipped'};

  WordLookupService get _resolvedLookupService =>
      lookupService ?? testLookupServiceOverride ?? WordLookupService();

  AiEnrichmentProvider get _resolvedAiProvider =>
      aiProvider ?? testAiProviderOverride ?? GeminiEnrichmentProvider();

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

  /// Serves a random curated (or AI-suggested) word for Discover, excluding
  /// [excludeWordEntryIds] and, when signed in, all words from the caller's
  /// [SearchHistory] and [DiscoveryHistory].
  Future<WordDetails> getRandomWord(
    Session session, {
    List<int> excludeWordEntryIds = const [],
  }) async {
    final excludedNormalizedWords = <String>{};
    final excludedEntryIdSet = excludeWordEntryIds.toSet();
    final searchHistoryWords = <String>{};
    final discoveryRows = <DiscoveryHistory>[];
    final entryById = <int, WordEntry>{};

    if (excludedEntryIdSet.isNotEmpty) {
      final excludedEntries = await WordEntry.db.find(
        session,
        where: (t) => t.id.inSet(excludedEntryIdSet),
      );
      for (final entry in excludedEntries) {
        if (entry.id != null) {
          entryById[entry.id!] = entry;
        }
        excludedNormalizedWords.add(normalizeWordInput(entry.word));
      }
    }

    final authInfo = session.authenticated;
    UuidValue? authUserId;
    if (authInfo != null) {
      authUserId = UuidValue.fromString(authInfo.userIdentifier);

      final searchRows = await SearchHistory.db.find(
        session,
        where: (t) => t.authUserId.equals(authUserId),
      );
      final userDiscoveryRows = await DiscoveryHistory.db.find(
        session,
        where: (t) => t.authUserId.equals(authUserId),
        orderByList: (t) => [t.discoveredAt.asc(), t.id.asc()],
      );
      discoveryRows.addAll(userDiscoveryRows);

      final neededEntryIds = <int>{
        for (final row in searchRows) row.wordEntryId,
        for (final row in userDiscoveryRows) row.wordEntryId,
      }..removeWhere(entryById.containsKey);

      if (neededEntryIds.isNotEmpty) {
        final fetched = await WordEntry.db.find(
          session,
          where: (t) => t.id.inSet(neededEntryIds),
        );
        for (final entry in fetched) {
          if (entry.id != null) {
            entryById[entry.id!] = entry;
          }
        }
      }

      for (final row in searchRows) {
        final normalizedQuery = normalizeWordInput(row.queryWord);
        if (normalizedQuery.isNotEmpty) {
          searchHistoryWords.add(normalizedQuery);
          excludedNormalizedWords.add(normalizedQuery);
        }
        final entry = entryById[row.wordEntryId];
        if (entry != null) {
          final normalizedEntryWord = normalizeWordInput(entry.word);
          searchHistoryWords.add(normalizedEntryWord);
          excludedNormalizedWords.add(normalizedEntryWord);
        }
      }

      for (final row in userDiscoveryRows) {
        final entry = entryById[row.wordEntryId];
        if (entry != null) {
          excludedNormalizedWords.add(normalizeWordInput(entry.word));
        }
      }
    }

    final availableSeeds = <String>[];
    final seenSeedWords = <String>{};
    for (final seed in CuratedDiscoverySeeds.words) {
      final normalized = normalizeWordInput(seed);
      if (!seenSeedWords.add(normalized)) continue;
      if (!excludedNormalizedWords.contains(normalized)) {
        availableSeeds.add(normalized);
      }
    }

    late WordDetails details;
    if (availableSeeds.isNotEmpty) {
      final candidate = availableSeeds[_random.nextInt(availableSeeds.length)];
      try {
        details = await _resolvedLookupService.lookupWord(session, candidate);
      } on WordLookupException {
        // If AI/network is unavailable offline, fall back to any available
        // curated seed already cached in PostgreSQL before propagating failure.
        final cachedAvailable = await WordEntry.db.find(
          session,
          where: (t) => t.word.inSet(availableSeeds.toSet()),
        );
        if (cachedAvailable.isEmpty) {
          rethrow;
        }
        final cachedPick =
            cachedAvailable[_random.nextInt(cachedAvailable.length)];
        details = wordEntryToDetails(cachedPick, cacheHit: true);
      }
    } else {
      WordDetails? aiDetails;
      try {
        final suggested = await _resolvedAiProvider.suggestDiscoveryWord(
          session,
          excludeWords: excludedNormalizedWords.toList(),
        );
        aiDetails = await _resolvedLookupService.lookupWord(session, suggested);
      } on WordLookupException {
        aiDetails = null;
      }

      if (aiDetails != null) {
        details = aiDetails;
      } else {
        final fallbackEntry = _pickLeastRecentlySeenDiscoveryFallback(
          discoveryRows: discoveryRows,
          entryById: entryById,
          searchHistoryWords: searchHistoryWords,
          excludedEntryIds: excludedEntryIdSet,
        );
        if (fallbackEntry == null) {
          throw WordLookupException(
            code: 'upstream_error',
            message:
                'No new discovery words are available offline. Configure Gemini or try again later.',
            retryable: true,
          );
        }
        details = wordEntryToDetails(fallbackEntry, cacheHit: true);
      }
    }

    final entryId = details.entry.id;
    SavedWord? savedWord;
    if (authUserId != null && entryId != null) {
      await DiscoveryHistory.db.insertRow(
        session,
        DiscoveryHistory(
          authUserId: authUserId,
          wordEntryId: entryId,
          action: 'viewed',
          discoveredAt: DateTime.now().toUtc(),
        ),
      );

      savedWord = await SavedWord.db.findFirstRow(
        session,
        where: (t) =>
            t.authUserId.equals(authUserId) & t.wordEntryId.equals(entryId),
      );
    }

    return wordEntryToDetails(
      details.entry,
      savedWord: savedWord,
      cacheHit: details.cacheHit,
    );
  }

  WordEntry? _pickLeastRecentlySeenDiscoveryFallback({
    required List<DiscoveryHistory> discoveryRows,
    required Map<int, WordEntry> entryById,
    required Set<String> searchHistoryWords,
    required Set<int> excludedEntryIds,
  }) {
    if (discoveryRows.isEmpty) return null;

    // Keep the most recent DiscoveryHistory timestamp per wordEntryId.
    final latestByEntryId = <int, DiscoveryHistory>{};
    for (final row in discoveryRows) {
      final existing = latestByEntryId[row.wordEntryId];
      if (existing == null ||
          row.discoveredAt.isAfter(existing.discoveredAt) ||
          (row.discoveredAt.isAtSameMomentAs(existing.discoveredAt) &&
              (row.id ?? 0) > (existing.id ?? 0))) {
        latestByEntryId[row.wordEntryId] = row;
      }
    }

    final sortedEntries = latestByEntryId.values.toList()
      ..sort((a, b) {
        final cmp = a.discoveredAt.compareTo(b.discoveredAt);
        if (cmp != 0) return cmp;
        return (a.id ?? 0).compareTo(b.id ?? 0);
      });

    WordEntry? fallbackExcludingSession;
    WordEntry? fallbackAnyNonSearch;
    for (final row in sortedEntries) {
      final entry = entryById[row.wordEntryId];
      if (entry == null) continue;
      final normalized = normalizeWordInput(entry.word);
      if (searchHistoryWords.contains(normalized)) continue;

      fallbackAnyNonSearch ??= entry;
      if (!excludedEntryIds.contains(entry.id)) {
        fallbackExcludingSession = entry;
        break;
      }
    }

    return fallbackExcludingSession ?? fallbackAnyNonSearch;
  }

  /// Records `'saved'` or `'skipped'` for [wordEntryId] in [DiscoveryHistory].
  ///
  /// Updates the caller's latest `'viewed'` [DiscoveryHistory] row for that word
  /// if present (or inserts one otherwise). When [action] is `'saved'`, also
  /// idempotently saves the word into [SavedWord] with `source: 'discover'`.
  Future<bool> setDiscoveryAction(
    Session session,
    int wordEntryId,
    String action,
  ) async {
    final authUserId = _requireAuthUserId(session);
    final normalizedAction = action.trim().toLowerCase();
    if (!_validActions.contains(normalizedAction)) {
      throw WordLookupException(
        code: 'invalid_input',
        message: 'Discovery action must be saved or skipped.',
        retryable: false,
      );
    }

    final entry = await WordEntry.db.findById(session, wordEntryId);
    if (entry == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Word entry not found.',
        retryable: false,
      );
    }

    final existingViewed = await DiscoveryHistory.db.findFirstRow(
      session,
      where: (t) =>
          t.authUserId.equals(authUserId) &
          t.wordEntryId.equals(wordEntryId) &
          t.action.equals('viewed'),
      orderByList: (t) => [t.discoveredAt.desc(), t.id.desc()],
    );

    final now = DateTime.now().toUtc();
    if (existingViewed != null) {
      await DiscoveryHistory.db.updateRow(
        session,
        existingViewed.copyWith(
          action: normalizedAction,
          discoveredAt: now,
        ),
      );
    } else {
      await DiscoveryHistory.db.insertRow(
        session,
        DiscoveryHistory(
          authUserId: authUserId,
          wordEntryId: wordEntryId,
          action: normalizedAction,
          discoveredAt: now,
        ),
      );
    }

    if (normalizedAction == 'saved') {
      final existingSaved = await SavedWord.db.findFirstRow(
        session,
        where: (t) =>
            t.authUserId.equals(authUserId) & t.wordEntryId.equals(wordEntryId),
      );
      if (existingSaved == null) {
        try {
          await SavedWord.db.insertRow(
            session,
            SavedWord(
              authUserId: authUserId,
              wordEntryId: wordEntryId,
              source: 'discover',
              savedAt: now,
              updatedAt: now,
            ),
          );
        } catch (_) {
          // Concurrent insert already satisfied unique constraint.
        }
      }
    }

    return true;
  }

  /// Returns newest-first [DiscoveryHistory] items for the authenticated caller.
  Future<List<DiscoveryHistoryItem>> getDiscoveryHistory(
    Session session, {
    int limit = 30,
  }) async {
    final authUserId = _requireAuthUserId(session);
    final safeLimit = limit.clamp(1, 100);

    final historyRows = await DiscoveryHistory.db.find(
      session,
      where: (t) => t.authUserId.equals(authUserId),
      orderByList: (t) => [t.discoveredAt.desc(), t.id.desc()],
      limit: safeLimit,
    );
    if (historyRows.isEmpty) {
      return const [];
    }

    final entryIds = historyRows.map((h) => h.wordEntryId).toSet();
    final entries = await WordEntry.db.find(
      session,
      where: (t) => t.id.inSet(entryIds),
    );
    final entryById = <int, WordEntry>{
      for (final e in entries)
        if (e.id != null) e.id!: e,
    };

    final savedRows = await SavedWord.db.find(
      session,
      where: (t) =>
          t.authUserId.equals(authUserId) & t.wordEntryId.inSet(entryIds),
    );
    final savedEntryIds = savedRows.map((s) => s.wordEntryId).toSet();

    final items = <DiscoveryHistoryItem>[];
    for (final row in historyRows) {
      final entry = entryById[row.wordEntryId];
      if (entry == null || row.id == null) continue;
      items.add(
        DiscoveryHistoryItem(
          id: row.id!,
          action: row.action,
          discoveredAt: row.discoveredAt,
          wordEntry: entry,
          isSaved: savedEntryIds.contains(row.wordEntryId),
        ),
      );
    }
    return items;
  }
}
