/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:hello_serverpod_server/src/generated/ideas/idea.dart'
    as _iuxbenx8;
import 'package:hello_serverpod_server/src/generated/vocabulary/activity_calendar_day.dart'
    as _ie1tuqw1;
import 'package:hello_serverpod_server/src/generated/vocabulary/book.dart'
    as _is6z3q9k;
import 'package:hello_serverpod_server/src/generated/vocabulary/book_word.dart'
    as _ixv0ejxs;
import 'package:hello_serverpod_server/src/generated/vocabulary/cheat_sheet_entry.dart'
    as _igxk6pkg;
import 'package:hello_serverpod_server/src/generated/vocabulary/discovery_history_item.dart'
    as _ifugf27j;
import 'package:hello_serverpod_server/src/generated/vocabulary/search_history_item.dart'
    as _ihanz8w5;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'ideas/idea.dart' as _it64ixt2;
import 'vocabulary/activity_calendar_day.dart' as _igyv7vjb;
import 'vocabulary/book.dart' as _iyvujis2;
import 'vocabulary/book_word.dart' as _ilaotqc5;
import 'vocabulary/calendar_saved_word.dart' as _i4t117q6;
import 'vocabulary/cheat_sheet_entry.dart' as _i133qp60;
import 'vocabulary/discovery_history.dart' as _i8bmahz3;
import 'vocabulary/discovery_history_item.dart' as _i4wuesx3;
import 'vocabulary/paginated_saved_words.dart' as _isnhhvkc;
import 'vocabulary/power_word_item.dart' as _i9iqjf2o;
import 'vocabulary/quiz_attempt.dart' as _i8ywh0fp;
import 'vocabulary/quiz_stats.dart' as _ipiyh2pg;
import 'vocabulary/quiz_submission_result.dart' as _ittezv4u;
import 'vocabulary/saved_word.dart' as _ix40c7yx;
import 'vocabulary/saved_word_view.dart' as _i51g16wb;
import 'vocabulary/search_history.dart' as _i5k78j87;
import 'vocabulary/search_history_item.dart' as _icjqrztc;
import 'vocabulary/upgrade_challenge.dart' as _iixuy1xu;
import 'vocabulary/upgrade_challenge_view.dart' as _irk12but;
import 'vocabulary/word_details.dart' as _icjfd93m;
import 'vocabulary/word_entry.dart' as _i5o65a6k;
import 'vocabulary/word_lookup_exception.dart' as _ih5oo5x3;
import 'vocabulary/word_meaning_group.dart' as _i1vsbi36;
import 'vocabulary/word_meaning_item.dart' as _ikow52y8;
import 'vocabulary/word_relation.dart' as _iro0kc9l;
export 'ideas/idea.dart';
export 'vocabulary/activity_calendar_day.dart';
export 'vocabulary/book.dart';
export 'vocabulary/book_word.dart';
export 'vocabulary/calendar_saved_word.dart';
export 'vocabulary/cheat_sheet_entry.dart';
export 'vocabulary/discovery_history.dart';
export 'vocabulary/discovery_history_item.dart';
export 'vocabulary/paginated_saved_words.dart';
export 'vocabulary/power_word_item.dart';
export 'vocabulary/quiz_attempt.dart';
export 'vocabulary/quiz_stats.dart';
export 'vocabulary/quiz_submission_result.dart';
export 'vocabulary/saved_word.dart';
export 'vocabulary/saved_word_view.dart';
export 'vocabulary/search_history.dart';
export 'vocabulary/search_history_item.dart';
export 'vocabulary/upgrade_challenge.dart';
export 'vocabulary/upgrade_challenge_view.dart';
export 'vocabulary/word_details.dart';
export 'vocabulary/word_entry.dart';
export 'vocabulary/word_lookup_exception.dart';
export 'vocabulary/word_meaning_group.dart';
export 'vocabulary/word_meaning_item.dart';
export 'vocabulary/word_relation.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_it64ixt2.Idea>,
          _is.getType<_igyv7vjb.ActivityCalendarDay>,
          _is.getType<_iyvujis2.Book>,
          _is.getType<_ilaotqc5.BookWord>,
          _is.getType<_i4t117q6.CalendarSavedWord>,
          _is.getType<_i133qp60.CheatSheetEntry>,
          _is.getType<_i8bmahz3.DiscoveryHistory>,
          _is.getType<_i4wuesx3.DiscoveryHistoryItem>,
          _is.getType<_isnhhvkc.PaginatedSavedWords>,
          _is.getType<_i9iqjf2o.PowerWordItem>,
          _is.getType<_i8ywh0fp.QuizAttempt>,
          _is.getType<_ipiyh2pg.QuizStats>,
          _is.getType<_ittezv4u.QuizSubmissionResult>,
          _is.getType<_ix40c7yx.SavedWord>,
          _is.getType<_i51g16wb.SavedWordView>,
          _is.getType<_i5k78j87.SearchHistory>,
          _is.getType<_icjqrztc.SearchHistoryItem>,
          _is.getType<_iixuy1xu.UpgradeChallenge>,
          _is.getType<_irk12but.UpgradeChallengeView>,
          _is.getType<_icjfd93m.WordDetails>,
          _is.getType<_i5o65a6k.WordEntry>,
          _is.getType<_ih5oo5x3.WordLookupException>,
          _is.getType<_i1vsbi36.WordMeaningGroup>,
          _is.getType<_ikow52y8.WordMeaningItem>,
          _is.getType<_iro0kc9l.WordRelation>,
          _is.getType<_it64ixt2.Idea?>,
          _is.getType<_igyv7vjb.ActivityCalendarDay?>,
          _is.getType<_iyvujis2.Book?>,
          _is.getType<_ilaotqc5.BookWord?>,
          _is.getType<_i4t117q6.CalendarSavedWord?>,
          _is.getType<_i133qp60.CheatSheetEntry?>,
          _is.getType<_i8bmahz3.DiscoveryHistory?>,
          _is.getType<_i4wuesx3.DiscoveryHistoryItem?>,
          _is.getType<_isnhhvkc.PaginatedSavedWords?>,
          _is.getType<_i9iqjf2o.PowerWordItem?>,
          _is.getType<_i8ywh0fp.QuizAttempt?>,
          _is.getType<_ipiyh2pg.QuizStats?>,
          _is.getType<_ittezv4u.QuizSubmissionResult?>,
          _is.getType<_ix40c7yx.SavedWord?>,
          _is.getType<_i51g16wb.SavedWordView?>,
          _is.getType<_i5k78j87.SearchHistory?>,
          _is.getType<_icjqrztc.SearchHistoryItem?>,
          _is.getType<_iixuy1xu.UpgradeChallenge?>,
          _is.getType<_irk12but.UpgradeChallengeView?>,
          _is.getType<_icjfd93m.WordDetails?>,
          _is.getType<_i5o65a6k.WordEntry?>,
          _is.getType<_ih5oo5x3.WordLookupException?>,
          _is.getType<_i1vsbi36.WordMeaningGroup?>,
          _is.getType<_ikow52y8.WordMeaningItem?>,
          _is.getType<_iro0kc9l.WordRelation?>,
          _is.getType<List<_i4t117q6.CalendarSavedWord>>,
          _is.getType<List<_i9iqjf2o.PowerWordItem>>,
          _is.getType<List<_i51g16wb.SavedWordView>>,
          _is.getType<List<String>>,
          _is.getType<List<_i1vsbi36.WordMeaningGroup>>,
          _is.getType<List<_iro0kc9l.WordRelation>>,
          _is.getType<List<_ikow52y8.WordMeaningItem>>,
          _is.getType<List<_is6z3q9k.Book>>,
          _is.getType<List<_ixv0ejxs.BookWord>>,
          _is.getType<List<_ihanz8w5.SearchHistoryItem>>,
          _is.getType<List<_ie1tuqw1.ActivityCalendarDay>>,
          _is.getType<List<int>>,
          _is.getType<List<_ifugf27j.DiscoveryHistoryItem>>,
          _is.getType<List<_igxk6pkg.CheatSheetEntry>>,
          _is.getType<List<_iuxbenx8.Idea>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'Idea',
          'ActivityCalendarDay',
          'Book',
          'BookWord',
          'CalendarSavedWord',
          'CheatSheetEntry',
          'DiscoveryHistory',
          'DiscoveryHistoryItem',
          'PaginatedSavedWords',
          'PowerWordItem',
          'QuizAttempt',
          'QuizStats',
          'QuizSubmissionResult',
          'SavedWord',
          'SavedWordView',
          'SearchHistory',
          'SearchHistoryItem',
          'UpgradeChallenge',
          'UpgradeChallengeView',
          'WordDetails',
          'WordEntry',
          'WordLookupException',
          'WordMeaningGroup',
          'WordMeaningItem',
          'WordRelation',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'book',
      dartName: 'Book',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'author',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'book_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'book_word',
      dartName: 'BookWord',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'bookId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'wordEntryId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'pageNumber',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'contextSnippet',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'book_word_fk_0',
          columns: ['bookId'],
          referenceTable: 'book',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'book_word_fk_1',
          columns: ['wordEntryId'],
          referenceTable: 'word_entry',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'book_word_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'bookId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'wordEntryId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'discovery_history',
      dartName: 'DiscoveryHistory',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'wordEntryId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'action',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'discoveredAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'discovery_history_fk_0',
          columns: ['wordEntryId'],
          referenceTable: 'word_entry',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'discovery_history_user_time_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'discoveredAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'idea',
      dartName: 'Idea',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'quiz_attempt',
      dartName: 'QuizAttempt',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'challengeId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'selectedOption',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'isCorrect',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'attemptedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'quiz_attempt_fk_0',
          columns: ['challengeId'],
          referenceTable: 'upgrade_challenge',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'quiz_attempt_user_time_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'attemptedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'saved_word',
      dartName: 'SavedWord',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'wordEntryId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'note',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'source',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'savedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'saved_word_fk_0',
          columns: ['wordEntryId'],
          referenceTable: 'word_entry',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'saved_word_user_entry_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'wordEntryId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'saved_word_user_saved_at_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'savedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'search_history',
      dartName: 'SearchHistory',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'wordEntryId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'queryWord',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'searchedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'search_history_fk_0',
          columns: ['wordEntryId'],
          referenceTable: 'word_entry',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'search_history_user_time_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'searchedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'upgrade_challenge',
      dartName: 'UpgradeChallenge',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'basicWord',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'contextSentence',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'optionsJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'correctOption',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'explanation',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'difficulty',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'powerWordPackJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'upgrade_challenge_difficulty_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'difficulty',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'word_entry',
      dartName: 'WordEntry',
      schema: 'public',
      module: 'hello_serverpod',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'word',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'displayWord',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'ipa',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'audioUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'primaryPos',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'hindiMeaning',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'hindiTransliteration',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'simpleExplanation',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'meaningsJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'synonymsJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'antonymsJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'easierAlternativesJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'relatedWordsJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'examplesJson',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'usageNote',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'toneNote',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'confusedWordsNote',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'verificationStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'isSeedWord',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'word_entry_word_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'word',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _it64ixt2.Idea) {
      return _it64ixt2.Idea.fromJson(data) as T;
    }
    if (t == _igyv7vjb.ActivityCalendarDay) {
      return _igyv7vjb.ActivityCalendarDay.fromJson(data) as T;
    }
    if (t == _iyvujis2.Book) {
      return _iyvujis2.Book.fromJson(data) as T;
    }
    if (t == _ilaotqc5.BookWord) {
      return _ilaotqc5.BookWord.fromJson(data) as T;
    }
    if (t == _i4t117q6.CalendarSavedWord) {
      return _i4t117q6.CalendarSavedWord.fromJson(data) as T;
    }
    if (t == _i133qp60.CheatSheetEntry) {
      return _i133qp60.CheatSheetEntry.fromJson(data) as T;
    }
    if (t == _i8bmahz3.DiscoveryHistory) {
      return _i8bmahz3.DiscoveryHistory.fromJson(data) as T;
    }
    if (t == _i4wuesx3.DiscoveryHistoryItem) {
      return _i4wuesx3.DiscoveryHistoryItem.fromJson(data) as T;
    }
    if (t == _isnhhvkc.PaginatedSavedWords) {
      return _isnhhvkc.PaginatedSavedWords.fromJson(data) as T;
    }
    if (t == _i9iqjf2o.PowerWordItem) {
      return _i9iqjf2o.PowerWordItem.fromJson(data) as T;
    }
    if (t == _i8ywh0fp.QuizAttempt) {
      return _i8ywh0fp.QuizAttempt.fromJson(data) as T;
    }
    if (t == _ipiyh2pg.QuizStats) {
      return _ipiyh2pg.QuizStats.fromJson(data) as T;
    }
    if (t == _ittezv4u.QuizSubmissionResult) {
      return _ittezv4u.QuizSubmissionResult.fromJson(data) as T;
    }
    if (t == _ix40c7yx.SavedWord) {
      return _ix40c7yx.SavedWord.fromJson(data) as T;
    }
    if (t == _i51g16wb.SavedWordView) {
      return _i51g16wb.SavedWordView.fromJson(data) as T;
    }
    if (t == _i5k78j87.SearchHistory) {
      return _i5k78j87.SearchHistory.fromJson(data) as T;
    }
    if (t == _icjqrztc.SearchHistoryItem) {
      return _icjqrztc.SearchHistoryItem.fromJson(data) as T;
    }
    if (t == _iixuy1xu.UpgradeChallenge) {
      return _iixuy1xu.UpgradeChallenge.fromJson(data) as T;
    }
    if (t == _irk12but.UpgradeChallengeView) {
      return _irk12but.UpgradeChallengeView.fromJson(data) as T;
    }
    if (t == _icjfd93m.WordDetails) {
      return _icjfd93m.WordDetails.fromJson(data) as T;
    }
    if (t == _i5o65a6k.WordEntry) {
      return _i5o65a6k.WordEntry.fromJson(data) as T;
    }
    if (t == _ih5oo5x3.WordLookupException) {
      return _ih5oo5x3.WordLookupException.fromJson(data) as T;
    }
    if (t == _i1vsbi36.WordMeaningGroup) {
      return _i1vsbi36.WordMeaningGroup.fromJson(data) as T;
    }
    if (t == _ikow52y8.WordMeaningItem) {
      return _ikow52y8.WordMeaningItem.fromJson(data) as T;
    }
    if (t == _iro0kc9l.WordRelation) {
      return _iro0kc9l.WordRelation.fromJson(data) as T;
    }
    if (t == _is.getType<_it64ixt2.Idea?>()) {
      return (data != null ? _it64ixt2.Idea.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_igyv7vjb.ActivityCalendarDay?>()) {
      return (data != null
              ? _igyv7vjb.ActivityCalendarDay.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iyvujis2.Book?>()) {
      return (data != null ? _iyvujis2.Book.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ilaotqc5.BookWord?>()) {
      return (data != null ? _ilaotqc5.BookWord.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i4t117q6.CalendarSavedWord?>()) {
      return (data != null ? _i4t117q6.CalendarSavedWord.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i133qp60.CheatSheetEntry?>()) {
      return (data != null ? _i133qp60.CheatSheetEntry.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i8bmahz3.DiscoveryHistory?>()) {
      return (data != null ? _i8bmahz3.DiscoveryHistory.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i4wuesx3.DiscoveryHistoryItem?>()) {
      return (data != null
              ? _i4wuesx3.DiscoveryHistoryItem.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_isnhhvkc.PaginatedSavedWords?>()) {
      return (data != null
              ? _isnhhvkc.PaginatedSavedWords.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i9iqjf2o.PowerWordItem?>()) {
      return (data != null ? _i9iqjf2o.PowerWordItem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i8ywh0fp.QuizAttempt?>()) {
      return (data != null ? _i8ywh0fp.QuizAttempt.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ipiyh2pg.QuizStats?>()) {
      return (data != null ? _ipiyh2pg.QuizStats.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ittezv4u.QuizSubmissionResult?>()) {
      return (data != null
              ? _ittezv4u.QuizSubmissionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ix40c7yx.SavedWord?>()) {
      return (data != null ? _ix40c7yx.SavedWord.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i51g16wb.SavedWordView?>()) {
      return (data != null ? _i51g16wb.SavedWordView.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i5k78j87.SearchHistory?>()) {
      return (data != null ? _i5k78j87.SearchHistory.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_icjqrztc.SearchHistoryItem?>()) {
      return (data != null ? _icjqrztc.SearchHistoryItem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iixuy1xu.UpgradeChallenge?>()) {
      return (data != null ? _iixuy1xu.UpgradeChallenge.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_irk12but.UpgradeChallengeView?>()) {
      return (data != null
              ? _irk12but.UpgradeChallengeView.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_icjfd93m.WordDetails?>()) {
      return (data != null ? _icjfd93m.WordDetails.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i5o65a6k.WordEntry?>()) {
      return (data != null ? _i5o65a6k.WordEntry.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ih5oo5x3.WordLookupException?>()) {
      return (data != null
              ? _ih5oo5x3.WordLookupException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i1vsbi36.WordMeaningGroup?>()) {
      return (data != null ? _i1vsbi36.WordMeaningGroup.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ikow52y8.WordMeaningItem?>()) {
      return (data != null ? _ikow52y8.WordMeaningItem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iro0kc9l.WordRelation?>()) {
      return (data != null ? _iro0kc9l.WordRelation.fromJson(data) : null) as T;
    }
    if (t == List<_i4t117q6.CalendarSavedWord>) {
      return (data as List)
              .map((e) => deserialize<_i4t117q6.CalendarSavedWord>(e))
              .toList()
          as T;
    }
    if (t == List<_i9iqjf2o.PowerWordItem>) {
      return (data as List)
              .map((e) => deserialize<_i9iqjf2o.PowerWordItem>(e))
              .toList()
          as T;
    }
    if (t == List<_i51g16wb.SavedWordView>) {
      return (data as List)
              .map((e) => deserialize<_i51g16wb.SavedWordView>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i1vsbi36.WordMeaningGroup>) {
      return (data as List)
              .map((e) => deserialize<_i1vsbi36.WordMeaningGroup>(e))
              .toList()
          as T;
    }
    if (t == List<_iro0kc9l.WordRelation>) {
      return (data as List)
              .map((e) => deserialize<_iro0kc9l.WordRelation>(e))
              .toList()
          as T;
    }
    if (t == List<_ikow52y8.WordMeaningItem>) {
      return (data as List)
              .map((e) => deserialize<_ikow52y8.WordMeaningItem>(e))
              .toList()
          as T;
    }
    if (t == List<_is6z3q9k.Book>) {
      return (data as List).map((e) => deserialize<_is6z3q9k.Book>(e)).toList()
          as T;
    }
    if (t == List<_ixv0ejxs.BookWord>) {
      return (data as List)
              .map((e) => deserialize<_ixv0ejxs.BookWord>(e))
              .toList()
          as T;
    }
    if (t == List<_ihanz8w5.SearchHistoryItem>) {
      return (data as List)
              .map((e) => deserialize<_ihanz8w5.SearchHistoryItem>(e))
              .toList()
          as T;
    }
    if (t == List<_ie1tuqw1.ActivityCalendarDay>) {
      return (data as List)
              .map((e) => deserialize<_ie1tuqw1.ActivityCalendarDay>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_ifugf27j.DiscoveryHistoryItem>) {
      return (data as List)
              .map((e) => deserialize<_ifugf27j.DiscoveryHistoryItem>(e))
              .toList()
          as T;
    }
    if (t == List<_igxk6pkg.CheatSheetEntry>) {
      return (data as List)
              .map((e) => deserialize<_igxk6pkg.CheatSheetEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_iuxbenx8.Idea>) {
      return (data as List).map((e) => deserialize<_iuxbenx8.Idea>(e)).toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _it64ixt2.Idea => 'Idea',
      _igyv7vjb.ActivityCalendarDay => 'ActivityCalendarDay',
      _iyvujis2.Book => 'Book',
      _ilaotqc5.BookWord => 'BookWord',
      _i4t117q6.CalendarSavedWord => 'CalendarSavedWord',
      _i133qp60.CheatSheetEntry => 'CheatSheetEntry',
      _i8bmahz3.DiscoveryHistory => 'DiscoveryHistory',
      _i4wuesx3.DiscoveryHistoryItem => 'DiscoveryHistoryItem',
      _isnhhvkc.PaginatedSavedWords => 'PaginatedSavedWords',
      _i9iqjf2o.PowerWordItem => 'PowerWordItem',
      _i8ywh0fp.QuizAttempt => 'QuizAttempt',
      _ipiyh2pg.QuizStats => 'QuizStats',
      _ittezv4u.QuizSubmissionResult => 'QuizSubmissionResult',
      _ix40c7yx.SavedWord => 'SavedWord',
      _i51g16wb.SavedWordView => 'SavedWordView',
      _i5k78j87.SearchHistory => 'SearchHistory',
      _icjqrztc.SearchHistoryItem => 'SearchHistoryItem',
      _iixuy1xu.UpgradeChallenge => 'UpgradeChallenge',
      _irk12but.UpgradeChallengeView => 'UpgradeChallengeView',
      _icjfd93m.WordDetails => 'WordDetails',
      _i5o65a6k.WordEntry => 'WordEntry',
      _ih5oo5x3.WordLookupException => 'WordLookupException',
      _i1vsbi36.WordMeaningGroup => 'WordMeaningGroup',
      _ikow52y8.WordMeaningItem => 'WordMeaningItem',
      _iro0kc9l.WordRelation => 'WordRelation',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'hello_serverpod.',
        '',
      );
    }

    switch (data) {
      case _it64ixt2.Idea():
        return 'Idea';
      case _igyv7vjb.ActivityCalendarDay():
        return 'ActivityCalendarDay';
      case _iyvujis2.Book():
        return 'Book';
      case _ilaotqc5.BookWord():
        return 'BookWord';
      case _i4t117q6.CalendarSavedWord():
        return 'CalendarSavedWord';
      case _i133qp60.CheatSheetEntry():
        return 'CheatSheetEntry';
      case _i8bmahz3.DiscoveryHistory():
        return 'DiscoveryHistory';
      case _i4wuesx3.DiscoveryHistoryItem():
        return 'DiscoveryHistoryItem';
      case _isnhhvkc.PaginatedSavedWords():
        return 'PaginatedSavedWords';
      case _i9iqjf2o.PowerWordItem():
        return 'PowerWordItem';
      case _i8ywh0fp.QuizAttempt():
        return 'QuizAttempt';
      case _ipiyh2pg.QuizStats():
        return 'QuizStats';
      case _ittezv4u.QuizSubmissionResult():
        return 'QuizSubmissionResult';
      case _ix40c7yx.SavedWord():
        return 'SavedWord';
      case _i51g16wb.SavedWordView():
        return 'SavedWordView';
      case _i5k78j87.SearchHistory():
        return 'SearchHistory';
      case _icjqrztc.SearchHistoryItem():
        return 'SearchHistoryItem';
      case _iixuy1xu.UpgradeChallenge():
        return 'UpgradeChallenge';
      case _irk12but.UpgradeChallengeView():
        return 'UpgradeChallengeView';
      case _icjfd93m.WordDetails():
        return 'WordDetails';
      case _i5o65a6k.WordEntry():
        return 'WordEntry';
      case _ih5oo5x3.WordLookupException():
        return 'WordLookupException';
      case _i1vsbi36.WordMeaningGroup():
        return 'WordMeaningGroup';
      case _ikow52y8.WordMeaningItem():
        return 'WordMeaningItem';
      case _iro0kc9l.WordRelation():
        return 'WordRelation';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Idea') {
      return deserialize<_it64ixt2.Idea>(data['data']);
    }
    if (dataClassName == 'ActivityCalendarDay') {
      return deserialize<_igyv7vjb.ActivityCalendarDay>(data['data']);
    }
    if (dataClassName == 'Book') {
      return deserialize<_iyvujis2.Book>(data['data']);
    }
    if (dataClassName == 'BookWord') {
      return deserialize<_ilaotqc5.BookWord>(data['data']);
    }
    if (dataClassName == 'CalendarSavedWord') {
      return deserialize<_i4t117q6.CalendarSavedWord>(data['data']);
    }
    if (dataClassName == 'CheatSheetEntry') {
      return deserialize<_i133qp60.CheatSheetEntry>(data['data']);
    }
    if (dataClassName == 'DiscoveryHistory') {
      return deserialize<_i8bmahz3.DiscoveryHistory>(data['data']);
    }
    if (dataClassName == 'DiscoveryHistoryItem') {
      return deserialize<_i4wuesx3.DiscoveryHistoryItem>(data['data']);
    }
    if (dataClassName == 'PaginatedSavedWords') {
      return deserialize<_isnhhvkc.PaginatedSavedWords>(data['data']);
    }
    if (dataClassName == 'PowerWordItem') {
      return deserialize<_i9iqjf2o.PowerWordItem>(data['data']);
    }
    if (dataClassName == 'QuizAttempt') {
      return deserialize<_i8ywh0fp.QuizAttempt>(data['data']);
    }
    if (dataClassName == 'QuizStats') {
      return deserialize<_ipiyh2pg.QuizStats>(data['data']);
    }
    if (dataClassName == 'QuizSubmissionResult') {
      return deserialize<_ittezv4u.QuizSubmissionResult>(data['data']);
    }
    if (dataClassName == 'SavedWord') {
      return deserialize<_ix40c7yx.SavedWord>(data['data']);
    }
    if (dataClassName == 'SavedWordView') {
      return deserialize<_i51g16wb.SavedWordView>(data['data']);
    }
    if (dataClassName == 'SearchHistory') {
      return deserialize<_i5k78j87.SearchHistory>(data['data']);
    }
    if (dataClassName == 'SearchHistoryItem') {
      return deserialize<_icjqrztc.SearchHistoryItem>(data['data']);
    }
    if (dataClassName == 'UpgradeChallenge') {
      return deserialize<_iixuy1xu.UpgradeChallenge>(data['data']);
    }
    if (dataClassName == 'UpgradeChallengeView') {
      return deserialize<_irk12but.UpgradeChallengeView>(data['data']);
    }
    if (dataClassName == 'WordDetails') {
      return deserialize<_icjfd93m.WordDetails>(data['data']);
    }
    if (dataClassName == 'WordEntry') {
      return deserialize<_i5o65a6k.WordEntry>(data['data']);
    }
    if (dataClassName == 'WordLookupException') {
      return deserialize<_ih5oo5x3.WordLookupException>(data['data']);
    }
    if (dataClassName == 'WordMeaningGroup') {
      return deserialize<_i1vsbi36.WordMeaningGroup>(data['data']);
    }
    if (dataClassName == 'WordMeaningItem') {
      return deserialize<_ikow52y8.WordMeaningItem>(data['data']);
    }
    if (dataClassName == 'WordRelation') {
      return deserialize<_iro0kc9l.WordRelation>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('hello_serverpod', this);
    _iacs.Protocol().registerHostProtocol('hello_serverpod', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _it64ixt2.Idea:
        return _it64ixt2.Idea.t;
      case _iyvujis2.Book:
        return _iyvujis2.Book.t;
      case _ilaotqc5.BookWord:
        return _ilaotqc5.BookWord.t;
      case _i8bmahz3.DiscoveryHistory:
        return _i8bmahz3.DiscoveryHistory.t;
      case _i8ywh0fp.QuizAttempt:
        return _i8ywh0fp.QuizAttempt.t;
      case _ix40c7yx.SavedWord:
        return _ix40c7yx.SavedWord.t;
      case _i5k78j87.SearchHistory:
        return _i5k78j87.SearchHistory.t;
      case _iixuy1xu.UpgradeChallenge:
        return _iixuy1xu.UpgradeChallenge.t;
      case _i5o65a6k.WordEntry:
        return _i5o65a6k.WordEntry.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'hello_serverpod';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
