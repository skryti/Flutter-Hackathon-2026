import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'free_dictionary_client.dart';
import 'word_json_codec.dart';

/// Structured vocabulary enrichment payload returned by [AiEnrichmentProvider].
class AiWordEnrichment {
  const AiWordEnrichment({
    required this.displayWord,
    required this.primaryPos,
    this.ipa,
    required this.hindiMeaning,
    required this.hindiTransliteration,
    required this.simpleExplanation,
    required this.meanings,
    required this.synonyms,
    required this.antonyms,
    required this.easierAlternatives,
    required this.relatedWords,
    required this.examples,
    required this.usageNote,
    required this.toneNote,
    required this.confusedWordsNote,
  });

  final String displayWord;
  final String primaryPos;
  final String? ipa;
  final String hindiMeaning;
  final String hindiTransliteration;
  final String simpleExplanation;
  final List<WordMeaningGroup> meanings;
  final List<WordRelation> synonyms;
  final List<WordRelation> antonyms;
  final List<WordRelation> easierAlternatives;
  final List<WordRelation> relatedWords;
  final List<String> examples;
  final String usageNote;
  final String toneNote;
  final String confusedWordsNote;
}

/// Structured "Upgrade Your Word" challenge returned by [AiEnrichmentProvider].
class AiUpgradeChallengePayload {
  const AiUpgradeChallengePayload({
    required this.basicWord,
    required this.contextSentence,
    required this.options,
    required this.correctOption,
    required this.explanation,
    required this.difficulty,
    required this.powerWordPack,
  });

  final String basicWord;
  final String contextSentence;
  final List<String> options;
  final String correctOption;
  final String explanation;
  final String difficulty;
  final List<PowerWordItem> powerWordPack;
}

/// Abstract AI enrichment provider (Layer 3 + Quiz generation + Discovery fallback).
abstract interface class AiEnrichmentProvider {
  /// Generates rich vocabulary metadata for [normalizedWord].
  Future<AiWordEnrichment> enrichWord(
    Session session, {
    required String normalizedWord,
    DictionaryLookupResult? dictionaryHint,
  });

  /// Generates a new "Upgrade Your Word" quiz challenge for [difficulty].
  Future<AiUpgradeChallengePayload> generateUpgradeChallenge(
    Session session, {
    required String difficulty,
    required List<String> excludeBasicWords,
  });

  /// Suggests a high-value English vocabulary word not in [excludeWords].
  Future<String> suggestDiscoveryWord(
    Session session, {
    required List<String> excludeWords,
  });
}

/// Gemini REST implementation of [AiEnrichmentProvider].
class GeminiEnrichmentProvider implements AiEnrichmentProvider {
  GeminiEnrichmentProvider({
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
    this.model = 'gemini-3.5-flash-lite',
    this.apiKeyResolver,
  }) : _injectedClient = client;

  final http.Client? _injectedClient;
  final Duration timeout;
  final String model;
  final String? Function(Session session)? apiKeyResolver;

  static final RegExp _devanagariPattern = RegExp(r'[\u0900-\u097F]');
  static final RegExp _fenceStartPattern = RegExp(
    r'^\s*```(?:json)?\s*\r?\n?',
    caseSensitive: false,
  );
  static final RegExp _fenceEndPattern = RegExp(r'\r?\n?\s*```\s*$');

  @override
  Future<AiWordEnrichment> enrichWord(
    Session session, {
    required String normalizedWord,
    DictionaryLookupResult? dictionaryHint,
  }) async {
    final apiKey = _resolveApiKey(session);
    final prompt = _buildWordEnrichmentPrompt(
      normalizedWord: normalizedWord,
      dictionaryHint: dictionaryHint,
    );

    return _executeWithSingleCorrectionRetry<AiWordEnrichment>(
      apiKey: apiKey,
      initialPrompt: prompt,
      parser: (raw) => parseAndValidateWordEnrichment(raw, normalizedWord),
      buildRetryPrompt: (previousRaw, errorMessage) =>
          '''
Your previous JSON output for the word "$normalizedWord" failed validation: $errorMessage

Fix every issue and return ONLY a valid JSON object matching the exact schema:
- Either {"validWord": false, "reason": "..."} if "$normalizedWord" is gibberish/not a real English word
- Or a complete JSON object with:
  displayWord, primaryPos, ipa, hindiMeaning (concise Devanagari <= 80 chars, 1-4 words, NO long sentences),
  hindiTransliteration (<= 80 chars), simpleExplanation,
  meanings (non-empty array of {partOfSpeech, definitions: [{definition, example}]}),
  synonyms (4 to 6 items of {word, meaning}),
  antonyms (3 to 5 items of {word, meaning}),
  easierAlternatives (2 to 5 items of {word, meaning}),
  relatedWords (4 to 6 items of {word, meaning, relationship}),
  examples (3 to 4 strings),
  usageNote, toneNote, confusedWordsNote (all non-empty strings).

Previous invalid response:
$previousRaw
''',
    );
  }

