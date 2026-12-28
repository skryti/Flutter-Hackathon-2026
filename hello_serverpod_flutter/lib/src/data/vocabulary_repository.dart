import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';
// ignore: depend_on_referenced_packages
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'demo_session_data.dart';

/// Abstraction over Wordkeep's authentication, word lookup, collection,
/// discovery, quiz, and reading-companion backend operations.
///
/// Production uses [ServerpodVocabularyRepository] backed by the generated
/// Serverpod [Client]. Widget tests can inject a deterministic in-memory fake
/// without opening network sockets.
abstract interface class VocabularyRepository {
  bool get isAuthenticated;
  bool get isDemoMode;
  bool get isLocalDevServer;
  String? get currentUserEmail;
  Listenable get authListenable;

  void enterDemoMode();
  void exitDemoMode();

  Future<UuidValue> startRegistration(String email);
  Future<String> verifyRegistrationCode({
    required UuidValue accountRequestId,
    required String verificationCode,
  });
  Future<void> finishRegistration({
    required String registrationToken,
    required String password,
  });
  Future<UuidValue> startOtpLogin(String email);
  Future<EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required UuidValue otpLoginRequestId,
    required String verificationCode,
  });
  Future<void> finishOtpLogin({
    required String otpLoginToken,
  });
  Future<void> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  });
  Future<void> login({
    required String email,
    required String password,
  });
  Future<UuidValue> startPasswordReset(String email);
  Future<String> verifyPasswordResetCode({
    required UuidValue passwordResetRequestId,
    required String verificationCode,
  });
  Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  });
  Future<void> signOut();

  Future<WordDetails> searchWord(String word, {bool recordHistory = true});
  Future<WordDetails> getWordById(int wordEntryId);
  Future<WordDetails?> getWordOfTheDay();

  Future<SavedWordView> saveWord(
    int wordEntryId, {
    String source = 'explore',
    String? note,
  });
  Future<SavedWordView> saveWordByName(
    String word, {
    String source = 'game_lab',
    String? note,
  });
  Future<bool> removeSavedWord(int wordEntryId);
  Future<SavedWordView> updateNote(int savedWordId, String note);
  Future<PaginatedSavedWords> getSavedWords({
    String? query,
    String? pos,
    String? source,
    String sortBy = 'newest',
    int limit = 20,
    int offset = 0,
  });
  Future<List<SearchHistoryItem>> getSearchHistory({int limit = 30});
  Future<bool> deleteSearchHistoryEntry(int historyId);
  Future<int> clearSearchHistory();
  Future<List<ActivityCalendarDay>> getActivityCalendar({
    int? year,
    int tzOffsetMinutes = 0,
  });

  Future<WordDetails> getRandomWord({
    List<int> excludeWordEntryIds = const [],
  });
  Future<bool> setDiscoveryAction(int wordEntryId, String action);
  Future<List<DiscoveryHistoryItem>> getDiscoveryHistory({int limit = 30});

  Future<UpgradeChallengeView> getNextChallenge(
    String difficulty, {
    List<int> excludeChallengeIds = const [],
  });
  Future<QuizSubmissionResult> submitAnswer(
    int challengeId,
    String selectedOption,
  );
  Future<QuizStats> getQuizStats();
  Future<List<CheatSheetEntry>> getUpgradeCheatSheet({String? difficulty});

  Future<List<Book>> listBooks();
  Future<Book> createBook(String title, {String? author});
}

class _RepositoryAuthNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// Production [VocabularyRepository] backed by a Serverpod [Client].
class ServerpodVocabularyRepository implements VocabularyRepository {
  ServerpodVocabularyRepository(this._client) {
    _client.auth.authInfoListenable.addListener(_syncAuthEmail);
  }

  final Client _client;
  final _RepositoryAuthNotifier _authNotifier = _RepositoryAuthNotifier();
  String? _currentUserEmail;
  String? _pendingRegistrationEmail;
  String? _pendingOtpEmail;
  DemoSessionState? _demoState;
  final Map<int, WordDetails> _demoDetailsCache = <int, WordDetails>{};

  void _syncAuthEmail() {
    if (!_client.auth.isAuthenticated) {
      _currentUserEmail = null;
    } else if (_demoState != null) {
      // Real sign-in always clears temporary Demo Mode cleanly.
      _demoState = null;
      _demoDetailsCache.clear();
    }
    _authNotifier.notify();
  }

  void _cacheDemoDetails(WordDetails details) {
    final id = details.entry.id;
    if (id != null) {
      _demoDetailsCache[id] = details;
    }
  }

