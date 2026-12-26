import 'dart:convert';

import '../generated/protocol.dart';

/// Normalizes a raw vocabulary word input by trimming whitespace and lowercasing.
String normalizeWordInput(String raw) {
  return raw.trim().toLowerCase();
}

final RegExp _validWordPattern = RegExp(r"^[a-z][a-z\s\-']*$");
final RegExp _hasLetterPattern = RegExp(r'[a-z]');
final RegExp _whitespaceCollapsePattern = RegExp(r'\s+');

/// Normalizes, collapses internal whitespace, and validates a vocabulary word.
///
/// Throws [WordLookupException] with `code: 'invalid_input'` when the input is
/// empty, exceeds 64 characters, or contains non-word characters.
String validateWordInput(String raw) {
  final normalized = normalizeWordInput(
    raw,
  ).replaceAll(_whitespaceCollapsePattern, ' ');

  if (normalized.isEmpty) {
    throw WordLookupException(
      code: 'invalid_input',
      message: 'Please enter a word to look up.',
      retryable: false,
    );
  }

  if (normalized.length > 64) {
    throw WordLookupException(
      code: 'invalid_input',
      message: 'Word queries must be 64 characters or fewer.',
      retryable: false,
    );
  }

  if (!_validWordPattern.hasMatch(normalized) ||
      !_hasLetterPattern.hasMatch(normalized)) {
    throw WordLookupException(
      code: 'invalid_input',
      message:
          'Please enter a valid English word using letters, spaces, hyphens, or apostrophes.',
      retryable: false,
    );
  }

  return normalized;
}

/// Encodes a list of [WordMeaningGroup] objects to a JSON string.
String encodeMeanings(List<WordMeaningGroup> meanings) {
  return jsonEncode(
    meanings
        .map(
          (group) => <String, dynamic>{
            'partOfSpeech': group.partOfSpeech,
            'definitions': group.definitions
                .map(
                  (item) => <String, dynamic>{
                    'definition': item.definition,
                    if (item.example != null && item.example!.trim().isNotEmpty)
                      'example': item.example,
                  },
                )
                .toList(),
          },
        )
        .toList(),
  );
}

/// Decodes a JSON array string into a list of [WordMeaningGroup] objects.
List<WordMeaningGroup> decodeMeanings(String rawJson) {
  final decoded = _tryDecodeJsonList(rawJson);
  final result = <WordMeaningGroup>[];

  for (final item in decoded) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final partOfSpeech = _readNonEmptyString(map['partOfSpeech']) ?? 'noun';
    final rawDefinitions = map['definitions'];
    if (rawDefinitions is! List) continue;

    final definitions = <WordMeaningItem>[];
    for (final rawDef in rawDefinitions) {
      if (rawDef is! Map) continue;
      final defMap = Map<String, dynamic>.from(rawDef);
      final definition = _readNonEmptyString(defMap['definition']);
      if (definition == null) continue;
      final example = _readNonEmptyString(defMap['example']);
      definitions.add(
        WordMeaningItem(
          definition: definition,
          example: example,
        ),
      );
    }

    if (definitions.isNotEmpty) {
      result.add(
        WordMeaningGroup(
          partOfSpeech: partOfSpeech,
          definitions: definitions,
        ),
      );
    }
  }

  return result;
}

/// Encodes a list of [WordRelation] objects to a JSON string.
String encodeRelations(List<WordRelation> relations) {
  return jsonEncode(
    relations
        .map(
          (rel) => <String, dynamic>{
            'word': rel.word,
            'meaning': rel.meaning,
            if (rel.relationship != null && rel.relationship!.trim().isNotEmpty)
              'relationship': rel.relationship,
          },
        )
        .toList(),
  );
}

/// Decodes a JSON array string into a list of [WordRelation] objects.
List<WordRelation> decodeRelations(String rawJson) {
  final decoded = _tryDecodeJsonList(rawJson);
  final result = <WordRelation>[];

  for (final item in decoded) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final word = _readNonEmptyString(map['word']);
    final meaning = _readNonEmptyString(map['meaning']);
    if (word == null || meaning == null) continue;
    final relationship = _readNonEmptyString(map['relationship']);
    result.add(
      WordRelation(
        word: word,
        meaning: meaning,
        relationship: relationship,
      ),
    );
  }

  return result;
}