  @override
  Future<AiUpgradeChallengePayload> generateUpgradeChallenge(
    Session session, {
    required String difficulty,
    required List<String> excludeBasicWords,
  }) async {
    final normalizedDifficulty = difficulty.trim().toLowerCase();
    if (!const {'easy', 'medium', 'advanced'}.contains(normalizedDifficulty)) {
      throw WordLookupException(
        code: 'invalid_input',
        message: 'Difficulty must be easy, medium, or advanced.',
        retryable: false,
      );
    }

    final apiKey = _resolveApiKey(session);
    final prompt = _buildUpgradeChallengePrompt(
      difficulty: normalizedDifficulty,
      excludeBasicWords: excludeBasicWords,
    );

    return _executeWithSingleCorrectionRetry<AiUpgradeChallengePayload>(
      apiKey: apiKey,
      initialPrompt: prompt,
      parser: (raw) =>
          parseAndValidateUpgradeChallenge(raw, normalizedDifficulty),
      buildRetryPrompt: (previousRaw, errorMessage) =>
          '''
Your previous JSON output for an "$normalizedDifficulty" Upgrade Your Word challenge failed validation: $errorMessage

Return ONLY a valid JSON object with:
- basicWord: single common English word (not in ${jsonEncode(excludeBasicWords)})
- contextSentence: natural sentence containing ___ where the upgrade word fits
- options: array of exactly 4 distinct single/short words (including correctOption)
- correctOption: exact string matching one item in options
- explanation: clear non-empty explanation of why correctOption fits best
- difficulty: "$normalizedDifficulty"
- powerWordPack: array of 3 to 4 items, each {word, shortMeaning, hindiMeaning (Devanagari <= 80 chars), hindiTransliteration (<= 80 chars)}.

Previous invalid response:
$previousRaw
''',
    );
  }

  @override
  Future<String> suggestDiscoveryWord(
    Session session, {
    required List<String> excludeWords,
  }) async {
    final apiKey = _resolveApiKey(session);
    final excludeSample = excludeWords.take(150).toList();
    final prompt =
        '''
Suggest ONE high-value, expressive English vocabulary word (noun, verb, adjective, or adverb) suitable for an intermediate-to-advanced learner's vocabulary journal.
It MUST NOT be any of these words: ${jsonEncode(excludeSample)}.

Return ONLY valid JSON:
{"word": "<lowercase single English word>"}
''';

    return _executeWithSingleCorrectionRetry<String>(
      apiKey: apiKey,
      initialPrompt: prompt,
      parser: (raw) => parseAndValidateDiscoveryWord(raw, excludeWords),
      buildRetryPrompt: (previousRaw, errorMessage) =>
          '''
Your previous JSON response failed validation: $errorMessage
Return ONLY valid JSON: {"word": "<single lowercase English word not in excluded list>"}.
Previous response:
$previousRaw
''',
    );
  }

  String _resolveApiKey(Session session) {
    final resolved =
        apiKeyResolver?.call(session) ??
        session.serverpod.getPassword('geminiApiKey') ??
        Platform.environment['GEMINI_API_KEY'];

    final trimmed = resolved?.trim() ?? '';
    if (trimmed.isEmpty ||
        trimmed.startsWith('<') ||
        trimmed.contains('REPLACE_WITH')) {
      throw WordLookupException(
        code: 'missing_api_key',
        message: 'Gemini API key is not configured on the server.',
        retryable: false,
      );
    }
    return trimmed;
  }

