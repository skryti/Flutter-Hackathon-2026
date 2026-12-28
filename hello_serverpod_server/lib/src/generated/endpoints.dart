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
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/refresh_jwt_tokens_endpoint.dart' as _ih79u0oj;
import '../endpoints/book_endpoint.dart' as _io0dh9pt;
import '../endpoints/collection_endpoint.dart' as _iolttr7o;
import '../endpoints/discovery_endpoint.dart' as _i0sogsqi;
import '../endpoints/quiz_endpoint.dart' as _i7z0uw2a;
import '../endpoints/word_endpoint.dart' as _izbf9x2s;
import '../ideas/idea_endpoint.dart' as _i4cjlrah;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'refreshJwtTokens': _ih79u0oj.RefreshJwtTokensEndpoint()
        ..initialize(
          server,
          'refreshJwtTokens',
          null,
        ),
      'book': _io0dh9pt.BookEndpoint()
        ..initialize(
          server,
          'book',
          null,
        ),
      'collection': _iolttr7o.CollectionEndpoint()
        ..initialize(
          server,
          'collection',
          null,
        ),
      'discovery': _i0sogsqi.DiscoveryEndpoint()
        ..initialize(
          server,
          'discovery',
          null,
        ),
      'quiz': _i7z0uw2a.QuizEndpoint()
        ..initialize(
          server,
          'quiz',
          null,
        ),
      'word': _izbf9x2s.WordEndpoint()
        ..initialize(
          server,
          'word',
          null,
        ),
      'idea': _i4cjlrah.IdeaEndpoint()
        ..initialize(
          server,
          'idea',
          null,
        ),
    };
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startOtpLogin': _is.MethodConnector(
          name: 'startOtpLogin',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startOtpLogin(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyOtpLoginCode': _is.MethodConnector(
          name: 'verifyOtpLoginCode',
          params: {
            'otpLoginRequestId': _is.ParameterDescription(
              name: 'otpLoginRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyOtpLoginCode(
                    session,
                    otpLoginRequestId: params['otpLoginRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishOtpLogin': _is.MethodConnector(
          name: 'finishOtpLogin',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpLogin(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                  ),
        ),
        'finishOtpRegistration': _is.MethodConnector(
          name: 'finishOtpRegistration',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpRegistration(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                    password: params['password'],
                  ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['refreshJwtTokens'] = _is.EndpointConnector(
      name: 'refreshJwtTokens',
      endpoint: endpoints['refreshJwtTokens']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['refreshJwtTokens']
                          as _ih79u0oj.RefreshJwtTokensEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['book'] = _is.EndpointConnector(
      name: 'book',
      endpoint: endpoints['book']!,
      methodConnectors: {
        'createBook': _is.MethodConnector(
          name: 'createBook',
          params: {
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'author': _is.ParameterDescription(
              name: 'author',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['book'] as _io0dh9pt.BookEndpoint).createBook(
                    session,
                    params['title'],
                    author: params['author'],
                  ),
        ),
        'listBooks': _is.MethodConnector(
          name: 'listBooks',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['book'] as _io0dh9pt.BookEndpoint)
                  .listBooks(session),
        ),
        'attachWordToBook': _is.MethodConnector(
          name: 'attachWordToBook',
          params: {
            'bookId': _is.ParameterDescription(
              name: 'bookId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'wordEntryId': _is.ParameterDescription(
              name: 'wordEntryId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'pageNumber': _is.ParameterDescription(
              name: 'pageNumber',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'contextSnippet': _is.ParameterDescription(
              name: 'contextSnippet',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['book'] as _io0dh9pt.BookEndpoint)
                  .attachWordToBook(
                    session,
                    params['bookId'],
                    params['wordEntryId'],
                    pageNumber: params['pageNumber'],
                    contextSnippet: params['contextSnippet'],
                  ),
        ),
        'getBookWords': _is.MethodConnector(
          name: 'getBookWords',
          params: {
            'bookId': _is.ParameterDescription(
              name: 'bookId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['book'] as _io0dh9pt.BookEndpoint).getBookWords(
                    session,
                    params['bookId'],
                  ),
        ),
      },
    );
    connectors['collection'] = _is.EndpointConnector(
      name: 'collection',
      endpoint: endpoints['collection']!,
      methodConnectors: {
        'saveWord': _is.MethodConnector(
          name: 'saveWord',
          params: {
            'wordEntryId': _is.ParameterDescription(
              name: 'wordEntryId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'source': _is.ParameterDescription(
              name: 'source',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['collection'] as _iolttr7o.CollectionEndpoint)
                      .saveWord(
                        session,
                        params['wordEntryId'],
                        source: params['source'],
                        note: params['note'],
                      ),
        ),
        'saveWordByName': _is.MethodConnector(
          name: 'saveWordByName',
          params: {
            'word': _is.ParameterDescription(
              name: 'word',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'source': _is.ParameterDescription(
              name: 'source',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['collection'] as _iolttr7o.CollectionEndpoint)
                      .saveWordByName(
                        session,
                        params['word'],
                        source: params['source'],
                        note: params['note'],
                      ),
        ),
        'removeSavedWord': _is.MethodConnector(
          name: 'removeSavedWord',
          params: {
            'wordEntryId': _is.ParameterDescription(
              name: 'wordEntryId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['collection'] as _iolttr7o.CollectionEndpoint)
                      .removeSavedWord(
                        session,
                        params['wordEntryId'],
                      ),
        ),
        'updateNote': _is.MethodConnector(
          name: 'updateNote',
          params: {
            'savedWordId': _is.ParameterDescription(
              name: 'savedWordId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'note': _is.ParameterDescription(
              name: 'note',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['collection'] as _iolttr7o.CollectionEndpoint)
                      .updateNote(
                        session,
                        params['savedWordId'],
                        params['note'],
                      ),
        ),
        'getSavedWords': _is.MethodConnector(
          name: 'getSavedWords',
          params: {
            'query': _is.ParameterDescription(
              name: 'query',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'pos': _is.ParameterDescription(
              name: 'pos',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'source': _is.ParameterDescription(
              name: 'source',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'sortBy': _is.ParameterDescription(
              name: 'sortBy',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'offset': _is.ParameterDescription(
              name: 'offset',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['collection'] as _iolttr7o.CollectionEndpoint)
                      .getSavedWords(
                        session,
                        query: params['query'],
                        pos: params['pos'],
                        source: params['source'],
                        sortBy: params['sortBy'],
                        limit: params['limit'],
                        offset: params['offset'],
                      ),
        ),
        'getSearchHistory': _is.MethodConnector(
          name: 'getSearchHistory',
          params: {
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['collection'] as _iolttr7o.CollectionEndpoint)
                      .getSearchHistory(
                        session,
                        limit: params['limit'],
                      ),
        ),
        'deleteSearchHistoryEntry': _is.MethodConnector(
          name: 'deleteSearchHistoryEntry',
          params: {
            'historyId': _is.ParameterDescription(
              name: 'historyId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['collection'] as _iolttr7o.CollectionEndpoint)
                      .deleteSearchHistoryEntry(
                        session,
                        params['historyId'],
                      ),
        ),
        'clearSearchHistory': _is.MethodConnector(
          name: 'clearSearchHistory',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['collection'] as _iolttr7o.CollectionEndpoint)
                      .clearSearchHistory(session),
        ),
        'getActivityCalendar': _is.MethodConnector(
          name: 'getActivityCalendar',
          params: {
            'year': _is.ParameterDescription(
              name: 'year',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'tzOffsetMinutes': _is.ParameterDescription(
              name: 'tzOffsetMinutes',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['collection'] as _iolttr7o.CollectionEndpoint)
                      .getActivityCalendar(
                        session,
                        year: params['year'],
                        tzOffsetMinutes: params['tzOffsetMinutes'],
                      ),
        ),
      },
    );
    connectors['discovery'] = _is.EndpointConnector(
      name: 'discovery',
      endpoint: endpoints['discovery']!,
      methodConnectors: {
        'getRandomWord': _is.MethodConnector(
          name: 'getRandomWord',
          params: {
            'excludeWordEntryIds': _is.ParameterDescription(
              name: 'excludeWordEntryIds',
              type: _is.getType<List<int>>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['discovery'] as _i0sogsqi.DiscoveryEndpoint)
                  .getRandomWord(
                    session,
                    excludeWordEntryIds: params['excludeWordEntryIds'],
                  ),
        ),
        'setDiscoveryAction': _is.MethodConnector(
          name: 'setDiscoveryAction',
          params: {
            'wordEntryId': _is.ParameterDescription(
              name: 'wordEntryId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'action': _is.ParameterDescription(
              name: 'action',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['discovery'] as _i0sogsqi.DiscoveryEndpoint)
                  .setDiscoveryAction(
                    session,
                    params['wordEntryId'],
                    params['action'],
                  ),
        ),
        'getDiscoveryHistory': _is.MethodConnector(
          name: 'getDiscoveryHistory',
          params: {
            'limit': _is.ParameterDescription(
              name: 'limit',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['discovery'] as _i0sogsqi.DiscoveryEndpoint)
                  .getDiscoveryHistory(
                    session,
                    limit: params['limit'],
                  ),
        ),
      },
    );
    connectors['quiz'] = _is.EndpointConnector(
      name: 'quiz',
      endpoint: endpoints['quiz']!,
      methodConnectors: {
        'getNextChallenge': _is.MethodConnector(
          name: 'getNextChallenge',
          params: {
            'difficulty': _is.ParameterDescription(
              name: 'difficulty',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'excludeChallengeIds': _is.ParameterDescription(
              name: 'excludeChallengeIds',
              type: _is.getType<List<int>>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['quiz'] as _i7z0uw2a.QuizEndpoint)
                  .getNextChallenge(
                    session,
                    params['difficulty'],
                    excludeChallengeIds: params['excludeChallengeIds'],
                  ),
        ),
        'submitAnswer': _is.MethodConnector(
          name: 'submitAnswer',
          params: {
            'challengeId': _is.ParameterDescription(
              name: 'challengeId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'selectedOption': _is.ParameterDescription(
              name: 'selectedOption',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['quiz'] as _i7z0uw2a.QuizEndpoint).submitAnswer(
                    session,
                    params['challengeId'],
                    params['selectedOption'],
                  ),
        ),
        'getQuizStats': _is.MethodConnector(
          name: 'getQuizStats',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['quiz'] as _i7z0uw2a.QuizEndpoint)
                  .getQuizStats(session),
        ),
        'getUpgradeCheatSheet': _is.MethodConnector(
          name: 'getUpgradeCheatSheet',
          params: {
            'difficulty': _is.ParameterDescription(
              name: 'difficulty',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['quiz'] as _i7z0uw2a.QuizEndpoint)
                  .getUpgradeCheatSheet(
                    session,
                    difficulty: params['difficulty'],
                  ),
        ),
      },
    );
    connectors['word'] = _is.EndpointConnector(
      name: 'word',
      endpoint: endpoints['word']!,
      methodConnectors: {
        'searchWord': _is.MethodConnector(
          name: 'searchWord',
          params: {
            'word': _is.ParameterDescription(
              name: 'word',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'recordHistory': _is.ParameterDescription(
              name: 'recordHistory',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['word'] as _izbf9x2s.WordEndpoint).searchWord(
                    session,
                    params['word'],
                    recordHistory: params['recordHistory'],
                  ),
        ),
        'getWordById': _is.MethodConnector(
          name: 'getWordById',
          params: {
            'wordEntryId': _is.ParameterDescription(
              name: 'wordEntryId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['word'] as _izbf9x2s.WordEndpoint).getWordById(
                    session,
                    params['wordEntryId'],
                  ),
        ),
        'getWordOfTheDay': _is.MethodConnector(
          name: 'getWordOfTheDay',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['word'] as _izbf9x2s.WordEndpoint)
                  .getWordOfTheDay(session),
        ),
      },
    );
    connectors['idea'] = _is.EndpointConnector(
      name: 'idea',
      endpoint: endpoints['idea']!,
      methodConnectors: {
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'category': _is.ParameterDescription(
              name: 'category',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['idea'] as _i4cjlrah.IdeaEndpoint).create(
                session,
                params['title'],
                params['category'],
              ),
        ),
        'list': _is.MethodConnector(
          name: 'list',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['idea'] as _i4cjlrah.IdeaEndpoint).list(session),
        ),
        'random': _is.MethodConnector(
          name: 'random',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['idea'] as _i4cjlrah.IdeaEndpoint).random(session),
        ),
      },
    );
  }
}