/// Encodes a list of example sentences to a JSON string.
String encodeExamples(List<String> examples) {
  return jsonEncode(examples);
}

/// Decodes a JSON array string into a list of non-empty example sentences.
List<String> decodeExamples(String rawJson) {
  return _decodeStringList(rawJson);
}

/// Encodes quiz challenge options to a JSON string.
String encodeOptions(List<String> options) {
  return jsonEncode(options);
}

/// Decodes quiz challenge options from a JSON array string.
List<String> decodeOptions(String rawJson) {
  return _decodeStringList(rawJson);
}

/// Encodes a list of [PowerWordItem] objects to a JSON string.
String encodePowerWordPack(List<PowerWordItem> items) {
  return jsonEncode(
    items
        .map(
          (item) => <String, dynamic>{
            'word': item.word,
            'shortMeaning': item.shortMeaning,
            'hindiMeaning': item.hindiMeaning,
            'hindiTransliteration': item.hindiTransliteration,
          },
        )
        .toList(),
  );
}

/// Decodes a JSON array string into a list of [PowerWordItem] objects.
List<PowerWordItem> decodePowerWordPack(String rawJson) {
  final decoded = _tryDecodeJsonList(rawJson);
  final result = <PowerWordItem>[];

  for (final item in decoded) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final word = _readNonEmptyString(map['word']);
    final shortMeaning = _readNonEmptyString(map['shortMeaning']);
    final hindiMeaning = _readNonEmptyString(map['hindiMeaning']);
    final hindiTransliteration = _readNonEmptyString(
      map['hindiTransliteration'],
    );
    if (word == null ||
        shortMeaning == null ||
        hindiMeaning == null ||
        hindiTransliteration == null) {
      continue;
    }
    result.add(
      PowerWordItem(
        word: word,
        shortMeaning: shortMeaning,
        hindiMeaning: hindiMeaning,
        hindiTransliteration: hindiTransliteration,
      ),
    );
  }

  return result;
}

/// Converts a persisted [WordEntry] (and optional [SavedWord]) into [WordDetails].
WordDetails wordEntryToDetails(
  WordEntry entry, {
  SavedWord? savedWord,
  bool cacheHit = false,
}) {
  return WordDetails(
    entry: entry,
    meanings: decodeMeanings(entry.meaningsJson),
    synonyms: decodeRelations(entry.synonymsJson),
    antonyms: decodeRelations(entry.antonymsJson),
    easierAlternatives: decodeRelations(entry.easierAlternativesJson),
    relatedWords: decodeRelations(entry.relatedWordsJson),
    examples: decodeExamples(entry.examplesJson),
    isSaved: savedWord != null,
    savedWordId: savedWord?.id,
    savedNote: savedWord?.note,
    savedAt: savedWord?.savedAt,
    cacheHit: cacheHit,
  );
}

/// Converts a persisted [UpgradeChallenge] into a client-safe [UpgradeChallengeView].
UpgradeChallengeView upgradeChallengeToView(UpgradeChallenge challenge) {
  final id = challenge.id;
  if (id == null) {
    throw StateError('UpgradeChallenge must have a persisted id.');
  }
  return UpgradeChallengeView(
    id: id,
    basicWord: challenge.basicWord,
    contextSentence: challenge.contextSentence,
    options: decodeOptions(challenge.optionsJson),
    difficulty: challenge.difficulty,
    powerWordPack: decodePowerWordPack(challenge.powerWordPackJson),
  );
}

List<dynamic> _tryDecodeJsonList(String rawJson) {
  if (rawJson.trim().isEmpty) return const [];
  try {
    final decoded = jsonDecode(rawJson);
    if (decoded is List) return decoded;
    return const [];
  } catch (_) {
    return const [];
  }
}

List<String> _decodeStringList(String rawJson) {
  final decoded = _tryDecodeJsonList(rawJson);
  final result = <String>[];
  for (final item in decoded) {
    final str = _readNonEmptyString(item);
    if (str != null) {
      result.add(str);
    }
  }
  return result;
}

String? _readNonEmptyString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