  Future<T> _executeWithSingleCorrectionRetry<T>({
    required String apiKey,
    required String initialPrompt,
    required T Function(String rawText) parser,
    required String Function(String previousRaw, String errorMessage)
    buildRetryPrompt,
  }) async {
    final firstRaw = await _callGemini(apiKey: apiKey, prompt: initialPrompt);
    try {
      return parser(firstRaw);
    } on WordLookupException catch (e) {
      if (e.code != 'malformed_ai_response') {
        rethrow;
      }
      final retryPrompt = buildRetryPrompt(firstRaw, e.message);
      final retryRaw = await _callGemini(apiKey: apiKey, prompt: retryPrompt);
      try {
        return parser(retryRaw);
      } on WordLookupException catch (retryError) {
        if (retryError.code == 'malformed_ai_response') {
          rethrow;
        }
        rethrow;
      } catch (retryError) {
        throw WordLookupException(
          code: 'malformed_ai_response',
          message: 'AI response remained invalid after retry: $retryError',
          retryable: true,
        );
      }
    } catch (e) {
      final retryPrompt = buildRetryPrompt(firstRaw, e.toString());
      final retryRaw = await _callGemini(apiKey: apiKey, prompt: retryPrompt);
      try {
        return parser(retryRaw);
      } on WordLookupException {
        rethrow;
      } catch (retryError) {
        throw WordLookupException(
          code: 'malformed_ai_response',
          message: 'AI response remained invalid after retry: $retryError',
          retryable: true,
        );
      }
    }
  }

