import 'package:serverpod/serverpod.dart';

import '../data/curated_discovery_seeds.dart';
import '../generated/protocol.dart';
import 'ai_enrichment_provider.dart';
import 'free_dictionary_client.dart';
import 'word_json_codec.dart';

/// Orchestrates the 3-layer hybrid word lookup pipeline:
/// 1. PostgreSQL cache (`WordEntry`)
/// 2. Free Dictionary API (`FreeDictionaryClient`)
/// 3. Gemini AI enrichment (`AiEnrichmentProvider`)
class WordLookupService {
  WordLookupService({
    FreeDictionaryClient? dictionaryClient,
    AiEnrichmentProvider? aiProvider,
  }) : _dictionaryClient = dictionaryClient ?? HttpFreeDictionaryClient(),
       _aiProvider = aiProvider ?? GeminiEnrichmentProvider();

  final FreeDictionaryClient _dictionaryClient;
  final AiEnrichmentProvider _aiProvider;

  static final Set<String> _seedWordSet = Set<String>.unmodifiable(
    CuratedDiscoverySeeds.words,
  );

  /// Resolves [rawWord] via PG cache first, then Dictionary API + AI enrichment.
  Future<WordDetails> lookupWord(
    Session session,
    String rawWord, {
    SavedWord? existingSavedWord,
  }) async {
    final normalized = validateWordInput(rawWord);

    // Layer 1: PostgreSQL cache hit — zero external calls.
    final cached = await WordEntry.db.findFirstRow(
      session,
      where: (t) => t.word.equals(normalized),
    );
    if (cached != null) {
      return wordEntryToDetails(
        cached,
        savedWord: existingSavedWord,
        cacheHit: true,
      );
    }

    // Layer 2: Free Dictionary API (gracefully returns null on 404/network/timeout).
    final dictResult = await _dictionaryClient.lookup(normalized);

    // Layer 3: AI enrichment (throws typed WordLookupException on missing key,
    // non-word, malformed response, or upstream error).
    final enrichment = await _aiProvider.enrichWord(
      session,
      normalizedWord: normalized,
      dictionaryHint: dictResult,
    );

    final resolvedIpa = _firstNonEmpty(dictResult?.ipa, enrichment.ipa);
    final resolvedAudioUrl = _firstNonEmpty(dictResult?.audioUrl, null);
    final verificationStatus = dictResult != null
        ? 'dictionary_and_ai'
        : 'ai_only';
    final now = DateTime.now().toUtc();

    final entry = WordEntry(
      word: normalized,
      displayWord: enrichment.displayWord,
      ipa: resolvedIpa,
      audioUrl: resolvedAudioUrl,
      primaryPos: enrichment.primaryPos,
      hindiMeaning: enrichment.hindiMeaning,
      hindiTransliteration: enrichment.hindiTransliteration,
      simpleExplanation: enrichment.simpleExplanation,
      meaningsJson: encodeMeanings(enrichment.meanings),
      synonymsJson: encodeRelations(enrichment.synonyms),
      antonymsJson: encodeRelations(enrichment.antonyms),
      easierAlternativesJson: encodeRelations(enrichment.easierAlternatives),
      relatedWordsJson: encodeRelations(enrichment.relatedWords),
      examplesJson: encodeExamples(enrichment.examples),
      usageNote: enrichment.usageNote,
      toneNote: enrichment.toneNote,
      confusedWordsNote: enrichment.confusedWordsNote,
      verificationStatus: verificationStatus,
      isSeedWord: _seedWordSet.contains(normalized),
      createdAt: now,
      updatedAt: now,
    );

    final persisted = await _insertOrFetchExisting(session, entry, normalized);
    return wordEntryToDetails(
      persisted,
      savedWord: existingSavedWord,
      cacheHit: false,
    );
  }

  /// Idempotently seeds missing curated starter [WordEntry] records.
  Future<void> ensureStarterWordsSeeded(Session session) async {
    final starters = CuratedDiscoverySeeds.starterWordEntries;
    if (starters.isEmpty) return;

    final starterWords = starters.map((e) => e.word).toList();
    final existing = await WordEntry.db.find(
      session,
      where: (t) => t.word.inSet(starterWords.toSet()),
    );
    final existingWords = existing.map((e) => e.word).toSet();

    final now = DateTime.now().toUtc();
    for (final starter in starters) {
      if (existingWords.contains(starter.word)) continue;
      await _insertOrFetchExisting(
        session,
        starter.copyWith(createdAt: now, updatedAt: now),
        starter.word,
      );
    }
  }

  Future<WordEntry> _insertOrFetchExisting(
    Session session,
    WordEntry entry,
    String normalizedWord,
  ) async {
    try {
      return await WordEntry.db.insertRow(session, entry);
    } catch (_) {
      final concurrent = await WordEntry.db.findFirstRow(
        session,
        where: (t) => t.word.equals(normalizedWord),
      );
      if (concurrent != null) {
        return concurrent;
      }
      rethrow;
    }
  }

  static String? _firstNonEmpty(String? primary, String? fallback) {
    final p = primary?.trim();
    if (p != null && p.isNotEmpty) return p;
    final f = fallback?.trim();
    if (f != null && f.isNotEmpty) return f;
    return null;
  }
}
