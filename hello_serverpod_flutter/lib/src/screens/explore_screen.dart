import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

import '../core/app_constants.dart';
import '../core/pronunciation_player.dart';
import '../data/vocabulary_repository.dart';
import '../theme/lexicon_theme.dart';
import '../theme/lexicon_theme_controller.dart';
import '../widgets/auth_sheet.dart';
import '../widgets/lexicon_hero.dart';
import '../widgets/word_detail_view.dart';

/// Primary dictionary & bilingual lookup experience for Wordkeep.
///
/// Accessible immediately to both guests and signed-in users. Pairs the
/// interactive 3D/2.5D [LexiconHero] with scroll-linked parallax, Word of the Day
/// discovery, and the editorial [WordDetailView].
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.repository,
    required this.pronunciationPlayer,
    this.themeController,
    this.pendingWord,
    this.pendingRecordHistory = true,
    this.onPendingWordConsumed,
    this.forceDisableAnimations,
  });

  final VocabularyRepository repository;
  final PronunciationPlayer pronunciationPlayer;
  final LexiconThemeController? themeController;
  final String? pendingWord;
  final bool pendingRecordHistory;
  final VoidCallback? onPendingWordConsumed;
  final bool? forceDisableAnimations;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollOffset = ValueNotifier<double>(0.0);
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  final List<String> _sessionRecentWords = <String>[];
  List<String> _accountRecentWords = <String>[];

  WordDetails? _wordOfTheDay;
  WordDetails? _currentDetails;
  bool _isSearching = false;
  bool _isSaving = false;
  String? _errorMessage;
  String _lastAttemptedWord = '';
  bool _lastRecordHistory = true;
  bool _wasAuthenticated = false;
  int _activeSearchToken = 0;

  @override
  void initState() {
    super.initState();
    _wasAuthenticated = widget.repository.isAuthenticated;
    _scrollController.addListener(_handleScroll);
    widget.repository.authListenable.addListener(_handleAuthChanged);

    unawaited(_loadInitialContext());

    if (widget.pendingWord != null && widget.pendingWord!.trim().isNotEmpty) {
      final word = widget.pendingWord!;
      final record = widget.pendingRecordHistory;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onPendingWordConsumed?.call();
        _triggerSearch(word, recordHistory: record);
      });
    }
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      oldWidget.repository.authListenable.removeListener(_handleAuthChanged);
      widget.repository.authListenable.addListener(_handleAuthChanged);
      _wasAuthenticated = widget.repository.isAuthenticated;
      unawaited(_loadInitialContext());
    }

    final nextPending = widget.pendingWord?.trim();
    if (nextPending != null && nextPending.isNotEmpty) {
      final record = widget.pendingRecordHistory;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onPendingWordConsumed?.call();
        _triggerSearch(nextPending, recordHistory: record);
      });
    }
  }

  @override
  void dispose() {
    widget.repository.authListenable.removeListener(_handleAuthChanged);
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _scrollOffset.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    _scrollOffset.value = _scrollController.offset;
  }

  void _handleAuthChanged() {
    final nowAuth = widget.repository.isAuthenticated;
    if (nowAuth == _wasAuthenticated) return;
    _wasAuthenticated = nowAuth;

    if (nowAuth) {
      unawaited(_refreshRecentHistory());
    } else if (mounted) {
      setState(() {
        _accountRecentWords = <String>[];
        final current = _currentDetails;
        if (current != null && current.isSaved) {
          _currentDetails = current.copyWith(
            isSaved: false,
            savedWordId: null,
            savedNote: null,
            savedAt: null,
          );
        }
      });
    }

    final current = _currentDetails;
    final entryId = current?.entry.id;
    if (nowAuth && entryId != null) {
      unawaited(_refreshCurrentWordState(entryId));
    }
    unawaited(_loadWordOfTheDay());
  }

  Future<void> _loadInitialContext() async {
    await Future.wait<void>(<Future<void>>[
      _loadWordOfTheDay(),
      if (widget.repository.isAuthenticated) _refreshRecentHistory(),
    ]);
  }

  Future<void> _loadWordOfTheDay() async {
    try {
      final wotd = await widget.repository.getWordOfTheDay();
      if (!mounted) return;
      setState(() {
        _wordOfTheDay = wotd;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _wordOfTheDay = null;
      });
    }
  }

  Future<void> _refreshRecentHistory() async {
    if (!widget.repository.isAuthenticated) return;
    try {
      final items = await widget.repository.getSearchHistory(limit: 8);
      if (!mounted) return;
      final unique = <String>[];
      final seen = <String>{};
      for (final item in items) {
        final word = item.wordEntry.displayWord.trim();
        final lower = word.toLowerCase();
        if (word.isNotEmpty && seen.add(lower)) {
          unique.add(word);
        }
        if (unique.length >= 6) break;
      }
      setState(() {
        _accountRecentWords = unique;
      });
    } catch (_) {
      // Keep existing chips silently if history lookup fails.
    }
  }

  Future<void> _refreshCurrentWordState(int wordEntryId) async {
    try {
      final refreshed = await widget.repository.getWordById(wordEntryId);
      if (!mounted) return;
      if (_currentDetails?.entry.id == wordEntryId) {
        setState(() {
          _currentDetails = refreshed;
        });
      }
    } catch (_) {
      // Ignore silent background sync errors.
    }
  }

  void _recordSessionWord(String displayWord) {
    final trimmed = displayWord.trim();
    if (trimmed.isEmpty) return;
    final lower = trimmed.toLowerCase();
    _sessionRecentWords.removeWhere((w) => w.toLowerCase() == lower);
    _sessionRecentWords.insert(0, trimmed);
    if (_sessionRecentWords.length > 6) {
      _sessionRecentWords.removeRange(6, _sessionRecentWords.length);
    }
  }

  Future<void> _triggerSearch(
    String rawQuery, {
    bool recordHistory = true,
  }) async {
    final trimmed = rawQuery.trim();
    _searchController.text = trimmed;
    _searchController.selection = TextSelection.collapsed(
      offset: trimmed.length,
    );

    if (trimmed.isEmpty) {
      setState(() {
        _activeSearchToken += 1;
        _isSearching = false;
        _currentDetails = null;
        _lastAttemptedWord = '';
        _lastRecordHistory = recordHistory;
        _errorMessage = 'Please enter a valid English word to explore.';
      });
      return;
    }

    final token = ++_activeSearchToken;
    setState(() {
      _isSearching = true;
      _errorMessage = null;
      _lastAttemptedWord = trimmed;
      _lastRecordHistory = recordHistory;
    });

    try {
      final details = await widget.repository.searchWord(
        trimmed,
        recordHistory: recordHistory,
      );
      if (!mounted || token != _activeSearchToken) return;
      setState(() {
        _isSearching = false;
        _currentDetails = details;
        _errorMessage = null;
        if (recordHistory) {
          _recordSessionWord(details.entry.displayWord);
        }
      });
      if (recordHistory && widget.repository.isAuthenticated) {
        unawaited(_refreshRecentHistory());
      }
    } catch (error) {
      if (!mounted || token != _activeSearchToken) return;
      setState(() {
        _isSearching = false;
        _currentDetails = null;
        _errorMessage = formatFriendlyError(error);
      });
    }
  }

  Future<void> _handleToggleSave() async {
    final details = _currentDetails;
    if (details == null || _isSaving) return;

    if (!widget.repository.isAuthenticated) {
      final signedIn = await showAuthDialog(
        context,
        widget.repository,
        subtitle:
            'Sign in to save "${details.entry.displayWord}" to your personal $appName collection.',
      );
      if (!mounted || !signedIn) return;
      final entryId = details.entry.id;
      if (entryId == null) return;
      await _refreshCurrentWordState(entryId);
      if (!mounted || (_currentDetails?.isSaved ?? false)) return;
    }

    final target = _currentDetails;
    final entryId = target?.entry.id;
    if (target == null || entryId == null) return;

    setState(() => _isSaving = true);
    try {
      if (target.isSaved) {
        await widget.repository.removeSavedWord(entryId);
        if (!mounted) return;
        setState(() {
          _isSaving = false;
          _currentDetails = target.copyWith(
            isSaved: false,
            savedWordId: null,
            savedNote: null,
            savedAt: null,
          );
        });
        _showSnack('Removed "${target.entry.displayWord}" from collection.');
      } else {
        final savedView = await widget.repository.saveWord(
          entryId,
          source: 'explore',
        );
        if (!mounted) return;
        setState(() {
          _isSaving = false;
          _currentDetails = savedView.details;
        });
        _showSnack('Saved "${target.entry.displayWord}" to your collection.');
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showSnack(formatFriendlyError(error), isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final palette = context.palette;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: isError
            ? (palette.isMonochrome ? palette.errorBg : LexiconColors.errorCrimson)
            : (palette.isMonochrome
                  ? const Color(0xFFF5F5F7)
                  : LexiconColors.obsidianInk),
        content: Text(
          message,
          style: TextStyle(
            color: isError
                ? (palette.isMonochrome ? palette.errorFg : Colors.white)
                : (palette.isMonochrome
                      ? const Color(0xFF0D0D0F)
                      : LexiconColors.canvasParchment),
          ),
        ),
      ),
    );
  }

  List<String> get _effectiveRecentWords {
    if (widget.repository.isAuthenticated && _accountRecentWords.isNotEmpty) {
      return _accountRecentWords;
    }
    return _sessionRecentWords;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= kHeroDesktopBreakpoint;
        final horizontalPadding = isWide ? 32.0 : 16.0;

        return Scrollbar(
          controller: _scrollController,
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              isWide ? 28 : 14,
              horizontalPadding,
              isWide ? 32 : 40,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    LexiconHero(
                      searchController: _searchController,
                      searchFocusNode: _searchFocusNode,
                      onSearchSubmit: (value) =>
                          _triggerSearch(value, recordHistory: true),
                      onChipTap: (word) =>
                          _triggerSearch(word, recordHistory: true),
                      recentWords: _effectiveRecentWords,
                      isLoading: _isSearching,
                      scrollOffset: _scrollOffset,
                      forceDisableAnimations: widget.forceDisableAnimations,
                      themeController: widget.themeController,
                      wordOfTheDayLabel: _wordOfTheDay?.entry.displayWord,
                      onWordOfTheDayTap: _wordOfTheDay == null
                          ? null
                          : () => _triggerSearch(
                              _wordOfTheDay!.entry.word,
                              recordHistory: true,
                            ),
                    ),
                    const SizedBox(height: 22),
                    _buildResultStage(context),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildResultStage(BuildContext context) {
    if (_isSearching) {
      return const WordDetailSkeleton();
    }

    if (_errorMessage != null) {
      return WordErrorCard(
        title: _lastAttemptedWord.isEmpty
            ? 'Enter a word'
            : 'Could not look up “$_lastAttemptedWord”',
        message: _errorMessage!,
        retryLabel: _lastAttemptedWord.isEmpty
            ? 'Focus Search'
            : 'Retry Lookup',
        onRetry: _lastAttemptedWord.isEmpty
            ? () => _searchFocusNode.requestFocus()
            : () => _triggerSearch(
                _lastAttemptedWord,
                recordHistory: _lastRecordHistory,
              ),
      );
    }

    final details = _currentDetails;
    if (details != null) {
      final disableAnimations =
          (widget.forceDisableAnimations ?? false) ||
          (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
      return AnimatedSwitcher(
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 240),
        child: KeyedSubtree(
          key: ValueKey<String>(
            '${details.entry.word}_${details.isSaved}_${details.savedNote ?? ''}',
          ),
          child: WordDetailView(
            details: details,
            pronunciationPlayer: widget.pronunciationPlayer,
            isSaving: _isSaving,
            onToggleSave: _handleToggleSave,
            onLookupRelatedWord: (word) {
              _triggerSearch(word, recordHistory: true);
              if (_scrollController.hasClients) {
                unawaited(
                  _scrollController.animateTo(
                    0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                  ),
                );
              }
            },
          ),
        ),
      );
    }

    return _ExploreWelcomePanel(
      wordOfTheDay: _wordOfTheDay,
      onExploreWord: (word) => _triggerSearch(word, recordHistory: true),
      onFocusSearch: () => _searchFocusNode.requestFocus(),
    );
  }
}

class _ExploreWelcomePanel extends StatelessWidget {
  const _ExploreWelcomePanel({
    required this.wordOfTheDay,
    required this.onExploreWord,
    required this.onFocusSearch,
  });

  final WordDetails? wordOfTheDay;
  final ValueChanged<String> onExploreWord;
  final VoidCallback onFocusSearch;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final wotd = wordOfTheDay;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= kHeroDesktopBreakpoint;
        final isLargeDesktop = constraints.maxWidth >= 1100;

        final guideCard = Container(
          padding: EdgeInsets.all(isWide ? 26 : 20),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'THREE-LAYER LEXICON ENGINE',
                    style: LexiconTheme.monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: palette.isMonochrome
                          ? palette.mutedInk
                          : LexiconColors.cobalt,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Look up any word to unlock its living dossier.',
                    style: LexiconTheme.serifStyle(
                      fontSize: isLargeDesktop ? 26 : 22,
                      fontWeight: FontWeight.w700,
                      height: 1.18,
                      color: palette.headingInk,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Every entry pairs verified dictionary phonetics & audio with '
                    'concise Hindi nuance, tone guidance, commonly confused words, '
                    'and clickable synonyms & contrasts.',
                    style: LexiconTheme.sansStyle(
                      fontSize: isLargeDesktop ? 15.5 : 14.5,
                      color: palette.bodyInk,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    OutlinedButton.icon(
                      onPressed: onFocusSearch,
                      icon: const Icon(Icons.search_rounded, size: 18),
                      label: const Text('Type a word above'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

        if (wotd == null) {
          return guideCard;
        }

        final dailyCard = Container(
          padding: EdgeInsets.all(isWide ? 26 : 20),
          decoration: BoxDecoration(
            color: palette.highlightBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.highlightBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: palette.sparkle,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'WORD OF THE DAY',
                        style: LexiconTheme.monoStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: palette.highlightFg.withValues(alpha: 0.82),
                          letterSpacing: 0.7,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    wotd.entry.displayWord,
                    style: LexiconTheme.serifStyle(
                      fontSize: isLargeDesktop ? 34 : 28,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      color: palette.highlightFg,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        wotd.entry.primaryPos.toUpperCase(),
                        style: LexiconTheme.monoStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: palette.highlightFg,
                        ),
                      ),
                      if (wotd.entry.hindiMeaning.trim().isNotEmpty)
                        Text(
                          wotd.entry.hindiMeaning.trim(),
                          style: LexiconTheme.sansStyle(
                            fontSize: isLargeDesktop ? 16 : 15,
                            fontWeight: FontWeight.w600,
                            color: palette.highlightFg,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    wotd.entry.simpleExplanation.trim(),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: LexiconTheme.sansStyle(
                      fontSize: isLargeDesktop ? 15.5 : 14.5,
                      color: palette.highlightBodyFg,
                      height: 1.48,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: FilledButton.icon(
                  key: const ValueKey<String>('explore_wotd_button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.accent,
                    foregroundColor: palette.onAccent,
                  ),
                  onPressed: () => onExploreWord(wotd.entry.word),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                  label: const Text('Inspect Full Entry'),
                ),
              ),
            ],
          ),
        );

        if (!isWide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              dailyCard,
              const SizedBox(height: 16),
              guideCard,
            ],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(flex: 6, child: guideCard),
              const SizedBox(width: 24),
              Expanded(flex: 5, child: dailyCard),
            ],
          ),
        );
      },
    );
  }
}