  Future<String> _callGemini({
    required String apiKey,
    required String prompt,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/'
      '${Uri.encodeComponent(model)}:generateContent?key=${Uri.encodeQueryComponent(apiKey)}',
    );

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'temperature': 0.3,
      },
    });

    final client = _injectedClient ?? http.Client();
    final ownsClient = _injectedClient == null;

    try {
      final response = await client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(timeout);

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw WordLookupException(
          code: 'missing_api_key',
          message: 'Gemini API key was rejected by the upstream service.',
          retryable: false,
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw WordLookupException(
          code: 'upstream_error',
          message:
              'Gemini service returned HTTP ${response.statusCode}. Please try again.',
          retryable: true,
        );
      }

      final dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        throw WordLookupException(
          code: 'malformed_ai_response',
          message: 'Gemini returned non-JSON HTTP response.',
          retryable: true,
        );
      }

      if (decoded is! Map) {
        throw WordLookupException(
          code: 'malformed_ai_response',
          message: 'Gemini HTTP response payload was not a JSON object.',
          retryable: true,
        );
      }

      final candidates = decoded['candidates'];
      if (candidates is! List || candidates.isEmpty) {
        throw WordLookupException(
          code: 'malformed_ai_response',
          message: 'Gemini returned no candidates.',
          retryable: true,
        );
      }

      final firstCandidate = candidates.first;
      if (firstCandidate is! Map) {
        throw WordLookupException(
          code: 'malformed_ai_response',
          message: 'Gemini candidate payload was malformed.',
          retryable: true,
        );
      }

      final content = firstCandidate['content'];
      if (content is! Map) {
        throw WordLookupException(
          code: 'malformed_ai_response',
          message: 'Gemini candidate did not include content.',
          retryable: true,
        );
      }

      final parts = content['parts'];
      if (parts is! List || parts.isEmpty) {
        throw WordLookupException(
          code: 'malformed_ai_response',
          message: 'Gemini candidate content had no parts.',
          retryable: true,
        );
      }

      final buffer = StringBuffer();
      for (final part in parts) {
        if (part is Map && part['text'] is String) {
          buffer.write(part['text'] as String);
        }
      }

      final rawText = buffer.toString().trim();
      if (rawText.isEmpty) {
        throw WordLookupException(
          code: 'malformed_ai_response',
          message: 'Gemini returned empty text output.',
          retryable: true,
        );
      }

      return rawText;
    } on TimeoutException {
      throw WordLookupException(
        code: 'upstream_error',
        message: 'Gemini request timed out. Please try again.',
        retryable: true,
      );
    } on SocketException {
      throw WordLookupException(
        code: 'upstream_error',
        message: 'Network error while reaching Gemini API. Please try again.',
        retryable: true,
      );
    } on http.ClientException {
      throw WordLookupException(
        code: 'upstream_error',
        message: 'HTTP client error while contacting Gemini API.',
        retryable: true,
      );
    } finally {
      if (ownsClient) {
        client.close();
      }
    }
  }

  /// Strips leading/trailing Markdown code fences (` ```json ... ``` `) if present.
  static String stripMarkdownCodeFences(String raw) {
    var trimmed = raw.trim();
    if (trimmed.startsWith('```')) {
      trimmed = trimmed.replaceFirst(_fenceStartPattern, '');
      trimmed = trimmed.replaceFirst(_fenceEndPattern, '');
    }
    return trimmed.trim();
  }

  /// Parses and strictly validates a Gemini word-enrichment JSON string.
  static AiWordEnrichment parseAndValidateWordEnrichment(
    String raw,
    String expectedWord,
  ) {
    final cleaned = stripMarkdownCodeFences(raw);
    final Map<String, dynamic> map = _decodeJsonObject(cleaned);

    if (map['validWord'] == false) {
      final reason = _optionalString(map['reason']);
      throw WordLookupException(
        code: 'word_not_found',
        message:
            reason ??
            'Could not recognize "$expectedWord" as a valid English word.',
        retryable: false,
      );
    }

    final displayWord = _requireNonEmptyString(
      map['displayWord'],
      'displayWord',
    );
    final primaryPos = _requireNonEmptyString(
      map['primaryPos'],
      'primaryPos',
    ).toLowerCase();
    final ipa = _optionalString(map['ipa']);

    final hindiMeaning = _requireDevanagariShort(
      map['hindiMeaning'],
      'hindiMeaning',
    );
    final hindiTransliteration = _requireMaxLengthString(
      map['hindiTransliteration'],
      'hindiTransliteration',
      maxLength: 80,
    );
    final simpleExplanation = _requireNonEmptyString(
      map['simpleExplanation'],
      'simpleExplanation',
    );

    final meanings = _parseMeanings(map['meanings']);
    if (meanings.isEmpty) {
      throw _malformed('meanings must be a non-empty array of POS groups.');
    }

    final synonyms = _parseRelations(
      map['synonyms'],
      fieldName: 'synonyms',
      minCount: 4,
      maxCount: 6,
      requireRelationship: false,
    );
    final antonyms = _parseRelations(
      map['antonyms'],
      fieldName: 'antonyms',
      minCount: 3,
      maxCount: 5,
      requireRelationship: false,
    );
    final easierAlternatives = _parseRelations(
      map['easierAlternatives'],
      fieldName: 'easierAlternatives',
      minCount: 2,
      maxCount: 5,
      requireRelationship: false,
    );
    final relatedWords = _parseRelations(
      map['relatedWords'],
      fieldName: 'relatedWords',
      minCount: 4,
      maxCount: 6,
      requireRelationship: true,
    );
    final examples = _parseExamples(map['examples']);

    final usageNote = _requireNonEmptyString(map['usageNote'], 'usageNote');
    final toneNote = _requireNonEmptyString(map['toneNote'], 'toneNote');
    final confusedWordsNote = _requireNonEmptyString(
      map['confusedWordsNote'],
      'confusedWordsNote',
    );

    return AiWordEnrichment(
      displayWord: displayWord,
      primaryPos: primaryPos,
      ipa: ipa,
      hindiMeaning: hindiMeaning,
      hindiTransliteration: hindiTransliteration,
      simpleExplanation: simpleExplanation,
      meanings: meanings,
      synonyms: synonyms,
      antonyms: antonyms,
      easierAlternatives: easierAlternatives,
      relatedWords: relatedWords,
      examples: examples,
      usageNote: usageNote,
      toneNote: toneNote,
      confusedWordsNote: confusedWordsNote,
    );
  }

  /// Parses and strictly validates a Gemini Upgrade Challenge JSON string.
  static AiUpgradeChallengePayload parseAndValidateUpgradeChallenge(
    String raw,
    String expectedDifficulty,
  ) {
    final cleaned = stripMarkdownCodeFences(raw);
    final Map<String, dynamic> map = _decodeJsonObject(cleaned);

    final basicWord = _requireNonEmptyString(map['basicWord'], 'basicWord');
    final contextSentence = _requireNonEmptyString(
      map['contextSentence'],
      'contextSentence',
    );
    final rawOptions = map['options'];
    if (rawOptions is! List) {
      throw _malformed('options must be a list of 4 strings.');
    }

    final options = <String>[];
    final seenLower = <String>{};
    for (final item in rawOptions) {
      if (item is! String) {
        throw _malformed('All options must be strings.');
      }
      final trimmed = item.trim();
      if (trimmed.isEmpty) {
        throw _malformed('Options must not contain empty strings.');
      }
      if (!seenLower.add(trimmed.toLowerCase())) {
        throw _malformed('Options must contain 4 distinct choices.');
      }
      options.add(trimmed);
    }
    if (options.length != 4) {
      throw _malformed('options must contain exactly 4 choices.');
    }

    final correctOption = _requireNonEmptyString(
      map['correctOption'],
      'correctOption',
    );
    if (!options.contains(correctOption)) {
      throw _malformed('correctOption must exactly match one of the options.');
    }

    final explanation = _requireNonEmptyString(
      map['explanation'],
      'explanation',
    );

    final difficulty = _requireNonEmptyString(
      map['difficulty'],
      'difficulty',
    ).toLowerCase();
    if (difficulty != expectedDifficulty.toLowerCase()) {
      throw _malformed(
        'difficulty "$difficulty" does not match expected "$expectedDifficulty".',
      );
    }

    final rawPack = map['powerWordPack'];
    if (rawPack is! List) {
      throw _malformed('powerWordPack must be an array of 3 to 5 items.');
    }
    final pack = <PowerWordItem>[];
    for (final rawItem in rawPack) {
      if (rawItem is! Map) {
        throw _malformed('Each powerWordPack entry must be a JSON object.');
      }
      final itemMap = Map<String, dynamic>.from(rawItem);
      final word = _requireNonEmptyString(
        itemMap['word'],
        'powerWordPack.word',
      );
      final shortMeaning = _requireNonEmptyString(
        itemMap['shortMeaning'],
        'powerWordPack.shortMeaning',
      );
      final hindiMeaning = _requireDevanagariShort(
        itemMap['hindiMeaning'],
        'powerWordPack.hindiMeaning',
      );
      final hindiTransliteration = _requireMaxLengthString(
        itemMap['hindiTransliteration'],
        'powerWordPack.hindiTransliteration',
        maxLength: 80,
      );
      pack.add(
        PowerWordItem(
          word: word,
          shortMeaning: shortMeaning,
          hindiMeaning: hindiMeaning,
          hindiTransliteration: hindiTransliteration,
        ),
      );
    }

    if (pack.length < 3 || pack.length > 5) {
      throw _malformed('powerWordPack must contain 3 to 5 items.');
    }

    return AiUpgradeChallengePayload(
      basicWord: basicWord,
      contextSentence: contextSentence,
      options: options,
      correctOption: correctOption,
      explanation: explanation,
      difficulty: difficulty,
      powerWordPack: pack,
    );
  }

  /// Parses and validates a Gemini discovery word suggestion JSON response.
  static String parseAndValidateDiscoveryWord(
    String raw,
    List<String> excludeWords,
  ) {
    final cleaned = stripMarkdownCodeFences(raw);
    final Map<String, dynamic> map = _decodeJsonObject(cleaned);
    final candidateRaw = _requireNonEmptyString(map['word'], 'word');
    final normalized = validateWordInput(candidateRaw);
    final excluded = excludeWords.map(normalizeWordInput).toSet();
    if (excluded.contains(normalized)) {
      throw _malformed('Suggested word "$normalized" is in the excluded list.');
    }
    return normalized;
  }

  static String _buildWordEnrichmentPrompt({
    required String normalizedWord,
    DictionaryLookupResult? dictionaryHint,
  }) {
    final hintBuffer = StringBuffer();
    if (dictionaryHint != null) {
      hintBuffer.writeln('Verified Free Dictionary API hint:');
      if (dictionaryHint.ipa != null) {
        hintBuffer.writeln('- IPA: ${dictionaryHint.ipa}');
      }
      if (dictionaryHint.meanings.isNotEmpty) {
        hintBuffer.writeln(
          '- POS & sample meanings: ${encodeMeanings(dictionaryHint.meanings)}',
        );
      }
    } else {
      hintBuffer.writeln(
        'No Free Dictionary API entry was found. Verify first whether "$normalizedWord" is a real English word or gibberish.',
      );
    }

    return '''
You are an expert English lexicographer and bilingual Hindi vocabulary coach for Wordkeep.
Target query: "$normalizedWord"
$hintBuffer

If "$normalizedWord" is gibberish, random letters, or not a valid English word/phrase, return ONLY:
{"validWord": false, "reason": "Brief clear explanation"}

Otherwise return ONLY a single valid JSON object (no markdown fences) with these exact fields:
{
  "validWord": true,
  "displayWord": "Canonical casing of the word",
  "primaryPos": "noun | verb | adjective | adverb | phrase",
  "ipa": "/.../",
  "hindiMeaning": "Concise Devanagari Hindi meaning, 1-4 words, <= 80 chars, NO long paragraphs",
  "hindiTransliteration": "Romanized Hindi pronunciation <= 80 chars",
  "simpleExplanation": "Beginner-friendly 1-2 sentence explanation in clear English",
  "meanings": [
    {
      "partOfSpeech": "noun",
      "definitions": [
        {"definition": "...", "example": "..."}
      ]
    }
  ],
  "synonyms": [{"word": "...", "meaning": "..."}],
  "antonyms": [{"word": "...", "meaning": "..."}],
  "easierAlternatives": [{"word": "...", "meaning": "..."}],
  "relatedWords": [{"word": "...", "meaning": "...", "relationship": "noun form | adjective form | etc."}],
  "examples": ["Sentence 1", "Sentence 2", "Sentence 3"],
  "usageNote": "Practical usage guidance",
  "toneNote": "Register and tone guidance",
  "confusedWordsNote": "Commonly confused words and how they differ"
}

Strict constraints:
- hindiMeaning MUST use Devanagari script and be <= 80 characters.
- hindiTransliteration MUST be <= 80 characters.
- synonyms MUST have 4 to 6 items.
- antonyms MUST have 3 to 5 items.
- easierAlternatives MUST have 2 to 5 items.
- relatedWords MUST have 4 to 6 items, each with a non-empty "relationship".
- examples MUST have 3 to 4 natural sentences.
- usageNote, toneNote, and confusedWordsNote MUST all be non-empty.
''';
  }

  static String _buildUpgradeChallengePrompt({
    required String difficulty,
    required List<String> excludeBasicWords,
  }) {
    final excludedSample = excludeBasicWords.take(50).toList();
    return '''
Create ONE "Upgrade Your Word" vocabulary quiz challenge at difficulty "$difficulty" for Wordkeep.
Do NOT reuse any of these basic words: ${jsonEncode(excludedSample)}.

Return ONLY a valid JSON object (no markdown fences) with exact keys:
{
  "basicWord": "common everyday word (e.g., angry, show, important)",
  "contextSentence": "Natural sentence with ___ where the upgraded word belongs",
  "options": ["upgrade_word", "distractor_1", "distractor_2", "distractor_3"],
  "correctOption": "upgrade_word",
  "explanation": "Concise explanation of why correctOption fits best and why distractors do not",
  "difficulty": "$difficulty",
  "powerWordPack": [
    {
      "word": "upgrade_word",
      "shortMeaning": "Clear short meaning",
      "hindiMeaning": "Concise Devanagari Hindi <= 80 chars",
      "hindiTransliteration": "Romanized transliteration <= 80 chars"
    }
  ]
}

Strict constraints:
- options MUST have exactly 4 distinct strings, and correctOption MUST equal one of them.
- powerWordPack MUST have 3 to 4 items.
- Every hindiMeaning MUST contain Devanagari script and be <= 80 characters.
''';
  }

  static Map<String, dynamic> _decodeJsonObject(String cleanedJson) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(cleanedJson);
    } catch (e) {
      throw _malformed('Response is not valid JSON: $e');
    }
    if (decoded is! Map) {
      throw _malformed('Top-level JSON value must be an object.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  static List<WordMeaningGroup> _parseMeanings(Object? raw) {
    if (raw is! List || raw.isEmpty) {
      throw _malformed('meanings must be a non-empty array.');
    }
    final groups = <WordMeaningGroup>[];
    for (final rawGroup in raw) {
      if (rawGroup is! Map) {
        throw _malformed('Each meaning group must be an object.');
      }
      final groupMap = Map<String, dynamic>.from(rawGroup);
      final pos = _requireNonEmptyString(
        groupMap['partOfSpeech'],
        'meanings.partOfSpeech',
      ).toLowerCase();
      final rawDefs = groupMap['definitions'];
      if (rawDefs is! List || rawDefs.isEmpty) {
        throw _malformed('Each meaning group must have non-empty definitions.');
      }
      final defs = <WordMeaningItem>[];
      for (final rawDef in rawDefs) {
        if (rawDef is! Map) {
          throw _malformed('Each definition must be an object.');
        }
        final defMap = Map<String, dynamic>.from(rawDef);
        final definition = _requireNonEmptyString(
          defMap['definition'],
          'meanings.definitions.definition',
        );
        final example = _optionalString(defMap['example']);
        defs.add(WordMeaningItem(definition: definition, example: example));
      }
      groups.add(WordMeaningGroup(partOfSpeech: pos, definitions: defs));
    }
    return groups;
  }

  static List<WordRelation> _parseRelations(
    Object? raw, {
    required String fieldName,
    required int minCount,
    required int maxCount,
    required bool requireRelationship,
  }) {
    if (raw is! List) {
      throw _malformed('$fieldName must be an array.');
    }
    final list = <WordRelation>[];
    for (final item in raw) {
      if (item is! Map) {
        throw _malformed('Each item in $fieldName must be an object.');
      }
      final map = Map<String, dynamic>.from(item);
      final word = _requireNonEmptyString(map['word'], '$fieldName.word');
      final meaning = _requireNonEmptyString(
        map['meaning'],
        '$fieldName.meaning',
      );
      final relationship = requireRelationship
          ? _requireNonEmptyString(
              map['relationship'],
              '$fieldName.relationship',
            )
          : _optionalString(map['relationship']);
      list.add(
        WordRelation(
          word: word,
          meaning: meaning,
          relationship: relationship,
        ),
      );
    }
    if (list.length < minCount || list.length > maxCount) {
      throw _malformed(
        '$fieldName must contain $minCount to $maxCount items (got ${list.length}).',
      );
    }
    return list;
  }

  static List<String> _parseExamples(Object? raw) {
    if (raw is! List) {
      throw _malformed('examples must be an array.');
    }
    final examples = <String>[];
    for (final item in raw) {
      if (item is! String || item.trim().isEmpty) {
        throw _malformed('Each example must be a non-empty string.');
      }
      examples.add(item.trim());
    }
    if (examples.length < 3 || examples.length > 4) {
      throw _malformed(
        'examples must contain 3 to 4 sentences (got ${examples.length}).',
      );
    }
    return examples;
  }

  static String _requireNonEmptyString(Object? value, String fieldName) {
    if (value is! String || value.trim().isEmpty) {
      throw _malformed('$fieldName must be a non-empty string.');
    }
    return value.trim();
  }

  static String _requireMaxLengthString(
    Object? value,
    String fieldName, {
    required int maxLength,
  }) {
    final text = _requireNonEmptyString(value, fieldName);
    if (text.length > maxLength) {
      throw _malformed(
        '$fieldName exceeds max length of $maxLength characters.',
      );
    }
    return text;
  }

  static String _requireDevanagariShort(Object? value, String fieldName) {
    final text = _requireMaxLengthString(value, fieldName, maxLength: 80);
    if (!_devanagariPattern.hasMatch(text)) {
      throw _malformed('$fieldName must contain Devanagari Hindi script.');
    }
    return text;
  }

  static String? _optionalString(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static WordLookupException _malformed(String message) {
    return WordLookupException(
      code: 'malformed_ai_response',
      message: message,
      retryable: true,
    );
  }
}
