import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/word_json_codec.dart';
import '../services/word_lookup_service.dart';

/// Authenticated personal collection and search history endpoints.
class CollectionEndpoint extends Endpoint {
  CollectionEndpoint({this.lookupService});

  /// Optional test override used by integration tests via `withServerpod`.
  static WordLookupService? testLookupServiceOverride;

  final WordLookupService? lookupService;

  static const Set<String> _validSources = {'explore', 'discover', 'game_lab'};

  @override
  bool get requireLogin => true;

  WordLookupService get _resolvedLookupService =>
      lookupService ?? testLookupServiceOverride ?? WordLookupService();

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

  String _validateSource(String source) {
    final normalized = source.trim().toLowerCase();
    if (!_validSources.contains(normalized)) {
      throw WordLookupException(
        code: 'invalid_input',
        message: 'Source must be one of: explore, discover, game_lab.',
        retryable: false,
      );
    }
    return normalized;
  }

  /// Idempotently saves [wordEntryId] into the caller's personal collection.
  Future<SavedWordView> saveWord(
    Session session,
    int wordEntryId, {
    String source = 'explore',
    String? note,
  }) async {
    final authUserId = _requireAuthUserId(session);
    final normalizedSource = _validateSource(source);

    final entry = await WordEntry.db.findById(session, wordEntryId);
    if (entry == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Word entry not found.',
        retryable: false,
      );
    }

    final existing = await SavedWord.db.findFirstRow(
      session,
      where: (t) =>
          t.authUserId.equals(authUserId) & t.wordEntryId.equals(wordEntryId),
    );
    if (existing != null) {
      return SavedWordView(
        savedWord: existing,
        details: wordEntryToDetails(entry, savedWord: existing, cacheHit: true),
      );
    }

    final trimmedNote = note?.trim();
    final cleanNote = (trimmedNote == null || trimmedNote.isEmpty)
        ? null
        : trimmedNote;
    final now = DateTime.now().toUtc();

    final toInsert = SavedWord(
      authUserId: authUserId,
      wordEntryId: wordEntryId,
      note: cleanNote,
      source: normalizedSource,
      savedAt: now,
      updatedAt: now,
    );

    late final SavedWord saved;
    try {
      saved = await SavedWord.db.insertRow(session, toInsert);
    } catch (_) {
      final concurrent = await SavedWord.db.findFirstRow(
        session,
        where: (t) =>
            t.authUserId.equals(authUserId) & t.wordEntryId.equals(wordEntryId),
      );
      if (concurrent != null) {
        return SavedWordView(
          savedWord: concurrent,
          details: wordEntryToDetails(
            entry,
            savedWord: concurrent,
            cacheHit: true,
          ),
        );
      }
      rethrow;
    }

