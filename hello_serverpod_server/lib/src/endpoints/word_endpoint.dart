import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/word_json_codec.dart';
import '../services/word_lookup_service.dart';

/// Public + authenticated vocabulary lookup endpoints for Explore.
class WordEndpoint extends Endpoint {
  WordEndpoint({this.lookupService});

  /// Optional test override used by integration tests via `withServerpod`.
  static WordLookupService? testLookupServiceOverride;

  final WordLookupService? lookupService;

  WordLookupService get _resolvedLookupService =>
      lookupService ?? testLookupServiceOverride ?? WordLookupService();

  /// Looks up [word] through the 3-layer pipeline (PG cache -> Dictionary -> AI).
  ///
  /// For signed-in callers, attaches saved metadata and logs [SearchHistory]
  /// when [recordHistory] is `true`. Never touches [SavedWord] or [DiscoveryHistory].
  Future<WordDetails> searchWord(
    Session session,
    String word, {
    bool recordHistory = true,
  }) async {
    final details = await _resolvedLookupService.lookupWord(session, word);
    final entryId = details.entry.id;
    if (entryId == null) {
      return details;
    }

    final authInfo = session.authenticated;
    if (authInfo == null) {
      return details;
    }

    final authUserId = UuidValue.fromString(authInfo.userIdentifier);
    final savedWord = await SavedWord.db.findFirstRow(
      session,
      where: (t) =>
          t.authUserId.equals(authUserId) & t.wordEntryId.equals(entryId),
    );

    if (recordHistory) {
      await SearchHistory.db.insertRow(
        session,
        SearchHistory(
          authUserId: authUserId,
          wordEntryId: entryId,
          queryWord: details.entry.word,
          searchedAt: DateTime.now().toUtc(),
        ),
      );
    }

    return wordEntryToDetails(
      details.entry,
      savedWord: savedWord,
      cacheHit: details.cacheHit,
    );
  }

  /// Returns full [WordDetails] for [wordEntryId], with caller's saved metadata
  /// when authenticated.
  Future<WordDetails> getWordById(Session session, int wordEntryId) async {
    final entry = await WordEntry.db.findById(session, wordEntryId);
    if (entry == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Word entry not found.',
        retryable: false,
      );
    }

    final authInfo = session.authenticated;
    SavedWord? savedWord;
    if (authInfo != null) {
      final authUserId = UuidValue.fromString(authInfo.userIdentifier);
      savedWord = await SavedWord.db.findFirstRow(
        session,
        where: (t) =>
            t.authUserId.equals(authUserId) & t.wordEntryId.equals(wordEntryId),
      );
    }

    return wordEntryToDetails(
      entry,
      savedWord: savedWord,
      cacheHit: true,
    );
  }

  /// Idempotently seeds starter entries and deterministically returns today's
  /// featured word, or `null` gracefully if none are available.
  Future<WordDetails?> getWordOfTheDay(Session session) async {
    try {
      await _resolvedLookupService.ensureStarterWordsSeeded(session);
    } catch (_) {
      // Fall back to reading any already-persisted entries below.
    }

    var entries = await WordEntry.db.find(
      session,
      where: (t) => t.isSeedWord.equals(true),
      orderBy: (t) => t.id,
    );

    if (entries.isEmpty) {
      entries = await WordEntry.db.find(
        session,
        limit: 10,
        orderBy: (t) => t.id,
      );
    }

    if (entries.isEmpty) {
      return null;
    }

    final dayIndex = DateTime.now()
        .toUtc()
        .difference(DateTime.utc(2026, 1, 1))
        .inDays;
    final selectedIndex =
        ((dayIndex % entries.length) + entries.length) % entries.length;
    final selected = entries[selectedIndex];

    final authInfo = session.authenticated;
    SavedWord? savedWord;
    if (authInfo != null && selected.id != null) {
      final authUserId = UuidValue.fromString(authInfo.userIdentifier);
      savedWord = await SavedWord.db.findFirstRow(
        session,
        where: (t) =>
            t.authUserId.equals(authUserId) &
            t.wordEntryId.equals(selected.id!),
      );
    }

    return wordEntryToDetails(
      selected,
      savedWord: savedWord,
      cacheHit: true,
    );
  }
}