  WordDetails? _findDemoDetailsById(int entryId) {
    final cached = _demoDetailsCache[entryId];
    if (cached != null) return cached;
    final demo = _demoState;
    if (demo == null) return null;
    for (final item in demo.savedWords) {
      if (item.details.entry.id == entryId) return item.details;
    }
    for (final row in demo.searchHistory) {
      if (row.wordEntry.id == entryId) {
        return WordDetails(
          entry: row.wordEntry,
          meanings: const <WordMeaningGroup>[],
          synonyms: const <WordRelation>[],
          antonyms: const <WordRelation>[],
          easierAlternatives: const <WordRelation>[],
          relatedWords: const <WordRelation>[],
          examples: const <String>[],
          isSaved: demo.findSavedByEntryId(entryId) != null,
          cacheHit: true,
        );
      }
    }
    for (final row in demo.discoveryHistory) {
      if (row.wordEntry.id == entryId) {
        return WordDetails(
          entry: row.wordEntry,
          meanings: const <WordMeaningGroup>[],
          synonyms: const <WordRelation>[],
          antonyms: const <WordRelation>[],
          easierAlternatives: const <WordRelation>[],
          relatedWords: const <WordRelation>[],
          examples: const <String>[],
          isSaved: demo.findSavedByEntryId(entryId) != null,
          cacheHit: true,
        );
      }
    }
    return null;
  }

  @override
  bool get isDemoMode => _demoState != null;

  @override
  bool get isLocalDevServer {
    final host = _client.host.toLowerCase();
    return host.contains('localhost') ||
        host.contains('127.0.0.1') ||
        host.contains('10.0.2.2');
  }

  @override
  bool get isAuthenticated => _client.auth.isAuthenticated || _demoState != null;

  @override
  String? get currentUserEmail => _client.auth.isAuthenticated
      ? _currentUserEmail
      : (_demoState != null ? 'Demo Mode' : null);

  @override
  Listenable get authListenable => _authNotifier;

  @override
  void enterDemoMode() {
    if (_client.auth.isAuthenticated) return;
    _demoState ??= DemoSessionState();
    _authNotifier.notify();
  }

  @override
  void exitDemoMode() {
    if (_demoState == null) return;
    _demoState = null;
    _demoDetailsCache.clear();
    _authNotifier.notify();
  }

  @override
  Future<UuidValue> startRegistration(String email) {
    final trimmed = email.trim();
    _pendingRegistrationEmail = trimmed;
    return _client.emailIdp.startRegistration(email: trimmed);
  }

  @override
  Future<String> verifyRegistrationCode({
    required UuidValue accountRequestId,
    required String verificationCode,
  }) {
    return _client.emailIdp.verifyRegistrationCode(
      accountRequestId: accountRequestId,
      verificationCode: verificationCode.trim(),
    );
  }

  @override
  Future<void> finishRegistration({
    required String registrationToken,
    required String password,
  }) async {
    final authSuccess = await _client.emailIdp.finishRegistration(
      registrationToken: registrationToken,
      password: password,
    );
    _demoState = null;
    _demoDetailsCache.clear();
    _currentUserEmail = _pendingRegistrationEmail;
    _pendingRegistrationEmail = null;
    await _client.auth.updateSignedInUser(authSuccess);
  }

  @override
  Future<UuidValue> startOtpLogin(String email) {
    final trimmed = email.trim();
    _pendingOtpEmail = trimmed;
    return _client.emailIdp.startOtpLogin(email: trimmed);
  }

