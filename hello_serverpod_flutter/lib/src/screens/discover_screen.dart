import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

import '../core/app_constants.dart';
import '../core/pronunciation_player.dart';
import '../data/vocabulary_repository.dart';
import '../theme/lexicon_theme.dart';
import '../widgets/auth_sheet.dart';
import '../widgets/word_detail_view.dart';

/// Curated & AI-enriched random word spotlight isolated from Search History.
///
/// Guests and signed-in users can browse random words, skip or generate
/// another, save favorites, and inspect separate Discovery History.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({
    super.key,
    required this.repository,
    required this.pronunciationPlayer,
    this.onOpenWord,
    this.forceDisableAnimations,
  });

  final VocabularyRepository repository;
  final PronunciationPlayer pronunciationPlayer;
  final void Function(String word, {bool recordHistory})? onOpenWord;
  final bool? forceDisableAnimations;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final List<int> _sessionSeenIds = <int>[];

  WordDetails? _currentWord;
  bool _isLoadingWord = false;
  bool _isActionBusy = false;
  String? _errorMessage;
  int _activeLoadToken = 0;

  bool _showHistoryPanel = false;
  bool _isLoadingHistory = false;
  String? _historyError;
  List<DiscoveryHistoryItem> _historyItems = <DiscoveryHistoryItem>[];
  bool _wasAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _wasAuthenticated = widget.repository.isAuthenticated;
    widget.repository.authListenable.addListener(_handleAuthChanged);
    unawaited(_loadRandomWord());
    if (_wasAuthenticated) {
      unawaited(_loadDiscoveryHistory());
    }
  }

  @override
  void didUpdateWidget(covariant DiscoverScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      oldWidget.repository.authListenable.removeListener(_handleAuthChanged);
      widget.repository.authListenable.addListener(_handleAuthChanged);
      _wasAuthenticated = widget.repository.isAuthenticated;
      ++_activeLoadToken;
      _sessionSeenIds.clear();
      _currentWord = null;
      _historyItems = <DiscoveryHistoryItem>[];
      _historyError = null;
      _errorMessage = null;
      _isLoadingWord = true;
      _isLoadingHistory = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_loadRandomWord());
        if (_wasAuthenticated) {
          unawaited(_loadDiscoveryHistory());
        }
      });
    }
  }

  @override
  void dispose() {
    widget.repository.authListenable.removeListener(_handleAuthChanged);
    super.dispose();
  }

  void _handleAuthChanged() {
    final nowAuth = widget.repository.isAuthenticated;
    if (nowAuth == _wasAuthenticated) return;
    _wasAuthenticated = nowAuth;

    if (nowAuth) {
      unawaited(_loadDiscoveryHistory());
      final entryId = _currentWord?.entry.id;
      if (entryId != null) {
        unawaited(_refreshCurrentWord(entryId));
      }
    } else if (mounted) {
      setState(() {
        _historyItems = <DiscoveryHistoryItem>[];
        _historyError = null;
        final current = _currentWord;
        if (current != null && current.isSaved) {
          _currentWord = current.copyWith(
            isSaved: false,
            savedWordId: null,
            savedNote: null,
            savedAt: null,
          );
        }
      });
    }
  }

  Future<void> _refreshCurrentWord(int entryId) async {
    try {
      final refreshed = await widget.repository.getWordById(entryId);
      if (!mounted) return;
      if (_currentWord?.entry.id == entryId) {
        setState(() => _currentWord = refreshed);
      }
    } catch (_) {
      // Ignore silent refresh failures.
    }
  }

  Future<void> _loadRandomWord() async {
    final token = ++_activeLoadToken;
    setState(() {
      _isLoadingWord = true;
      _errorMessage = null;
    });

    try {
      final details = await widget.repository.getRandomWord(
        excludeWordEntryIds: _sessionSeenIds,
      );
      if (!mounted || token != _activeLoadToken) return;
      final id = details.entry.id;
      if (id != null && !_sessionSeenIds.contains(id)) {
        _sessionSeenIds.add(id);
      }
      setState(() {
        _isLoadingWord = false;
        _currentWord = details;
        _errorMessage = null;
      });
      if (widget.repository.isAuthenticated && _showHistoryPanel) {
        unawaited(_loadDiscoveryHistory());
      }
    } catch (error) {
      if (!mounted || token != _activeLoadToken) return;
      setState(() {
        _isLoadingWord = false;
        _errorMessage = formatFriendlyError(error);
      });
    }
  }

  Future<void> _loadDiscoveryHistory() async {
    if (!widget.repository.isAuthenticated) return;
    setState(() {
      _isLoadingHistory = true;
      _historyError = null;
    });

    try {
      final items = await widget.repository.getDiscoveryHistory(limit: 30);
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

  Future<void> _handleSave() async {
    final current = _currentWord;
    final entryId = current?.entry.id;
    if (current == null || entryId == null || _isActionBusy) return;

    if (!widget.repository.isAuthenticated) {
      final signedIn = await showAuthDialog(
        context,
        widget.repository,
        subtitle:
            'Sign in to save "${current.entry.displayWord}" and keep your Discovery History.',
      );
      if (!mounted || !signedIn) return;
    }

    final target = _currentWord;
    final targetId = target?.entry.id;
    if (target == null || targetId == null) return;

    setState(() => _isActionBusy = true);
    try {
      await widget.repository.setDiscoveryAction(targetId, 'saved');
      if (!mounted) return;
      setState(() {
        _isActionBusy = false;
        if (_currentWord?.entry.id == targetId) {
          _currentWord = target.copyWith(isSaved: true);
        }
      });
      _showSnack('Saved "${target.entry.displayWord}" from Discover.');
      unawaited(_loadDiscoveryHistory());
    } catch (error) {
      if (!mounted) return;
      setState(() => _isActionBusy = false);
      _showSnack(formatFriendlyError(error), isError: true);
    }
  }

  Future<void> _handleToggleSave() async {
    final current = _currentWord;
    final entryId = current?.entry.id;
    if (current == null || entryId == null || _isActionBusy) return;

    if (!current.isSaved) {
      await _handleSave();
      return;
    }

    setState(() => _isActionBusy = true);
    try {
      await widget.repository.removeSavedWord(entryId);
      if (!mounted) return;
      setState(() {
        _isActionBusy = false;
        if (_currentWord?.entry.id == entryId) {
          _currentWord = current.copyWith(
            isSaved: false,
            savedWordId: null,
            savedNote: null,
            savedAt: null,
          );
        }
      });
      _showSnack('Removed "${current.entry.displayWord}" from collection.');
      unawaited(_loadDiscoveryHistory());
    } catch (error) {
      if (!mounted) return;
      setState(() => _isActionBusy = false);
      _showSnack(formatFriendlyError(error), isError: true);
    }
  }

  Future<void> _handleSkip() async {
    final current = _currentWord;
    final entryId = current?.entry.id;
    if (_isLoadingWord || _isActionBusy) return;

    if (entryId != null && !_sessionSeenIds.contains(entryId)) {
      _sessionSeenIds.add(entryId);
    }

    if (widget.repository.isAuthenticated && entryId != null) {
      setState(() => _isActionBusy = true);
      try {
        await widget.repository.setDiscoveryAction(entryId, 'skipped');
      } catch (error) {
        if (mounted) {
          _showSnack(formatFriendlyError(error), isError: true);
        }
      } finally {
        if (mounted) {
          setState(() => _isActionBusy = false);
        }
      }
      if (!mounted) return;
      unawaited(_loadDiscoveryHistory());
    }

    await _loadRandomWord();
  }

  Future<void> _handleGenerateAnother() async {
    final entryId = _currentWord?.entry.id;
    if (entryId != null && !_sessionSeenIds.contains(entryId)) {
      _sessionSeenIds.add(entryId);
    }
    await _loadRandomWord();
  }

  void _toggleHistoryPanel() {
    final next = !_showHistoryPanel;
    setState(() => _showHistoryPanel = next);
    if (next && widget.repository.isAuthenticated) {
      unawaited(_loadDiscoveryHistory());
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

  @override
  Widget build(BuildContext context) {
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
                  _buildSpotlightHeader(isWide: isWide),
                  const SizedBox(height: 18),
                  if (_showHistoryPanel) ...<Widget>[
                    _buildDiscoveryHistoryPanel(isWide: isWide),
                    const SizedBox(height: 20),
                  ],
                  _buildWordStage(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpotlightHeader({required bool isWide}) {
    final palette = context.palette;
    final current = _currentWord;
    final isSaved = current?.isSaved ?? false;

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
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'CURATED RANDOM SPOTLIGHT · SEPARATE FROM SEARCH HISTORY',
                    style: LexiconTheme.monoStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: palette.isMonochrome
                          ? palette.mutedInk
                          : LexiconColors.cobalt,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Discover New Words',
                    style: LexiconTheme.serifStyle(
                      fontSize: isWide ? 32 : 26,
                      fontWeight: FontWeight.w600,
                      color: palette.headingInk,
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                key: const ValueKey<String>('discover_history_toggle'),
                onPressed: _toggleHistoryPanel,
                icon: Icon(
                  _showHistoryPanel
                      ? Icons.expand_less_rounded
                      : Icons.history_edu_rounded,
                  size: 18,
                ),
                label: Text(
                  _showHistoryPanel
                      ? 'Hide Discovery History'
                      : 'Discovery History',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              FilledButton.icon(
                key: const ValueKey<String>('discover_save_button'),
                onPressed: (_isLoadingWord || _isActionBusy || current == null)
                    ? null
                    : _handleSave,
                style: FilledButton.styleFrom(
                  backgroundColor: isSaved
                      ? (palette.isMonochrome
                            ? palette.successBg
                            : LexiconColors.emeraldSage)
                      : palette.accent,
                  foregroundColor: isSaved
                      ? (palette.isMonochrome ? palette.successFg : Colors.white)
                      : palette.onAccent,
                ),
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_add_outlined,
                  size: 18,
                ),
                label: Text(isSaved ? 'Saved' : 'Save Word'),
              ),
              OutlinedButton.icon(
                key: const ValueKey<String>('discover_skip_button'),
                onPressed: (_isLoadingWord || _isActionBusy)
                    ? null
                    : _handleSkip,
                icon: const Icon(Icons.skip_next_rounded, size: 18),
                label: const Text('Skip'),
              ),
              OutlinedButton.icon(
                key: const ValueKey<String>('discover_another_button'),
                onPressed: (_isLoadingWord || _isActionBusy)
                    ? null
                    : _handleGenerateAnother,
                icon: const Icon(Icons.casino_outlined, size: 18),
                label: const Text('Generate Another'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiscoveryHistoryPanel({required bool isWide}) {
    final palette = context.palette;
    final isAuthenticated = widget.repository.isAuthenticated;

    return Container(
      key: const ValueKey<String>('discover_history_panel'),
      padding: EdgeInsets.all(isWide ? 22 : 16),
      decoration: BoxDecoration(
        color: palette.diagramBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Discovery History (Separate from Search History)',
                  style: LexiconTheme.serifStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: palette.headingInk,
                  ),
                ),
              ),
              if (isAuthenticated)
                IconButton(
                  tooltip: 'Refresh Discovery History',
                  onPressed: _isLoadingHistory ? null : _loadDiscoveryHistory,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (!isAuthenticated) ...<Widget>[
            Text(
              'You are browsing as a guest. Sign in to persist your Discovery History '
              '(viewed, saved, and skipped words) across sessions.',
              style: LexiconTheme.sansStyle(
                fontSize: 13.5,
                color: palette.mutedInk,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => showAuthDialog(
                context,
                widget.repository,
                subtitle:
                    'Sign in to save your Discovery History separately from Search History.',
              ),
              icon: const Icon(Icons.login_rounded, size: 17),
              label: const Text('Sign In to Persist History'),
            ),
          ] else if (_isLoadingHistory)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_historyError != null)
            WordErrorCard(
              title: 'Could not load Discovery History',
              message: _historyError!,
              onRetry: _loadDiscoveryHistory,
            )
          else if (_historyItems.isEmpty)
            Text(
              'No discoveries recorded yet. Generate or skip words below to start your log.',
              style: LexiconTheme.sansStyle(
                fontSize: 13.5,
                color: palette.mutedInk,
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
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: widget.onOpenWord == null
                              ? null
                              : () => widget.onOpenWord!(
                                  item.wordEntry.word,
                                  recordHistory: false,
                                ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 4,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  item.wordEntry.displayWord,
                                  style: LexiconTheme.serifStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: palette.headingInk,
                                  ),
                                ),
                                Text(
                                  '${item.wordEntry.primaryPos} · ${item.wordEntry.hindiMeaning}',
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
                      const SizedBox(width: 8),
                      _DiscoveryActionBadge(action: item.action),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildWordStage() {
    if (_isLoadingWord) {
      return const WordDetailSkeleton();
    }
    if (_errorMessage != null) {
      return WordErrorCard(
        title: 'Could not load random word',
        message: _errorMessage!,
        onRetry: _loadRandomWord,
      );
    }

    final current = _currentWord;
    if (current == null) {
      return const SizedBox.shrink();
    }

    return WordDetailView(
      details: current,
      pronunciationPlayer: widget.pronunciationPlayer,
      isSaving: _isActionBusy,
      onToggleSave: _handleToggleSave,
      onLookupRelatedWord: widget.onOpenWord == null
          ? null
          : (word) => widget.onOpenWord!(word, recordHistory: true),
    );
  }
}

class _DiscoveryActionBadge extends StatelessWidget {
  const _DiscoveryActionBadge({required this.action});

  final String action;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final normalized = action.trim().toLowerCase();
    final (Color color, IconData icon) = switch (normalized) {
      'saved' => (palette.successFg, Icons.bookmark_rounded),
      'skipped' => (palette.mutedInk, Icons.skip_next_rounded),
      _ => (
        palette.isMonochrome ? palette.headingInk : LexiconColors.cobalt,
        Icons.visibility_outlined,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            normalized.toUpperCase(),
            style: LexiconTheme.monoStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
