import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

import '../core/app_constants.dart';
import '../data/vocabulary_repository.dart';
import '../theme/lexicon_theme.dart';
import '../widgets/auth_sheet.dart';
import '../widgets/word_detail_view.dart';

enum _CollectionTab {
  savedWords,
  searchHistory,
  readingCompanion,
}

/// Personal vocabulary vault, isolated Search History, and Phase 2 Reading
/// Companion preview.
///
/// Guests see a non-blocking editorial sign-in invitation via [AuthPanel];
/// signed-in users manage saved words, notes, filters, and search history.
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({
    super.key,
    required this.repository,
    required this.onOpenWord,
    this.forceDisableAnimations,
  });

  final VocabularyRepository repository;
  final void Function(String word, {bool recordHistory}) onOpenWord;
  final bool? forceDisableAnimations;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  _CollectionTab _activeTab = _CollectionTab.savedWords;
  bool _wasAuthenticated = false;

  // Saved words state
  List<SavedWordView> _savedItems = <SavedWordView>[];
  int _totalSavedCount = 0;
  bool _hasMoreSaved = false;
  bool _isLoadingSaved = false;
  bool _isLoadingMore = false;
  String? _savedError;
  String _selectedPos = 'all';
  String _selectedSource = 'all';
  String _sortBy = 'newest';

  // Search history state
  List<SearchHistoryItem> _historyItems = <SearchHistoryItem>[];
  bool _isLoadingHistory = false;
  String? _historyError;
  bool _isClearingHistory = false;
  final Set<int> _savingHistoryIds = <int>{};
  final Set<int> _deletingHistoryIds = <int>{};
  final Set<int> _collapsingHistoryIds = <int>{};

  // Reading companion preview state
  List<Book> _books = <Book>[];
  bool _isLoadingBooks = false;
  String? _booksError;

  static const List<String> _posFilters = <String>[
    'all',
    'noun',
    'verb',
    'adjective',
    'adverb',
  ];

  static const List<String> _sourceFilters = <String>[
    'all',
    'explore',
    'discover',
    'game_lab',
  ];

  @override
  void initState() {
    super.initState();
    _wasAuthenticated = widget.repository.isAuthenticated;
    widget.repository.authListenable.addListener(_handleAuthChanged);
    if (_wasAuthenticated) {
      unawaited(_loadAllAuthenticatedData());
    }
  }

  @override
  void didUpdateWidget(covariant CollectionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      oldWidget.repository.authListenable.removeListener(_handleAuthChanged);
      widget.repository.authListenable.addListener(_handleAuthChanged);
      _wasAuthenticated = widget.repository.isAuthenticated;
      if (_wasAuthenticated) {
        unawaited(_loadAllAuthenticatedData());
      }
    }
  }

  @override
  void dispose() {
    widget.repository.authListenable.removeListener(_handleAuthChanged);
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _handleAuthChanged() {
    final nowAuth = widget.repository.isAuthenticated;
    if (nowAuth == _wasAuthenticated) return;
    _wasAuthenticated = nowAuth;

    if (nowAuth) {
      unawaited(_loadAllAuthenticatedData());
    } else if (mounted) {
      setState(() {
        _savedItems = <SavedWordView>[];
        _totalSavedCount = 0;
        _hasMoreSaved = false;
        _historyItems = <SearchHistoryItem>[];
        _books = <Book>[];
        _savedError = null;
        _historyError = null;
        _booksError = null;
      });
    }
  }

  Future<void> _loadAllAuthenticatedData() async {
    await Future.wait<void>(<Future<void>>[
      _loadSavedWords(reset: true),
      _loadSearchHistory(),
      _loadBooks(),
    ]);
  }

  Future<void> _loadSavedWords({required bool reset}) async {
    if (!widget.repository.isAuthenticated) return;
    if (reset) {
      setState(() {
        _isLoadingSaved = true;
        _savedError = null;
      });
    } else {
      if (_isLoadingMore || !_hasMoreSaved) return;
      setState(() => _isLoadingMore = true);
    }

    try {
      final queryText = _searchController.text.trim();
      final result = await widget.repository.getSavedWords(
        query: queryText.isEmpty ? null : queryText,
        pos: _selectedPos == 'all' ? null : _selectedPos,
        source: _selectedSource == 'all' ? null : _selectedSource,
        sortBy: _sortBy,
        limit: 20,
        offset: reset ? 0 : _savedItems.length,
      );
      if (!mounted) return;
      setState(() {
        _isLoadingSaved = false;
        _isLoadingMore = false;
        _savedError = null;
        _totalSavedCount = result.totalCount;
        _hasMoreSaved = result.hasMore;
        _savedItems = reset
            ? result.items
            : <SavedWordView>[..._savedItems, ...result.items];
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingSaved = false;
        _isLoadingMore = false;
        _savedError = formatFriendlyError(error);
      });
    }
  }

  Future<void> _loadSearchHistory() async {
    if (!widget.repository.isAuthenticated) return;
    setState(() {
      _isLoadingHistory = true;
      _historyError = null;
    });

    try {
      final items = await widget.repository.getSearchHistory(limit: 40);
      if (!mounted) return;
      setState(() {
        _isLoadingHistory = false;
        _historyItems = items;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingHistory = false;
        _historyError = formatFriendlyError(error);
      });
    }
  }

  Future<void> _loadBooks() async {
    if (!widget.repository.isAuthenticated) return;
    setState(() {
      _isLoadingBooks = true;
      _booksError = null;
    });

    try {
      final books = await widget.repository.listBooks();
      if (!mounted) return;
      setState(() {
        _isLoadingBooks = false;
        _books = books;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingBooks = false;
        _booksError = formatFriendlyError(error);
      });
    }
  }

  void _onSearchQueryChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 280), () {
      if (mounted) {
        unawaited(_loadSavedWords(reset: true));
      }
    });
  }

  Future<void> _editNoteDialog(SavedWordView view) async {
    final savedWordId = view.savedWord.id;
    if (savedWordId == null) return;

    final updated = await showDialog<SavedWordView>(
      context: context,
      builder: (dialogContext) => _EditNoteDialog(
        displayWord: view.details.entry.displayWord,
        initialNote: view.savedWord.note ?? '',
        onSubmit: (noteValue) =>
            widget.repository.updateNote(savedWordId, noteValue),
      ),
    );

    if (updated == null || !mounted) return;
    setState(() {
      _savedItems = _savedItems
          .map(
            (item) =>
                item.savedWord.id == updated.savedWord.id ? updated : item,
          )
          .toList(growable: false);
    });
    _showSnack('Updated note for "${updated.details.entry.displayWord}".');
  }

  Future<void> _removeSavedWord(SavedWordView view) async {
    final entryId = view.details.entry.id;
    if (entryId == null) return;

    try {
      await widget.repository.removeSavedWord(entryId);
      if (!mounted) return;
      setState(() {
        _savedItems = _savedItems
            .where((item) => item.details.entry.id != entryId)
            .toList(growable: false);
        _totalSavedCount = (_totalSavedCount - 1).clamp(0, 1 << 30);
      });
      _showSnack(
        'Removed "${view.details.entry.displayWord}" from collection.',
      );
      unawaited(_loadSearchHistory());
    } catch (error) {
      if (!mounted) return;
      _showSnack(formatFriendlyError(error), isError: true);
    }
  }

  Future<void> _saveFromHistory(SearchHistoryItem item) async {
    final entryId = item.wordEntry.id;
    if (entryId == null || _savingHistoryIds.contains(item.id)) return;

    setState(() => _savingHistoryIds.add(item.id));
    try {
      await widget.repository.saveWord(entryId, source: 'explore');
      if (!mounted) return;
      setState(() {
        _savingHistoryIds.remove(item.id);
        _historyItems = _historyItems
            .map(
              (row) => row.wordEntry.id == entryId
                  ? row.copyWith(isSaved: true)
                  : row,
            )
            .toList(growable: false);
      });
      _showSnack('Saved "${item.wordEntry.displayWord}" to your collection.');
      unawaited(_loadSavedWords(reset: true));
    } catch (error) {
      if (!mounted) return;
      setState(() => _savingHistoryIds.remove(item.id));
      _showSnack(formatFriendlyError(error), isError: true);
    }
  }

  Future<void> _deleteHistoryItem(SearchHistoryItem item) async {
    final historyId = item.id;
    if (_deletingHistoryIds.contains(historyId) || _isClearingHistory) return;

    final originalIndex = _historyItems.indexWhere((row) => row.id == historyId);
    if (originalIndex < 0) return;

    final disableAnimations =
        (widget.forceDisableAnimations ?? false) ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    setState(() {
      _deletingHistoryIds.add(historyId);
      if (!disableAnimations) {
        _collapsingHistoryIds.add(historyId);
      }
    });

    final collapseDelay = disableAnimations
        ? Future<void>.value()
        : Future<void>.delayed(const Duration(milliseconds: 220));

    try {
      final deleted = await widget.repository.deleteSearchHistoryEntry(
        historyId,
      );
      await collapseDelay;
      if (!mounted) return;
      if (!deleted) {
        setState(() {
          _deletingHistoryIds.remove(historyId);
          _collapsingHistoryIds.remove(historyId);
        });
        _showSnack(
          'Could not remove "${item.wordEntry.displayWord}" from search history.',
          isError: true,
        );
        return;
      }

      setState(() {
        _deletingHistoryIds.remove(historyId);
        _collapsingHistoryIds.remove(historyId);
        _historyItems = _historyItems
            .where((row) => row.id != historyId)
            .toList(growable: false);
      });
      _showSnack(
        'Removed "${item.wordEntry.displayWord}" from search history',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _deletingHistoryIds.remove(historyId);
        _collapsingHistoryIds.remove(historyId);
        // Ensure row remains present at its original index if anything changed.
        if (!_historyItems.any((row) => row.id == historyId)) {
          final restored = List<SearchHistoryItem>.of(_historyItems);
          final insertAt = originalIndex.clamp(0, restored.length);
          restored.insert(insertAt, item);
          _historyItems = restored;
        }
      });
      _showSnack(formatFriendlyError(error), isError: true);
    }
  }

  Future<void> _confirmClearHistory() async {
    if (_historyItems.isEmpty || _isClearingHistory) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Clear search history?',
          style: LexiconTheme.serifStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'This removes your chronological search log only. Your Saved Words '
          'and Discovery History will remain intact.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey<String>('confirm_clear_history_button'),
            style: FilledButton.styleFrom(
              backgroundColor: context.palette.errorFg,
              foregroundColor: context.palette.isMonochrome
                  ? const Color(0xFF0D0D0F)
                  : Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear History'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isClearingHistory = true);
    try {
      await widget.repository.clearSearchHistory();
      if (!mounted) return;
      setState(() {
        _isClearingHistory = false;
        _historyItems = <SearchHistoryItem>[];
      });
      _showSnack('Search history cleared. Saved words remain intact.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _isClearingHistory = false);
      _showSnack(formatFriendlyError(error), isError: true);
    }
  }

  Future<void> _createBookTeaserDialog() async {
    final created = await showDialog<Book>(
      context: context,
      builder: (dialogContext) => _CreateBookDialog(
        onSubmit: (title, author) =>
            widget.repository.createBook(title, author: author),
      ),
    );

    if (created == null || !mounted) return;
    setState(() {
      _books = <Book>[created, ..._books];
    });
    _showSnack('Added "${created.title}" to your Phase 2 Reading Companion.');
  }

  void _showSnack(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final palette = context.palette;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: isError
            ? palette.errorBg
            : (palette.isMonochrome
                  ? const Color(0xFFF5F5F7)
                  : LexiconColors.obsidianInk),
        content: Text(
          message,
          style: LexiconTheme.sansStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: isError
                ? palette.errorFg
                : (palette.isMonochrome
                      ? const Color(0xFF0D0D0F)
                      : LexiconColors.canvasParchment),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository.authListenable,
      builder: (context, _) {
        if (!widget.repository.isAuthenticated) {
          return _buildGuestInvitation(context);
        }
        return _buildAuthenticatedVault(context);
      },
    );
  }

  Widget _buildGuestInvitation(BuildContext context) {
    final palette = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= kHeroDesktopBreakpoint;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isWide ? 32 : 16,
            isWide ? 28 : 18,
            isWide ? 32 : 16,
            40,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 5,
                          child: _GuestVaultStoryCard(),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 6,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: palette.border),
                            ),
                            child: AuthPanel(
                              repository: widget.repository,
                              subtitle:
                                  'Saved Words, personal notes, and Search History belong to your personal $appName account.',
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _GuestVaultStoryCard(),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: palette.border),
                          ),
                          child: AuthPanel(
                            repository: widget.repository,
                            subtitle:
                                'Saved Words, personal notes, and Search History belong to your personal $appName account.',
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAuthenticatedVault(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= kHeroDesktopBreakpoint;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isWide ? 32 : 16,
            isWide ? 28 : 16,
            isWide ? 32 : 16,
            40,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _buildHeaderAndSwitcher(isWide: isWide),
                  const SizedBox(height: 22),
                  switch (_activeTab) {
                    _CollectionTab.savedWords => _buildSavedWordsTab(isWide),
                    _CollectionTab.searchHistory => _buildSearchHistoryTab(
                      isWide,
                    ),
                    _CollectionTab.readingCompanion =>
                      _buildReadingCompanionTab(),
                  },
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderAndSwitcher({required bool isWide}) {
    final tabSelector = SegmentedButton<_CollectionTab>(
      showSelectedIcon: false,
      segments: const <ButtonSegment<_CollectionTab>>[
        ButtonSegment<_CollectionTab>(
          value: _CollectionTab.savedWords,
          icon: Icon(Icons.bookmarks_outlined, size: 17),
          label: Text('Saved Words'),
        ),
        ButtonSegment<_CollectionTab>(
          value: _CollectionTab.searchHistory,
          icon: Icon(Icons.history_rounded, size: 17),
          label: Text('Search History'),
        ),
        ButtonSegment<_CollectionTab>(
          value: _CollectionTab.readingCompanion,
          icon: Icon(Icons.menu_book_outlined, size: 17),
          label: Text('Reading'),
        ),
      ],
      selected: <_CollectionTab>{_activeTab},
      onSelectionChanged: (selection) {
        if (selection.isEmpty) return;
        final next = selection.first;
        setState(() => _activeTab = next);
        if (next == _CollectionTab.searchHistory) {
          unawaited(_loadSearchHistory());
        } else if (next == _CollectionTab.readingCompanion) {
          unawaited(_loadBooks());
        }
      },
    );

    final palette = context.palette;
    return Container(
      padding: EdgeInsets.all(isWide ? 24 : 18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'PERSONAL VOCABULARY JOURNAL',
            style: LexiconTheme.monoStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: palette.isMonochrome
                  ? palette.mutedInk
                  : LexiconColors.cobalt,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                'Your Collection',
                style: LexiconTheme.serifStyle(
                  fontSize: isWide ? 32 : 26,
                  fontWeight: FontWeight.w600,
                  color: palette.headingInk,
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: tabSelector,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSavedWordsTab(bool isWide) {
    final palette = context.palette;
    final hasActiveFilters =
        _searchController.text.trim().isNotEmpty ||
        _selectedPos != 'all' ||
        _selectedSource != 'all';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: EdgeInsets.all(isWide ? 20 : 16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      key: const ValueKey<String>('collection_search_input'),
                      controller: _searchController,
                      onChanged: _onSearchQueryChanged,
                      onSubmitted: (_) => _loadSavedWords(reset: true),
                      decoration: InputDecoration(
                        hintText: 'Filter by word, meaning, or personal note…',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _searchController,
                          builder: (context, value, _) {
                            if (value.text.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return IconButton(
                              tooltip: 'Clear filter',
                              onPressed: () {
                                _searchController.clear();
                                unawaited(_loadSavedWords(reset: true));
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButtonHideUnderline(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: palette.border),
                      ),
                      child: DropdownButton<String>(
                        key: const ValueKey<String>('collection_sort_dropdown'),
                        value: _sortBy,
                        dropdownColor: palette.surface,
                        onChanged: (next) {
                          if (next == null || next == _sortBy) return;
                          setState(() => _sortBy = next);
                          unawaited(_loadSavedWords(reset: true));
                        },
                        items: const <DropdownMenuItem<String>>[
                          DropdownMenuItem(
                            value: 'newest',
                            child: Text('Newest'),
                          ),
                          DropdownMenuItem(
                            value: 'oldest',
                            child: Text('Oldest'),
                          ),
                          DropdownMenuItem(
                            value: 'alpha_asc',
                            child: Text('A – Z'),
                          ),
                          DropdownMenuItem(
                            value: 'alpha_desc',
                            child: Text('Z – A'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    'POS:',
                    style: LexiconTheme.monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: palette.mutedInk,
                    ),
                  ),
                  for (final pos in _posFilters)
                    ChoiceChip(
                      label: Text(_formatPosLabel(pos)),
                      selected: _selectedPos == pos,
                      onSelected: (_) {
                        setState(() => _selectedPos = pos);
                        unawaited(_loadSavedWords(reset: true));
                      },
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    'SOURCE:',
                    style: LexiconTheme.monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: palette.mutedInk,
                    ),
                  ),
                  for (final source in _sourceFilters)
                    ChoiceChip(
                      label: Text(_formatSourceLabel(source)),
                      selected: _selectedSource == source,
                      onSelected: (_) {
                        setState(() => _selectedSource = source);
                        unawaited(_loadSavedWords(reset: true));
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    '$_totalSavedCount saved ${_totalSavedCount == 1 ? 'word' : 'words'}',
                    style: LexiconTheme.monoStyle(
                      fontSize: 12,
                      color: palette.mutedInk,
                    ),
                  ),
                  if (hasActiveFilters)
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _selectedPos = 'all';
                          _selectedSource = 'all';
                        });
                        unawaited(_loadSavedWords(reset: true));
                      },
                      child: const Text('Reset filters'),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (_isLoadingSaved)
          const WordDetailSkeleton()
        else if (_savedError != null)
          WordErrorCard(
            title: 'Could not load your collection',
            message: _savedError!,
            onRetry: () => _loadSavedWords(reset: true),
          )
        else if (_savedItems.isEmpty)
          _EmptyCollectionCard(
            title: hasActiveFilters
                ? 'No saved words match these filters'
                : 'Your collection is waiting',
            subtitle: hasActiveFilters
                ? 'Try clearing your search text or changing the POS / source filter.'
                : 'Explore any word or browse Discover to bookmark entries with personal notes.',
            actionLabel: hasActiveFilters ? 'Clear Filters' : 'Explore Words',
            onAction: hasActiveFilters
                ? () {
                    _searchController.clear();
                    setState(() {
                      _selectedPos = 'all';
                      _selectedSource = 'all';
                    });
                    unawaited(_loadSavedWords(reset: true));
                  }
                : () => widget.onOpenWord('serendipity', recordHistory: false),
          )
        else ...<Widget>[
          for (var i = 0; i < _savedItems.length; i++) ...<Widget>[
            _SavedWordCard(
              view: _savedItems[i],
              onOpen: () => widget.onOpenWord(
                _savedItems[i].details.entry.word,
                recordHistory: false,
              ),
              onEditNote: () => _editNoteDialog(_savedItems[i]),
              onRemove: () => _removeSavedWord(_savedItems[i]),
            ),
            if (i < _savedItems.length - 1) const SizedBox(height: 14),
          ],
          if (_hasMoreSaved) ...<Widget>[
            const SizedBox(height: 20),
            Center(
              child: OutlinedButton.icon(
                key: const ValueKey<String>('collection_load_more'),
                onPressed: _isLoadingMore
                    ? null
                    : () => _loadSavedWords(reset: false),
                icon: _isLoadingMore
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.expand_more_rounded),
                label: Text(_isLoadingMore ? 'Loading…' : 'Load More'),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildSearchHistoryTab(bool isWide) {
    final palette = context.palette;
    return Container(
      padding: EdgeInsets.all(isWide ? 24 : 18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Chronological Search History',
                    style: LexiconTheme.serifStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: palette.headingInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Separate from your Saved Words and Discovery History.',
                    style: LexiconTheme.sansStyle(
                      fontSize: 13.5,
                      color: palette.mutedInk,
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                key: const ValueKey<String>('clear_search_history_button'),
                onPressed: (_historyItems.isEmpty || _isClearingHistory)
                    ? null
                    : _confirmClearHistory,
                icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                label: Text(
                  _isClearingHistory ? 'Clearing…' : 'Clear History',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (_isLoadingHistory)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_historyError != null)
            WordErrorCard(
              title: 'Could not load search history',
              message: _historyError!,
              onRetry: _loadSearchHistory,
            )
          else if (_historyItems.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No search history yet. Words you look up in Explore appear here chronologically.',
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _historyItems.length,
              separatorBuilder: (context, index) =>
                  Divider(color: palette.divider, height: 1),
              itemBuilder: (context, index) {
                final item = _historyItems[index];
                final isBusy = _savingHistoryIds.contains(item.id);
                final isDeleting = _deletingHistoryIds.contains(item.id);
                final isCollapsing = _collapsingHistoryIds.contains(item.id);
                final disableAnimations =
                    (widget.forceDisableAnimations ?? false) ||
                    (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
                final rowDuration = disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 200);

                return AnimatedSize(
                  key: ValueKey<String>('history_row_${item.id}'),
                  duration: rowDuration,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: isCollapsing
                      ? const SizedBox(width: double.infinity, height: 0)
                      : AnimatedOpacity(
                          duration: rowDuration,
                          opacity: isDeleting ? 0.4 : 1.0,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Expanded(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () => widget.onOpenWord(
                                      item.wordEntry.word,
                                      recordHistory: false,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                        horizontal: 4,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 4,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: <Widget>[
                                              Text(
                                                item.wordEntry.displayWord,
                                                style: LexiconTheme.serifStyle(
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.w600,
                                                  color: palette.headingInk,
                                                ),
                                              ),
                                              Text(
                                                item.wordEntry.primaryPos
                                                    .toUpperCase(),
                                                style: LexiconTheme.monoStyle(
                                                  fontSize: 10.5,
                                                  color: palette.isMonochrome
                                                      ? palette.mutedInk
                                                      : LexiconColors.cobalt,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${item.wordEntry.hindiMeaning} · ${_formatDate(item.searchedAt)}',
                                            style: LexiconTheme.sansStyle(
                                              fontSize: 13,
                                              color: palette.mutedInk,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                if (item.isSaved)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.successBg,
                                      borderRadius: BorderRadius.circular(100),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Icon(
                                          Icons.bookmark_rounded,
                                          size: 15,
                                          color: palette.successFg,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Saved',
                                          style: LexiconTheme.monoStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: palette.successFg,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  OutlinedButton.icon(
                                    key: ValueKey<String>(
                                      'history_save_${item.wordEntry.word}',
                                    ),
                                    onPressed: isBusy
                                        ? null
                                        : () => _saveFromHistory(item),
                                    icon: const Icon(
                                      Icons.bookmark_add_outlined,
                                      size: 16,
                                    ),
                                    label: Text(isBusy ? 'Saving…' : 'Save'),
                                  ),
                                const SizedBox(width: 6),
                                _DeleteHistoryIconButton(
                                  key: ValueKey<String>(
                                    'history_delete_${item.id}',
                                  ),
                                  isBusy: isDeleting,
                                  onPressed: () => _deleteHistoryItem(item),
                                ),
                              ],
                            ),
                          ),
                        ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildReadingCompanionTab() {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: palette.highlightBg,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: palette.highlightBorder),
            ),
            child: Text(
              'COMING SOON · PHASE 2 READING COMPANION',
              style: LexiconTheme.monoStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: palette.highlightFg,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Anchor vocabulary to the books you read.',
            style: LexiconTheme.serifStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: palette.headingInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Soon you will be able to group saved words by novel, essay, or '
            'chapter with page numbers and reading passages.',
            style: LexiconTheme.sansStyle(
              fontSize: 14.5,
              color: palette.mutedInk,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: _createBookTeaserDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Start a Reading List'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(color: palette.divider, height: 1),
          const SizedBox(height: 16),
          if (_isLoadingBooks)
            const Center(child: CircularProgressIndicator())
          else if (_booksError != null)
            WordErrorCard(
              title: 'Could not load reading list',
              message: _booksError!,
              onRetry: _loadBooks,
            )
          else if (_books.isEmpty)
            Text(
              'No books added yet. Add a title above to prepare your Phase 2 shelf.',
              style: LexiconTheme.sansStyle(
                fontSize: 13.5,
                color: palette.mutedInk,
              ),
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                for (final book in _books)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: palette.chipSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          book.title,
                          style: LexiconTheme.serifStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: palette.headingInk,
                          ),
                        ),
                        if (book.author != null &&
                            book.author!.trim().isNotEmpty)
                          Text(
                            book.author!.trim(),
                            style: LexiconTheme.sansStyle(
                              fontSize: 12.5,
                              color: palette.mutedInk,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  String _formatPosLabel(String pos) {
    if (pos == 'all') return 'All POS';
    return pos[0].toUpperCase() + pos.substring(1);
  }

  String _formatSourceLabel(String source) {
    return switch (source) {
      'all' => 'All Sources',
      'explore' => 'Explore',
      'discover' => 'Discover',
      'game_lab' => 'Game Lab',
      _ => source,
    };
  }
}

class _GuestVaultStoryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.chipSurface.withValues(
          alpha: palette.isMonochrome ? 0.72 : 0.58,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'YOUR PERSONAL ARCHIVE',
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
            'Keep every meaningful word, note, and search trail.',
            style: LexiconTheme.serifStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              height: 1.15,
              color: palette.headingInk,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Guests can browse Explore, Discover, and Game Lab freely. '
            'Saved Words, personal notes, and Search History are private to your account.',
            style: LexiconTheme.sansStyle(
              fontSize: 14.5,
              color: palette.mutedInk,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          const _VaultFeatureBullet(
            icon: Icons.bookmark_added_outlined,
            text: 'Bookmark words with custom personal memory notes',
          ),
          const SizedBox(height: 10),
          const _VaultFeatureBullet(
            icon: Icons.filter_list_rounded,
            text: 'Filter by part of speech, source, or sort alphabetically',
          ),
          const SizedBox(height: 10),
          const _VaultFeatureBullet(
            icon: Icons.history_rounded,
            text: 'Isolated Search History with one-tap Save & Clear',
          ),
        ],
      ),
    );
  }
}

class _VaultFeatureBullet extends StatelessWidget {
  const _VaultFeatureBullet({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: context.palette.successFg),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: LexiconTheme.sansStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _SavedWordCard extends StatelessWidget {
  const _SavedWordCard({
    required this.view,
    required this.onOpen,
    required this.onEditNote,
    required this.onRemove,
  });

  final SavedWordView view;
  final VoidCallback onOpen;
  final VoidCallback onEditNote;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final entry = view.details.entry;
    final note = view.savedWord.note?.trim();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                entry.displayWord,
                style: LexiconTheme.serifStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: palette.headingInk,
                ),
              ),
              _TagPill(
                label: entry.primaryPos.toUpperCase(),
                color: palette.isMonochrome
                    ? palette.headingInk
                    : LexiconColors.cobalt,
              ),
              _TagPill(
                label: view.savedWord.source.toUpperCase(),
                color: palette.successFg,
              ),
              Text(
                'Saved ${_formatDate(view.savedWord.savedAt)}',
                style: LexiconTheme.monoStyle(
                  fontSize: 11,
                  color: palette.mutedInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                entry.hindiMeaning,
                style: LexiconTheme.sansStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: palette.headingInk,
                ),
              ),
              if (entry.hindiTransliteration.trim().isNotEmpty)
                Text(
                  '(${entry.hindiTransliteration.trim()})',
                  style: LexiconTheme.monoStyle(
                    fontSize: 12,
                    color: palette.mutedInk,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            entry.simpleExplanation,
            style: LexiconTheme.sansStyle(
              fontSize: 14.5,
              color: palette.mutedInk,
              height: 1.5,
            ),
          ),
          if (note != null && note.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: palette.highlightBg,
                borderRadius: BorderRadius.circular(10),
                border: Border(
                  left: BorderSide(
                    color: palette.isMonochrome
                        ? palette.headingInk
                        : LexiconColors.cobalt,
                    width: 3,
                  ),
                ),
              ),
              child: Text(
                note,
                style: LexiconTheme.sansStyle(
                  fontSize: 13.5,
                  color: palette.highlightFg,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.icon(
                onPressed: onOpen,
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Open'),
              ),
              OutlinedButton.icon(
                key: ValueKey<String>('collection_edit_note_${entry.word}'),
                onPressed: onEditNote,
                icon: const Icon(Icons.edit_note_rounded, size: 18),
                label: Text(
                  note != null && note.isNotEmpty ? 'Edit Note' : 'Add Note',
                ),
              ),
              TextButton.icon(
                key: ValueKey<String>('collection_remove_${entry.word}'),
                onPressed: onRemove,
                style: TextButton.styleFrom(
                  foregroundColor: palette.errorFg,
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Remove'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: LexiconTheme.monoStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _EmptyCollectionCard extends StatelessWidget {
  const _EmptyCollectionCard({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: LexiconTheme.serifStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: palette.headingInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: LexiconTheme.sansStyle(
              fontSize: 14.5,
              color: palette.mutedInk,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _EditNoteDialog extends StatefulWidget {
  const _EditNoteDialog({
    required this.displayWord,
    required this.initialNote,
    required this.onSubmit,
  });

  final String displayWord;
  final String initialNote;
  final Future<SavedWordView> Function(String note) onSubmit;

  @override
  State<_EditNoteDialog> createState() => _EditNoteDialogState();
}

class _EditNoteDialogState extends State<_EditNoteDialog> {
  late final TextEditingController _controller;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(String noteValue) async {
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      final result = await widget.onSubmit(noteValue);
      if (mounted) {
        Navigator.of(context).pop(result);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = formatFriendlyError(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Note for “${widget.displayWord}”',
        style: LexiconTheme.serifStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              key: const ValueKey<String>('collection_note_input'),
              controller: _controller,
              enabled: !_isSaving,
              maxLines: 4,
              minLines: 2,
              decoration: const InputDecoration(
                labelText: 'Personal memory cue or context',
                hintText: 'Where did you encounter this word?',
              ),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: LexiconTheme.sansStyle(
                  fontSize: 13,
                  color: context.palette.errorFg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        if (widget.initialNote.trim().isNotEmpty)
          TextButton(
            key: const ValueKey<String>('collection_note_clear'),
            onPressed: _isSaving ? null : () => _submit(''),
            child: const Text('Clear Note'),
          ),
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey<String>('collection_note_save'),
          onPressed: _isSaving ? null : () => _submit(_controller.text),
          child: Text(_isSaving ? 'Saving…' : 'Save Note'),
        ),
      ],
    );
  }
}

class _CreateBookDialog extends StatefulWidget {
  const _CreateBookDialog({required this.onSubmit});

  final Future<Book> Function(String title, String? author) onSubmit;

  @override
  State<_CreateBookDialog> createState() => _CreateBookDialogState();
}

class _CreateBookDialogState extends State<_CreateBookDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Please enter a book title.');
      return;
    }
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      final author = _authorController.text.trim();
      final book = await widget.onSubmit(
        title,
        author.isEmpty ? null : author,
      );
      if (mounted) {
        Navigator.of(context).pop(book);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = formatFriendlyError(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Add Book to Reading List',
        style: LexiconTheme.serifStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: _titleController,
              enabled: !_isSaving,
              decoration: const InputDecoration(
                labelText: 'Book title',
                hintText: 'e.g., The Remains of the Day',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _authorController,
              enabled: !_isSaving,
              decoration: const InputDecoration(
                labelText: 'Author (optional)',
                hintText: 'e.g., Kazuo Ishiguro',
              ),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: LexiconTheme.sansStyle(
                  fontSize: 13,
                  color: context.palette.errorFg,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: Text(_isSaving ? 'Adding…' : 'Add Book'),
        ),
      ],
    );
  }
}

class _DeleteHistoryIconButton extends StatefulWidget {
  const _DeleteHistoryIconButton({
    super.key,
    required this.isBusy,
    required this.onPressed,
  });

  final bool isBusy;
  final VoidCallback onPressed;

  @override
  State<_DeleteHistoryIconButton> createState() =>
      _DeleteHistoryIconButtonState();
}

class _DeleteHistoryIconButtonState extends State<_DeleteHistoryIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Tooltip(
      message: 'Remove from history',
      child: MouseRegion(
        cursor: widget.isBusy
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: widget.isBusy ? null : widget.onPressed,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _hovered ? palette.errorBg : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: _hovered ? palette.errorFg : palette.mutedInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _formatDate(DateTime dateTime) {
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final local = dateTime.toLocal();
  final month = months[local.month - 1];
  return '$month ${local.day}, ${local.year}';
}