  @override
  Future<EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required UuidValue otpLoginRequestId,
    required String verificationCode,
  }) {
    return _client.emailIdp.verifyOtpLoginCode(
      otpLoginRequestId: otpLoginRequestId,
      verificationCode: verificationCode.trim(),
    );
  }

  @override
  Future<void> finishOtpLogin({
    required String otpLoginToken,
  }) async {
    final authSuccess = await _client.emailIdp.finishOtpLogin(
      otpLoginToken: otpLoginToken,
    );
    _demoState = null;
    _demoDetailsCache.clear();
    _currentUserEmail = _pendingOtpEmail;
    _pendingOtpEmail = null;
    await _client.auth.updateSignedInUser(authSuccess);
  }

  @override
  Future<void> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) async {
    final authSuccess = await _client.emailIdp.finishOtpRegistration(
      otpLoginToken: otpLoginToken,
      password: password,
    );
    _demoState = null;
    _demoDetailsCache.clear();
    _currentUserEmail = _pendingOtpEmail;
    _pendingOtpEmail = null;
    await _client.auth.updateSignedInUser(authSuccess);
  }

  @override
  Future<void> login({
    required String email,
    required String password,
  }) async {
    final trimmed = email.trim();
    final authSuccess = await _client.emailIdp.login(
      email: trimmed,
      password: password,
    );
    _demoState = null;
    _demoDetailsCache.clear();
    _currentUserEmail = trimmed;
    _pendingRegistrationEmail = null;
    _pendingOtpEmail = null;
    await _client.auth.updateSignedInUser(authSuccess);
  }

  @override
  Future<UuidValue> startPasswordReset(String email) {
    return _client.emailIdp.startPasswordReset(email: email.trim());
  }

  @override
  Future<String> verifyPasswordResetCode({
    required UuidValue passwordResetRequestId,
    required String verificationCode,
  }) {
    return _client.emailIdp.verifyPasswordResetCode(
      passwordResetRequestId: passwordResetRequestId,
      verificationCode: verificationCode.trim(),
    );
  }

  @override
  Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) {
    return _client.emailIdp.finishPasswordReset(
      finishPasswordResetToken: finishPasswordResetToken,
      newPassword: newPassword,
    );
  }

  @override
  Future<void> signOut() async {
    _demoState = null;
    _demoDetailsCache.clear();
    _currentUserEmail = null;
    _pendingRegistrationEmail = null;
    _pendingOtpEmail = null;
    await _client.auth.signOutDevice();
  }

  @override
  Future<WordDetails> searchWord(String word, {bool recordHistory = true}) async {
    final demo = _demoState;
    final details = await _client.word.searchWord(
      word,
      recordHistory: demo == null ? recordHistory : false,
    );
    if (demo != null) {
      _cacheDemoDetails(details);
      final overlaid = demo.overlaySavedState(details);
      if (recordHistory) {
        demo.recordSearch(overlaid);
      }
      return overlaid;
    }
    return details;
  }

  @override
  Future<WordDetails> getWordById(int wordEntryId) async {
    final demo = _demoState;
    if (demo != null) {
      final local = _findDemoDetailsById(wordEntryId);
      if (local != null && local.meanings.isNotEmpty) {
        return demo.overlaySavedState(local);
      }
      final fetched = await _client.word.getWordById(wordEntryId);
      _cacheDemoDetails(fetched);
      return demo.overlaySavedState(fetched);
    }
    return _client.word.getWordById(wordEntryId);
  }

  @override
  Future<WordDetails?> getWordOfTheDay() async {
    final demo = _demoState;
    final wotd = await _client.word.getWordOfTheDay();
    if (demo != null && wotd != null) {
      _cacheDemoDetails(wotd);
      return demo.overlaySavedState(wotd);
    }
    return wotd;
  }

  @override
  Future<SavedWordView> saveWord(
    int wordEntryId, {
    String source = 'explore',
    String? note,
  }) async {
    final demo = _demoState;
    if (demo != null) {
      final details =
          _findDemoDetailsById(wordEntryId) ??
          await _client.word.getWordById(wordEntryId);
      _cacheDemoDetails(details);
      return demo.saveDetails(details, source: source, note: note);
    }
    return _client.collection.saveWord(
      wordEntryId,
      source: source,
      note: note,
    );
  }

  @override
  Future<SavedWordView> saveWordByName(
    String word, {
    String source = 'game_lab',
    String? note,
  }) async {
    final demo = _demoState;
    if (demo != null) {
      final details = await _client.word.searchWord(
        word,
        recordHistory: false,
      );
      _cacheDemoDetails(details);
      return demo.saveDetails(details, source: source, note: note);
    }
    return _client.collection.saveWordByName(
      word,
      source: source,
      note: note,
    );
  }

  @override
  Future<bool> removeSavedWord(int wordEntryId) async {
    final demo = _demoState;
    if (demo != null) {
      return demo.removeSavedWord(wordEntryId);
    }
    return _client.collection.removeSavedWord(wordEntryId);
  }

  @override
  Future<SavedWordView> updateNote(int savedWordId, String note) async {
    final demo = _demoState;
    if (demo != null) {
      return demo.updateNote(savedWordId, note);
    }
    return _client.collection.updateNote(savedWordId, note);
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
    final demo = _demoState;
    if (demo != null) {
      return demo.querySavedWords(
        query: query,
        pos: pos,
        source: source,
        sortBy: sortBy,
        limit: limit,
        offset: offset,
      );
    }
    return _client.collection.getSavedWords(
      query: query,
      pos: pos,
      source: source,
      sortBy: sortBy,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<List<SearchHistoryItem>> getSearchHistory({int limit = 30}) async {
    final demo = _demoState;
    if (demo != null) {
      return demo.searchHistory.take(limit).toList(growable: false);
    }
    return _client.collection.getSearchHistory(limit: limit);
  }

  @override
  Future<bool> deleteSearchHistoryEntry(int historyId) async {
    final demo = _demoState;
    if (demo != null) {
      return demo.deleteSearchHistoryEntry(historyId);
    }
    return _client.collection.deleteSearchHistoryEntry(historyId);
  }

  @override
  Future<int> clearSearchHistory() async {
    final demo = _demoState;
    if (demo != null) {
      return demo.clearSearchHistory();
    }
    return _client.collection.clearSearchHistory();
  }

  @override
  Future<List<ActivityCalendarDay>> getActivityCalendar({
    int? year,
    int tzOffsetMinutes = 0,
  }) async {
    final demo = _demoState;
    if (demo != null) {
      return demo.buildActivityCalendar(
        year: year,
        tzOffsetMinutes: tzOffsetMinutes,
      );
    }
    return _client.collection.getActivityCalendar(
      year: year,
      tzOffsetMinutes: tzOffsetMinutes,
    );
  }

  @override
  Future<WordDetails> getRandomWord({
    List<int> excludeWordEntryIds = const [],
  }) async {
    final demo = _demoState;
    final details = await _client.discovery.getRandomWord(
      excludeWordEntryIds: excludeWordEntryIds,
    );
    if (demo != null) {
      _cacheDemoDetails(details);
      demo.recordDiscoveryAction(details.entry, 'viewed');
      return demo.overlaySavedState(details);
    }
    return details;
  }

  @override
  Future<bool> setDiscoveryAction(int wordEntryId, String action) async {
    final demo = _demoState;
    if (demo != null) {
      final details = _findDemoDetailsById(wordEntryId);
      if (details != null) {
        demo.recordDiscoveryAction(details.entry, action);
      }
      return true;
    }
    return _client.discovery.setDiscoveryAction(wordEntryId, action);
  }

  @override
  Future<List<DiscoveryHistoryItem>> getDiscoveryHistory({
    int limit = 30,
  }) async {
    final demo = _demoState;
    if (demo != null) {
      return demo.discoveryHistory.take(limit).toList(growable: false);
    }
    return _client.discovery.getDiscoveryHistory(limit: limit);
  }

  @override
  Future<UpgradeChallengeView> getNextChallenge(
    String difficulty, {
    List<int> excludeChallengeIds = const [],
  }) {
    return _client.quiz.getNextChallenge(
      difficulty,
      excludeChallengeIds: excludeChallengeIds,
    );
  }

  @override
  Future<QuizSubmissionResult> submitAnswer(
    int challengeId,
    String selectedOption,
  ) async {
    final result = await _client.quiz.submitAnswer(challengeId, selectedOption);
    final demo = _demoState;
    if (demo != null) {
      demo.recordQuizAttempt(isCorrect: result.isCorrect);
      return result.copyWith(stats: demo.quizStats);
    }
    return result;
  }

  @override
  Future<QuizStats> getQuizStats() async {
    final demo = _demoState;
    if (demo != null) {
      return demo.quizStats;
    }
    return _client.quiz.getQuizStats();
  }

  @override
  Future<List<CheatSheetEntry>> getUpgradeCheatSheet({String? difficulty}) {
    return _client.quiz.getUpgradeCheatSheet(difficulty: difficulty);
  }

  @override
  Future<List<Book>> listBooks() async {
    final demo = _demoState;
    if (demo != null) {
      return List<Book>.of(demo.books);
    }
    return _client.book.listBooks();
  }

  @override
  Future<Book> createBook(String title, {String? author}) async {
    final demo = _demoState;
    if (demo != null) {
      return demo.addBook(title, author: author);
    }
    return _client.book.createBook(title, author: author);
  }
}

/// Converts typed Serverpod, auth, and network errors into concise,
/// human-readable UI messages without exposing internal stack traces.
String formatFriendlyError(Object error) {
  if (error is WordLookupException) {
    final msg = error.message.trim();
    return switch (error.code) {
      'invalid_input' =>
        msg.isNotEmpty ? msg : 'Please enter a valid English word.',
      'word_not_found' =>
        msg.isNotEmpty
            ? msg
            : 'We could not find that word. Check the spelling and try again.',
      'missing_api_key' =>
        msg.isNotEmpty
            ? msg
            : 'AI enrichment is not configured on the server yet.',
      'malformed_ai_response' =>
        msg.isNotEmpty
            ? msg
            : 'The language service returned an incomplete entry. Please retry.',
      'upstream_error' =>
        msg.isNotEmpty
            ? msg
            : 'The dictionary or AI service is temporarily unavailable. Please retry.',
      'duplicate_save' => 'This word is already in your collection.',
      'not_found' => msg.isNotEmpty ? msg : 'That item could not be found.',
      'forbidden' =>
        msg.isNotEmpty
            ? msg
            : 'You do not have permission to modify that item.',
      _ => msg.isNotEmpty ? msg : 'Unable to complete the request.',
    };
  }

  if (error is EmailAccountLoginException) {
    return switch (error.reason) {
      EmailAccountLoginExceptionReason.invalidCredentials =>
        'Incorrect email or password. Please check your credentials and try again.',
      EmailAccountLoginExceptionReason.tooManyAttempts =>
        'Too many failed sign-in attempts. Please wait a moment and try again.',
      EmailAccountLoginExceptionReason.unknown =>
        'Unable to sign in right now. Please try again.',
    };
  }

  if (error is EmailAccountRequestException) {
    return switch (error.reason) {
      EmailAccountRequestExceptionReason.expired =>
        'That verification code has expired. Please request a new code.',
      EmailAccountRequestExceptionReason.invalid =>
        'Invalid verification code. Please check the code and try again.',
      EmailAccountRequestExceptionReason.policyViolation =>
        'Password does not meet the minimum requirements (at least 8 characters).',
      EmailAccountRequestExceptionReason.tooManyAttempts =>
        'Too many verification attempts. Please wait a moment and try again.',
      EmailAccountRequestExceptionReason.unknown =>
        'Could not complete registration right now. Please try again.',
    };
  }

  if (error is EmailAccountPasswordResetException) {
    return switch (error.reason) {
      EmailAccountPasswordResetExceptionReason.expired =>
        'That password reset code has expired. Please request a new code.',
      EmailAccountPasswordResetExceptionReason.invalid =>
        'Invalid verification code. Please check the code and try again.',
      EmailAccountPasswordResetExceptionReason.policyViolation =>
        'New password does not meet the minimum requirements (at least 8 characters).',
      EmailAccountPasswordResetExceptionReason.tooManyAttempts =>
        'Too many reset attempts. Please wait a moment and try again.',
      EmailAccountPasswordResetExceptionReason.unknown =>
        'Could not reset your password right now. Please try again.',
    };
  }

  if (error is AuthUserBlockedException) {
    return 'This account is currently blocked. Please contact support.';
  }

  if (error is ServerpodClientUnauthorized) {
    return 'Please sign in to access your personal collection and history.';
  }

  if (error is ServerpodClientForbidden) {
    return 'You do not have permission to perform this action.';
  }

  if (error is ServerpodClientNotFound) {
    return 'The requested record could not be found.';
  }

  if (error is ServerpodClientNetworkException) {
    return 'Could not reach the VocabExplore server. Check your connection and try again.';
  }

  if (error is ServerpodClientHttpException) {
    if (error.statusCode >= 500) {
      return 'The VocabExplore server encountered an error. Please try again shortly.';
    }
    final message = error.message.trim();
    if (message.isNotEmpty) return message;
    return 'A server request error occurred (${error.statusCode}).';
  }

  if (error is ServerpodClientException) {
    final message = error.message.trim();
    if (message.isNotEmpty) return message;
    return 'A connection error occurred while talking to the VocabExplore server.';
  }

  if (error is TimeoutException) {
    return 'The request timed out. Please check your connection and try again.';
  }

  if (error is FormatException) {
    return 'Received an unexpected response format. Please try again.';
  }

  final raw = error.toString().trim();
  final lower = raw.toLowerCase();
  if (lower.contains('socketexception') ||
      lower.contains('connection refused') ||
      lower.contains('failed host lookup') ||
      lower.contains('network is unreachable') ||
      lower.contains('xmlhttprequest') ||
      lower.contains('clientexception')) {
    return 'Could not connect to the VocabExplore server. Verify the server is running and try again.';
  }

  if (raw.startsWith('Exception: ')) {
    final stripped = raw.substring('Exception: '.length).trim();
    if (stripped.isNotEmpty) return stripped;
  }
  if (raw.startsWith('StateError: ') || raw.startsWith('Bad state: ')) {
    return 'Something went out of sync. Please try again.';
  }

  return raw.isNotEmpty
      ? raw
      : 'An unexpected error occurred. Please try again.';
}