    return SavedWordView(
      savedWord: saved,
      details: wordEntryToDetails(entry, savedWord: saved, cacheHit: true),
    );
  }

  /// Resolves [word] without writing [SearchHistory], then idempotently saves it.
  Future<SavedWordView> saveWordByName(
    Session session,
    String word, {
    String source = 'game_lab',
    String? note,
  }) async {
    _requireAuthUserId(session);
    final normalizedSource = _validateSource(source);

    final details = await _resolvedLookupService.lookupWord(session, word);
    final entryId = details.entry.id;
    if (entryId == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Resolved word entry could not be persisted.',
        retryable: true,
      );
    }

    return saveWord(
      session,
      entryId,
      source: normalizedSource,
      note: note,
    );
  }

  /// Removes [wordEntryId] from the caller's saved collection.
  Future<bool> removeSavedWord(Session session, int wordEntryId) async {
    final authUserId = _requireAuthUserId(session);
    final deleted = await SavedWord.db.deleteWhere(
      session,
      where: (t) =>
          t.authUserId.equals(authUserId) & t.wordEntryId.equals(wordEntryId),
    );
    return deleted.isNotEmpty;
  }

  /// Updates the personal note on [savedWordId] after verifying caller ownership.
  Future<SavedWordView> updateNote(
    Session session,
    int savedWordId,
    String note,
  ) async {
    final authUserId = _requireAuthUserId(session);
    final existing = await SavedWord.db.findById(session, savedWordId);
    if (existing == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Saved word not found.',
        retryable: false,
      );
    }
    if (existing.authUserId != authUserId) {
      throw WordLookupException(
        code: 'forbidden',
        message: 'You do not have permission to edit this saved word.',
        retryable: false,
      );
    }

    final trimmed = note.trim();
    final cleanNote = trimmed.isEmpty ? null : trimmed;

    final updated = await SavedWord.db.updateRow(
      session,
      existing.copyWith(
        note: cleanNote,
        updatedAt: DateTime.now().toUtc(),
      ),
    );

    final entry = await WordEntry.db.findById(session, updated.wordEntryId);
    if (entry == null) {
      throw WordLookupException(
        code: 'not_found',
        message: 'Associated word entry not found.',
        retryable: false,
      );
    }

    return SavedWordView(
      savedWord: updated,
      details: wordEntryToDetails(entry, savedWord: updated, cacheHit: true),
    );
  }

  /// Queries the caller's saved words with PostgreSQL JOIN filtering, sorting,
  /// and offset pagination.
  Future<PaginatedSavedWords> getSavedWords(
    Session session, {
    String? query,
    String? pos,
    String? source,
    String sortBy = 'newest',
    int limit = 20,
    int offset = 0,
  }) async {
    final authUserId = _requireAuthUserId(session);
    final safeLimit = limit.clamp(1, 50);
    final safeOffset = offset < 0 ? 0 : offset;

    final conditions = <String>['s."authUserId" = CAST(@authUserId AS uuid)'];
    final params = <String, Object?>{
      'authUserId': authUserId.uuid,
    };

    final trimmedQuery = query?.trim();
    if (trimmedQuery != null && trimmedQuery.isNotEmpty) {
      final escaped = trimmedQuery
          .replaceAll(r'\', r'\\')
          .replaceAll('%', r'\%')
          .replaceAll('_', r'\_');
      params['queryPattern'] = '%$escaped%';
      conditions.add(
        r'''(w."word" ILIKE @queryPattern ESCAPE '\' OR w."displayWord" ILIKE @queryPattern ESCAPE '\' OR w."simpleExplanation" ILIKE @queryPattern ESCAPE '\' OR COALESCE(s."note", '') ILIKE @queryPattern ESCAPE '\')''',
      );
    }

    final trimmedPos = pos?.trim();
    if (trimmedPos != null && trimmedPos.isNotEmpty) {
      params['pos'] = trimmedPos;
      conditions.add('LOWER(w."primaryPos") = LOWER(@pos)');
    }

    final trimmedSource = source?.trim().toLowerCase();
    if (trimmedSource != null && trimmedSource.isNotEmpty) {
      params['source'] = trimmedSource;
      conditions.add('s."source" = @source');
    }

    final whereClause = conditions.join(' AND ');
    final orderByClause = switch (sortBy.trim().toLowerCase()) {
      'oldest' => 's."savedAt" ASC, s."id" ASC',
      'alpha_asc' => 'w."word" ASC, s."id" DESC',
      'alpha_desc' => 'w."word" DESC, s."id" DESC',
      _ => 's."savedAt" DESC, s."id" DESC',
    };

    final countResult = await session.db.unsafeQuery(
      '''
      SELECT COUNT(*)::bigint AS total_count
      FROM "saved_word" s
      INNER JOIN "word_entry" w ON w."id" = s."wordEntryId"
      WHERE $whereClause
      ''',
      parameters: QueryParameters.named(params),
    );

    final totalCount = countResult.isEmpty
        ? 0
        : ((countResult.first.toColumnMap()['total_count'] as num?)?.toInt() ??
              0);

    if (totalCount == 0 || safeOffset >= totalCount) {
      return PaginatedSavedWords(
        items: const [],
        totalCount: totalCount,
        hasMore: false,
      );
    }

    final dataParams = <String, Object?>{
      ...params,
      'limit': safeLimit,
      'offset': safeOffset,
    };

    final idRows = await session.db.unsafeQuery(
      '''
      SELECT s."id" AS saved_id, s."wordEntryId" AS word_entry_id
      FROM "saved_word" s
      INNER JOIN "word_entry" w ON w."id" = s."wordEntryId"
      WHERE $whereClause
      ORDER BY $orderByClause
      LIMIT @limit OFFSET @offset
      ''',
      parameters: QueryParameters.named(dataParams),
    );

    if (idRows.isEmpty) {
      return PaginatedSavedWords(
        items: const [],
        totalCount: totalCount,
        hasMore: false,
      );
    }

    final orderedPairs = <(int savedId, int wordEntryId)>[];
    final savedIds = <int>{};
    final entryIds = <int>{};
    for (final row in idRows) {
      final map = row.toColumnMap();
      final savedId = (map['saved_id'] as num).toInt();
      final wordEntryId = (map['word_entry_id'] as num).toInt();
      orderedPairs.add((savedId, wordEntryId));
      savedIds.add(savedId);
      entryIds.add(wordEntryId);
    }

    final savedRows = await SavedWord.db.find(
      session,
      where: (t) => t.id.inSet(savedIds),
    );
    final entryRows = await WordEntry.db.find(
      session,
      where: (t) => t.id.inSet(entryIds),
    );

    final savedById = <int, SavedWord>{
      for (final row in savedRows)
        if (row.id != null) row.id!: row,
    };
    final entryById = <int, WordEntry>{
      for (final row in entryRows)
        if (row.id != null) row.id!: row,
    };

    final items = <SavedWordView>[];
    for (final (savedId, wordEntryId) in orderedPairs) {
      final savedWord = savedById[savedId];
      final entry = entryById[wordEntryId];
      if (savedWord == null || entry == null) continue;
      items.add(
        SavedWordView(
          savedWord: savedWord,
          details: wordEntryToDetails(
            entry,
            savedWord: savedWord,
            cacheHit: true,
          ),
        ),
      );
    }

    final hasMore = (safeOffset + items.length) < totalCount;
    return PaginatedSavedWords(
      items: items,
      totalCount: totalCount,
      hasMore: hasMore,
    );
  }

  /// Returns chronological newest-first [SearchHistory] items for the caller.
  Future<List<SearchHistoryItem>> getSearchHistory(
    Session session, {
    int limit = 30,
  }) async {
    final authUserId = _requireAuthUserId(session);
    final safeLimit = limit.clamp(1, 100);

    final historyRows = await SearchHistory.db.find(
      session,
      where: (t) => t.authUserId.equals(authUserId),
      orderByList: (t) => [t.searchedAt.desc(), t.id.desc()],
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

    final items = <SearchHistoryItem>[];
    for (final row in historyRows) {
      final entry = entryById[row.wordEntryId];
      if (entry == null || row.id == null) continue;
      items.add(
        SearchHistoryItem(
          id: row.id!,
          queryWord: row.queryWord,
          searchedAt: row.searchedAt,
          wordEntry: entry,
          isSaved: savedEntryIds.contains(row.wordEntryId),
        ),
      );
    }
    return items;
  }

  /// Deletes a single [SearchHistory] row owned by the caller without touching
  /// [SavedWord] or [DiscoveryHistory].
  Future<bool> deleteSearchHistoryEntry(
    Session session,
    int historyId,
  ) async {
    final authUserId = _requireAuthUserId(session);
    final deleted = await SearchHistory.db.deleteWhere(
      session,
      where: (t) => t.authUserId.equals(authUserId) & t.id.equals(historyId),
    );
    return deleted.isNotEmpty;
  }

  /// Deletes all [SearchHistory] rows for the caller without touching
  /// [SavedWord] or [DiscoveryHistory].
  Future<int> clearSearchHistory(Session session) async {
    final authUserId = _requireAuthUserId(session);
    final deleted = await SearchHistory.db.deleteWhere(
      session,
      where: (t) => t.authUserId.equals(authUserId),
    );
    return deleted.length;
  }
}
