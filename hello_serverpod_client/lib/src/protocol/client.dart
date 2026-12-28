/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:hello_serverpod_client/src/protocol/ideas/idea.dart'
    as _iygbz4re;
import 'package:hello_serverpod_client/src/protocol/vocabulary/activity_calendar_day.dart'
    as _i9gjpsno;
import 'package:hello_serverpod_client/src/protocol/vocabulary/book.dart'
    as _i3eysqik;
import 'package:hello_serverpod_client/src/protocol/vocabulary/book_word.dart'
    as _i08mzfcz;
import 'package:hello_serverpod_client/src/protocol/vocabulary/cheat_sheet_entry.dart'
    as _ia8sju2w;
import 'package:hello_serverpod_client/src/protocol/vocabulary/discovery_history_item.dart'
    as _iquxksrk;
import 'package:hello_serverpod_client/src/protocol/vocabulary/paginated_saved_words.dart'
    as _i0veotol;
import 'package:hello_serverpod_client/src/protocol/vocabulary/quiz_stats.dart'
    as _is8svh5a;
import 'package:hello_serverpod_client/src/protocol/vocabulary/quiz_submission_result.dart'
    as _iln097cu;
import 'package:hello_serverpod_client/src/protocol/vocabulary/saved_word_view.dart'
    as _itcxedsi;
import 'package:hello_serverpod_client/src/protocol/vocabulary/search_history_item.dart'
    as _i5j56kdw;
import 'package:hello_serverpod_client/src/protocol/vocabulary/upgrade_challenge_view.dart'
    as _igntmljv;
import 'package:hello_serverpod_client/src/protocol/vocabulary/word_details.dart'
    as _iz3rymcs;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Email identity provider endpoint supporting Email + Password, OTP
