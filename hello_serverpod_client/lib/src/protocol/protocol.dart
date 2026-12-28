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
import 'package:hello_serverpod_client/src/protocol/vocabulary/search_history_item.dart'
    as _i5j56kdw;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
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
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_it64ixt2.Idea>,
          _isc.getType<_igyv7vjb.ActivityCalendarDay>,
          _isc.getType<_iyvujis2.Book>,
          _isc.getType<_ilaotqc5.BookWord>,
          _isc.getType<_i4t117q6.CalendarSavedWord>,
          _isc.getType<_i133qp60.CheatSheetEntry>,
          _isc.getType<_i8bmahz3.DiscoveryHistory>,
          _isc.getType<_i4wuesx3.DiscoveryHistoryItem>,
          _isc.getType<_isnhhvkc.PaginatedSavedWords>,
          _isc.getType<_i9iqjf2o.PowerWordItem>,
          _isc.getType<_i8ywh0fp.QuizAttempt>,
          _isc.getType<_ipiyh2pg.QuizStats>,
          _isc.getType<_ittezv4u.QuizSubmissionResult>,
          _isc.getType<_ix40c7yx.SavedWord>,
          _isc.getType<_i51g16wb.SavedWordView>,
          _isc.getType<_i5k78j87.SearchHistory>,
          _isc.getType<_icjqrztc.SearchHistoryItem>,
          _isc.getType<_iixuy1xu.UpgradeChallenge>,
          _isc.getType<_irk12but.UpgradeChallengeView>,
          _isc.getType<_icjfd93m.WordDetails>,
          _isc.getType<_i5o65a6k.WordEntry>,
          _isc.getType<_ih5oo5x3.WordLookupException>,
          _isc.getType<_i1vsbi36.WordMeaningGroup>,
          _isc.getType<_ikow52y8.WordMeaningItem>,
          _isc.getType<_iro0kc9l.WordRelation>,
          _isc.getType<_it64ixt2.Idea?>,
          _isc.getType<_igyv7vjb.ActivityCalendarDay?>,
          _isc.getType<_iyvujis2.Book?>,
          _isc.getType<_ilaotqc5.BookWord?>,
          _isc.getType<_i4t117q6.CalendarSavedWord?>,
          _isc.getType<_i133qp60.CheatSheetEntry?>,
          _isc.getType<_i8bmahz3.DiscoveryHistory?>,
          _isc.getType<_i4wuesx3.DiscoveryHistoryItem?>,
          _isc.getType<_isnhhvkc.PaginatedSavedWords?>,
          _isc.getType<_i9iqjf2o.PowerWordItem?>,
          _isc.getType<_i8ywh0fp.QuizAttempt?>,
          _isc.getType<_ipiyh2pg.QuizStats?>,
          _isc.getType<_ittezv4u.QuizSubmissionResult?>,
          _isc.getType<_ix40c7yx.SavedWord?>,
          _isc.getType<_i51g16wb.SavedWordView?>,
          _isc.getType<_i5k78j87.SearchHistory?>,
          _isc.getType<_icjqrztc.SearchHistoryItem?>,
          _isc.getType<_iixuy1xu.UpgradeChallenge?>,
          _isc.getType<_irk12but.UpgradeChallengeView?>,
          _isc.getType<_icjfd93m.WordDetails?>,
          _isc.getType<_i5o65a6k.WordEntry?>,
          _isc.getType<_ih5oo5x3.WordLookupException?>,
          _isc.getType<_i1vsbi36.WordMeaningGroup?>,
          _isc.getType<_ikow52y8.WordMeaningItem?>,
          _isc.getType<_iro0kc9l.WordRelation?>,
          _isc.getType<List<_i4t117q6.CalendarSavedWord>>,
          _isc.getType<List<_i9iqjf2o.PowerWordItem>>,
          _isc.getType<List<_i51g16wb.SavedWordView>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_i1vsbi36.WordMeaningGroup>>,
          _isc.getType<List<_iro0kc9l.WordRelation>>,
          _isc.getType<List<_ikow52y8.WordMeaningItem>>,
          _isc.getType<List<_i3eysqik.Book>>,
          _isc.getType<List<_i08mzfcz.BookWord>>,
          _isc.getType<List<_i5j56kdw.SearchHistoryItem>>,
          _isc.getType<List<_i9gjpsno.ActivityCalendarDay>>,
          _isc.getType<List<int>>,
          _isc.getType<List<_iquxksrk.DiscoveryHistoryItem>>,
          _isc.getType<List<_ia8sju2w.CheatSheetEntry>>,
          _isc.getType<List<_iygbz4re.Idea>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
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

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _isc.getType<_it64ixt2.Idea?>()) {
      return (data != null ? _it64ixt2.Idea.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igyv7vjb.ActivityCalendarDay?>()) {
      return (data != null
              ? _igyv7vjb.ActivityCalendarDay.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iyvujis2.Book?>()) {
      return (data != null ? _iyvujis2.Book.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ilaotqc5.BookWord?>()) {
      return (data != null ? _ilaotqc5.BookWord.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i4t117q6.CalendarSavedWord?>()) {
      return (data != null ? _i4t117q6.CalendarSavedWord.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i133qp60.CheatSheetEntry?>()) {
      return (data != null ? _i133qp60.CheatSheetEntry.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8bmahz3.DiscoveryHistory?>()) {
      return (data != null ? _i8bmahz3.DiscoveryHistory.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i4wuesx3.DiscoveryHistoryItem?>()) {
      return (data != null
              ? _i4wuesx3.DiscoveryHistoryItem.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_isnhhvkc.PaginatedSavedWords?>()) {
      return (data != null
              ? _isnhhvkc.PaginatedSavedWords.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i9iqjf2o.PowerWordItem?>()) {
      return (data != null ? _i9iqjf2o.PowerWordItem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8ywh0fp.QuizAttempt?>()) {
      return (data != null ? _i8ywh0fp.QuizAttempt.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ipiyh2pg.QuizStats?>()) {
      return (data != null ? _ipiyh2pg.QuizStats.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ittezv4u.QuizSubmissionResult?>()) {
      return (data != null
              ? _ittezv4u.QuizSubmissionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ix40c7yx.SavedWord?>()) {
      return (data != null ? _ix40c7yx.SavedWord.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i51g16wb.SavedWordView?>()) {
      return (data != null ? _i51g16wb.SavedWordView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i5k78j87.SearchHistory?>()) {
      return (data != null ? _i5k78j87.SearchHistory.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_icjqrztc.SearchHistoryItem?>()) {
      return (data != null ? _icjqrztc.SearchHistoryItem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iixuy1xu.UpgradeChallenge?>()) {
      return (data != null ? _iixuy1xu.UpgradeChallenge.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_irk12but.UpgradeChallengeView?>()) {
      return (data != null
              ? _irk12but.UpgradeChallengeView.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_icjfd93m.WordDetails?>()) {
      return (data != null ? _icjfd93m.WordDetails.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5o65a6k.WordEntry?>()) {
      return (data != null ? _i5o65a6k.WordEntry.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ih5oo5x3.WordLookupException?>()) {
      return (data != null
              ? _ih5oo5x3.WordLookupException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i1vsbi36.WordMeaningGroup?>()) {
      return (data != null ? _i1vsbi36.WordMeaningGroup.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ikow52y8.WordMeaningItem?>()) {
      return (data != null ? _ikow52y8.WordMeaningItem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iro0kc9l.WordRelation?>()) {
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
    if (t == List<_i3eysqik.Book>) {
      return (data as List).map((e) => deserialize<_i3eysqik.Book>(e)).toList()
          as T;
    }
    if (t == List<_i08mzfcz.BookWord>) {
      return (data as List)
              .map((e) => deserialize<_i08mzfcz.BookWord>(e))
              .toList()
          as T;
    }
    if (t == List<_i5j56kdw.SearchHistoryItem>) {
      return (data as List)
              .map((e) => deserialize<_i5j56kdw.SearchHistoryItem>(e))
              .toList()
          as T;
    }
    if (t == List<_i9gjpsno.ActivityCalendarDay>) {
      return (data as List)
              .map((e) => deserialize<_i9gjpsno.ActivityCalendarDay>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_iquxksrk.DiscoveryHistoryItem>) {
      return (data as List)
              .map((e) => deserialize<_iquxksrk.DiscoveryHistoryItem>(e))
              .toList()
          as T;
    }
    if (t == List<_ia8sju2w.CheatSheetEntry>) {
      return (data as List)
              .map((e) => deserialize<_ia8sju2w.CheatSheetEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_iygbz4re.Idea>) {
      return (data as List).map((e) => deserialize<_iygbz4re.Idea>(e)).toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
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
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('hello_serverpod', this);
    _iacc.Protocol().registerHostProtocol('hello_serverpod', this);
  }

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
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
