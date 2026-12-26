import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../generated/protocol.dart';

/// Structured lexical metadata extracted from the Free Dictionary API.
class DictionaryLookupResult {
  const DictionaryLookupResult({
    required this.word,
    this.ipa,
    this.audioUrl,
    required this.meanings,
  });

  final String word;
  final String? ipa;
  final String? audioUrl;
  final List<WordMeaningGroup> meanings;
}

/// Abstract client for looking up dictionary metadata (Layer 2).
abstract interface class FreeDictionaryClient {
  /// Fetches dictionary entry metadata for a normalized word, or returns `null`
  /// if not found or unavailable.
  Future<DictionaryLookupResult?> lookup(String normalizedWord);
}

/// HTTP implementation of [FreeDictionaryClient] backed by dictionaryapi.dev.
class HttpFreeDictionaryClient implements FreeDictionaryClient {
  HttpFreeDictionaryClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 8),
  }) : _injectedClient = client;

  final http.Client? _injectedClient;
  final Duration timeout;

  @override
  Future<DictionaryLookupResult?> lookup(String normalizedWord) async {
    final trimmed = normalizedWord.trim().toLowerCase();
    if (trimmed.isEmpty) return null;

    final uri = Uri.parse(
      'https://api.dictionaryapi.dev/api/v2/entries/en/${Uri.encodeComponent(trimmed)}',
    );

    final client = _injectedClient ?? http.Client();
    final ownsClient = _injectedClient == null;

    try {
      final response = await client
          .get(
            uri,
            headers: const {'Accept': 'application/json'},
          )
          .timeout(timeout);

      if (response.statusCode != 200) {
        return null;
      }

      return parseResponseBody(response.body, fallbackWord: trimmed);
    } on TimeoutException {
      return null;
    } on SocketException {
      return null;
    } on http.ClientException {
      return null;
    } on FormatException {
      return null;
    } catch (_) {
      return null;
    } finally {
      if (ownsClient) {
        client.close();
      }
    }
  }

  /// Parses raw JSON returned by dictionaryapi.dev into [DictionaryLookupResult].
  /// Returns `null` when the payload is malformed or contains no usable entries.
  static DictionaryLookupResult? parseResponseBody(
    String rawBody, {
    required String fallbackWord,
  }) {
    if (rawBody.trim().isEmpty) return null;

    final dynamic decoded;
    try {
      decoded = jsonDecode(rawBody);
    } catch (_) {
      return null;
    }

    if (decoded is! List || decoded.isEmpty) {
      return null;
    }

    String? resolvedWord;
    String? ipa;
    String? audioUrl;
    final meaningsByPos = <String, List<WordMeaningItem>>{};
    final posOrder = <String>[];

    for (final rawEntry in decoded) {
      if (rawEntry is! Map) continue;
      final entry = Map<String, dynamic>.from(rawEntry);

      resolvedWord ??= _nonEmpty(entry['word'])?.toLowerCase();
      ipa ??= _nonEmpty(entry['phonetic']);

      final rawPhonetics = entry['phonetics'];
      if (rawPhonetics is List) {
        for (final rawPhonetic in rawPhonetics) {
          if (rawPhonetic is! Map) continue;
          final phonetic = Map<String, dynamic>.from(rawPhonetic);
          ipa ??= _nonEmpty(phonetic['text']);
          final candidateAudio = _normalizeAudioUrl(
            _nonEmpty(phonetic['audio']),
          );
          if (audioUrl == null && candidateAudio != null) {
            audioUrl = candidateAudio;
          }
        }
      }

      final rawMeanings = entry['meanings'];
      if (rawMeanings is List) {
        for (final rawMeaning in rawMeanings) {
          if (rawMeaning is! Map) continue;
          final meaning = Map<String, dynamic>.from(rawMeaning);
          final pos = _nonEmpty(meaning['partOfSpeech'])?.toLowerCase();
          final rawDefinitions = meaning['definitions'];
          if (pos == null || rawDefinitions is! List) continue;

          final targetList = meaningsByPos.putIfAbsent(pos, () {
            posOrder.add(pos);
            return <WordMeaningItem>[];
          });

          for (final rawDef in rawDefinitions) {
            if (rawDef is! Map) continue;
            final defMap = Map<String, dynamic>.from(rawDef);
            final definition = _nonEmpty(defMap['definition']);
            if (definition == null) continue;
            final example = _nonEmpty(defMap['example']);
            final alreadyExists = targetList.any(
              (existing) => existing.definition == definition,
            );
            if (!alreadyExists) {
              targetList.add(
                WordMeaningItem(
                  definition: definition,
                  example: example,
                ),
              );
            }
          }
        }
      }
    }

    final meanings = <WordMeaningGroup>[];
    for (final pos in posOrder) {
      final defs = meaningsByPos[pos];
      if (defs != null && defs.isNotEmpty) {
        meanings.add(
          WordMeaningGroup(
            partOfSpeech: pos,
            definitions: defs,
          ),
        );
      }
    }

    if (meanings.isEmpty && ipa == null && audioUrl == null) {
      return null;
    }

    return DictionaryLookupResult(
      word: resolvedWord ?? fallbackWord,
      ipa: ipa,
      audioUrl: audioUrl,
      meanings: meanings,
    );
  }

  static String? _normalizeAudioUrl(String? rawUrl) {
    if (rawUrl == null) return null;
    var url = rawUrl.trim();
    if (url.isEmpty) return null;
    if (url.startsWith('//')) {
      url = 'https:$url';
    } else if (url.startsWith('http://')) {
      url = 'https://${url.substring(7)}';
    }
    if (!url.startsWith('https://')) {
      return null;
    }
    return url;
  }

  static String? _nonEmpty(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