/// registration, passwordless Email OTP sign-in, and password reset.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startOtpLogin',
        {'email': email},
      );

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>(
    'emailIdp',
    'verifyOtpLoginCode',
    {
      'otpLoginRequestId': otpLoginRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({
    required String otpLoginToken,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpLogin',
    {'otpLoginToken': otpLoginToken},
  );

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpRegistration',
    {
      'otpLoginToken': otpLoginToken,
      'password': password,
    },
  );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// Endpoint for refreshing JWT access and refresh tokens.
/// {@category Endpoint}
class EndpointRefreshJwtTokens extends _iacc.EndpointRefreshJwtTokens {
  EndpointRefreshJwtTokens(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'refreshJwtTokens';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'refreshJwtTokens',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// Phase 2 Reading Companion endpoints (authenticated stubs).
/// {@category Endpoint}
class EndpointBook extends _isc.EndpointRef {
  EndpointBook(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'book';

  /// Creates a new book entry scoped to the authenticated caller.
  _ida.Future<_i3eysqik.Book> createBook(
    String title, {
    String? author,
  }) => caller.callServerEndpoint<_i3eysqik.Book>(
    'book',
    'createBook',
    {
      'title': title,
      'author': author,
    },
  );

  /// Lists all books owned by the authenticated caller.
  _ida.Future<List<_i3eysqik.Book>> listBooks() =>
      caller.callServerEndpoint<List<_i3eysqik.Book>>(
        'book',
        'listBooks',
        {},
      );

  /// Idempotently attaches [wordEntryId] to [bookId] after verifying
  /// book ownership and word existence.
  _ida.Future<_i08mzfcz.BookWord> attachWordToBook(
    int bookId,
    int wordEntryId, {
    int? pageNumber,
    String? contextSnippet,
  }) => caller.callServerEndpoint<_i08mzfcz.BookWord>(
    'book',
    'attachWordToBook',
    {
      'bookId': bookId,
      'wordEntryId': wordEntryId,
      'pageNumber': pageNumber,
      'contextSnippet': contextSnippet,
    },
  );

  /// Lists all attached words for [bookId] after verifying book ownership.
  _ida.Future<List<_i08mzfcz.BookWord>> getBookWords(int bookId) =>
      caller.callServerEndpoint<List<_i08mzfcz.BookWord>>(
        'book',
        'getBookWords',
        {'bookId': bookId},
      );
}

/// Authenticated personal collection and search history endpoints.
/// {@category Endpoint}
class EndpointCollection extends _isc.EndpointRef {
  EndpointCollection(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'collection';

  /// Idempotently saves [wordEntryId] into the caller's personal collection.
  _ida.Future<_itcxedsi.SavedWordView> saveWord(
    int wordEntryId, {
    required String source,
    String? note,
  }) => caller.callServerEndpoint<_itcxedsi.SavedWordView>(
    'collection',
    'saveWord',
    {
      'wordEntryId': wordEntryId,
      'source': source,
      'note': note,
    },
  );

  /// Resolves [word] without writing [SearchHistory], then idempotently saves it.
  _ida.Future<_itcxedsi.SavedWordView> saveWordByName(
    String word, {
    required String source,
    String? note,
  }) => caller.callServerEndpoint<_itcxedsi.SavedWordView>(
    'collection',
    'saveWordByName',
    {
      'word': word,
      'source': source,
      'note': note,
    },
  );

  /// Removes [wordEntryId] from the caller's saved collection.
  _ida.Future<bool> removeSavedWord(int wordEntryId) =>
      caller.callServerEndpoint<bool>(
        'collection',
        'removeSavedWord',
        {'wordEntryId': wordEntryId},
      );

  /// Updates the personal note on [savedWordId] after verifying caller ownership.
  _ida.Future<_itcxedsi.SavedWordView> updateNote(
    int savedWordId,
    String note,
  ) => caller.callServerEndpoint<_itcxedsi.SavedWordView>(
    'collection',
    'updateNote',
    {
      'savedWordId': savedWordId,
      'note': note,
    },
  );

  /// Queries the caller's saved words with PostgreSQL JOIN filtering, sorting,
  /// and offset pagination.
  _ida.Future<_i0veotol.PaginatedSavedWords> getSavedWords({
    String? query,
    String? pos,
    String? source,
    required String sortBy,
    required int limit,
    required int offset,
  }) => caller.callServerEndpoint<_i0veotol.PaginatedSavedWords>(
    'collection',
    'getSavedWords',
    {
      'query': query,
      'pos': pos,
      'source': source,
      'sortBy': sortBy,
      'limit': limit,
      'offset': offset,
    },
  );

  /// Returns chronological newest-first [SearchHistory] items for the caller.
  _ida.Future<List<_i5j56kdw.SearchHistoryItem>> getSearchHistory({
    required int limit,
  }) => caller.callServerEndpoint<List<_i5j56kdw.SearchHistoryItem>>(
    'collection',
    'getSearchHistory',
    {'limit': limit},
  );

  /// Deletes a single [SearchHistory] row owned by the caller without touching
  /// [SavedWord] or [DiscoveryHistory].
  _ida.Future<bool> deleteSearchHistoryEntry(int historyId) =>
      caller.callServerEndpoint<bool>(
        'collection',
        'deleteSearchHistoryEntry',
        {'historyId': historyId},
      );

  /// Deletes all [SearchHistory] rows for the caller without touching
  /// [SavedWord] or [DiscoveryHistory].
  _ida.Future<int> clearSearchHistory() => caller.callServerEndpoint<int>(
    'collection',
    'clearSearchHistory',
    {},
  );

  /// Returns per-day aggregated activity for the GitHub-style Calendar heatmap,
  /// scoped strictly to the authenticated caller.
  ///
  /// [totalCount] counts all real user events (saved words, searches, discovery
  /// actions, and quiz attempts). [savedWords] strictly contains ONLY words
  /// saved into Collection on each local date.
  _ida.Future<List<_i9gjpsno.ActivityCalendarDay>> getActivityCalendar({
    int? year,
    required int tzOffsetMinutes,
  }) => caller.callServerEndpoint<List<_i9gjpsno.ActivityCalendarDay>>(
    'collection',
    'getActivityCalendar',
    {
      'year': year,
      'tzOffsetMinutes': tzOffsetMinutes,
    },
  );
}

/// Curated + AI-backed Discover feed and separate Discovery History endpoints.
/// {@category Endpoint}
class EndpointDiscovery extends _isc.EndpointRef {
  EndpointDiscovery(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'discovery';

  /// Serves a random curated (or AI-suggested) word for Discover, excluding
  /// [excludeWordEntryIds] and, when signed in, all words from the caller's
  /// [SearchHistory] and [DiscoveryHistory].
  _ida.Future<_iz3rymcs.WordDetails> getRandomWord({
    required List<int> excludeWordEntryIds,
  }) => caller.callServerEndpoint<_iz3rymcs.WordDetails>(
    'discovery',
    'getRandomWord',
    {'excludeWordEntryIds': excludeWordEntryIds},
  );

  /// Records `'saved'` or `'skipped'` for [wordEntryId] in [DiscoveryHistory].
  ///
  /// Updates the caller's latest `'viewed'` [DiscoveryHistory] row for that word
  /// if present (or inserts one otherwise). When [action] is `'saved'`, also
  /// idempotently saves the word into [SavedWord] with `source: 'discover'`.
  _ida.Future<bool> setDiscoveryAction(
    int wordEntryId,
    String action,
  ) => caller.callServerEndpoint<bool>(
    'discovery',
    'setDiscoveryAction',
    {
      'wordEntryId': wordEntryId,
      'action': action,
    },
  );

  /// Returns newest-first [DiscoveryHistory] items for the authenticated caller.
  _ida.Future<List<_iquxksrk.DiscoveryHistoryItem>> getDiscoveryHistory({
    required int limit,
  }) => caller.callServerEndpoint<List<_iquxksrk.DiscoveryHistoryItem>>(
    'discovery',
    'getDiscoveryHistory',
    {'limit': limit},
  );
}

/// Game Lab "Upgrade Your Word" quiz and cheat sheet endpoints.
/// {@category Endpoint}
class EndpointQuiz extends _isc.EndpointRef {
  EndpointQuiz(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'quiz';

  /// Returns the next unseen upgrade challenge for [difficulty].
  _ida.Future<_igntmljv.UpgradeChallengeView> getNextChallenge(
    String difficulty, {
    required List<int> excludeChallengeIds,
  }) => caller.callServerEndpoint<_igntmljv.UpgradeChallengeView>(
    'quiz',
    'getNextChallenge',
    {
      'difficulty': difficulty,
      'excludeChallengeIds': excludeChallengeIds,
    },
  );

  /// Evaluates [selectedOption] against the stored [UpgradeChallenge].
  ///
  /// Persists [QuizAttempt] and returns updated [QuizStats] when signed in;
  /// returns `stats: null` for guest sessions.
  _ida.Future<_iln097cu.QuizSubmissionResult> submitAnswer(
    int challengeId,
    String selectedOption,
  ) => caller.callServerEndpoint<_iln097cu.QuizSubmissionResult>(
    'quiz',
    'submitAnswer',
    {
      'challengeId': challengeId,
      'selectedOption': selectedOption,
    },
  );

  /// Returns persisted quiz statistics for the authenticated caller.
  _ida.Future<_is8svh5a.QuizStats> getQuizStats() =>
      caller.callServerEndpoint<_is8svh5a.QuizStats>(
        'quiz',
        'getQuizStats',
        {},
      );

  /// Returns the structured Upgrade Cheat Sheet entries, optionally filtered by
  /// [difficulty].
  _ida.Future<List<_ia8sju2w.CheatSheetEntry>> getUpgradeCheatSheet({
    String? difficulty,
  }) => caller.callServerEndpoint<List<_ia8sju2w.CheatSheetEntry>>(
    'quiz',
    'getUpgradeCheatSheet',
    {'difficulty': difficulty},
  );
}

/// Public + authenticated vocabulary lookup endpoints for Explore.
/// {@category Endpoint}
class EndpointWord extends _isc.EndpointRef {
  EndpointWord(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'word';

  /// Looks up [word] through the 3-layer pipeline (PG cache -> Dictionary -> AI).
  ///
  /// For signed-in callers, attaches saved metadata and logs [SearchHistory]
  /// when [recordHistory] is `true`. Never touches [SavedWord] or [DiscoveryHistory].
  _ida.Future<_iz3rymcs.WordDetails> searchWord(
    String word, {
    required bool recordHistory,
  }) => caller.callServerEndpoint<_iz3rymcs.WordDetails>(
    'word',
    'searchWord',
    {
      'word': word,
      'recordHistory': recordHistory,
    },
  );

  /// Returns full [WordDetails] for [wordEntryId], with caller's saved metadata
  /// when authenticated.
  _ida.Future<_iz3rymcs.WordDetails> getWordById(int wordEntryId) =>
      caller.callServerEndpoint<_iz3rymcs.WordDetails>(
        'word',
        'getWordById',
        {'wordEntryId': wordEntryId},
      );

  /// Idempotently seeds starter entries and deterministically returns today's
  /// featured word, or `null` gracefully if none are available.
  _ida.Future<_iz3rymcs.WordDetails?> getWordOfTheDay() =>
      caller.callServerEndpoint<_iz3rymcs.WordDetails?>(
        'word',
        'getWordOfTheDay',
        {},
      );
}

/// A small database-backed API for collecting and discovering project ideas.
/// {@category Endpoint}
class EndpointIdea extends _isc.EndpointRef {
  EndpointIdea(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'idea';

  /// Stores an idea and returns the saved database row.
  _ida.Future<_iygbz4re.Idea> create(
    String title,
    String category,
  ) => caller.callServerEndpoint<_iygbz4re.Idea>(
    'idea',
    'create',
    {
      'title': title,
      'category': category,
    },
  );

  /// Lists the most recently created ideas.
  _ida.Future<List<_iygbz4re.Idea>> list() =>
      caller.callServerEndpoint<List<_iygbz4re.Idea>>(
        'idea',
        'list',
        {},
      );

  /// Returns a saved idea, creating a seed idea on an empty database.
  _ida.Future<_iygbz4re.Idea> random() =>
      caller.callServerEndpoint<_iygbz4re.Idea>(
        'idea',
        'random',
        {},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointRefreshJwtTokens refreshJwtTokens =
      EndpointRefreshJwtTokens(this);

  late final EndpointBook book = EndpointBook(this);

  late final EndpointCollection collection = EndpointCollection(this);

  late final EndpointDiscovery discovery = EndpointDiscovery(this);

  late final EndpointQuiz quiz = EndpointQuiz(this);

  late final EndpointWord word = EndpointWord(this);

  late final EndpointIdea idea = EndpointIdea(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'refreshJwtTokens': refreshJwtTokens,
    'book': book,
    'collection': collection,
    'discovery': discovery,
    'quiz': quiz,
    'word': word,
    'idea': idea,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
