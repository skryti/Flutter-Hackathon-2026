import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

import '../core/app_constants.dart';
import '../data/vocabulary_repository.dart';
import '../theme/lexicon_theme.dart';
import '../widgets/auth_sheet.dart';
import '../widgets/word_detail_view.dart';

enum _GameLabTab {
  arena,
  cheatSheet,
}

/// Interactive "Upgrade Your Word" quiz arena, Power-Word Packs, and curated
/// Upgrade Cheat Sheet.
///
/// Works seamlessly for both guests (in-session streak) and signed-in users
/// (persisted [QuizStats]).
class GameLabScreen extends StatefulWidget {
  const GameLabScreen({
    super.key,
    required this.repository,
    required this.onOpenWord,
    this.forceDisableAnimations,
  });

  final VocabularyRepository repository;
  final void Function(String word, {bool recordHistory}) onOpenWord;
  final bool? forceDisableAnimations;

  @override
  State<GameLabScreen> createState() => _GameLabScreenState();
}

class _GameLabScreenState extends State<GameLabScreen> {
  _GameLabTab _activeTab = _GameLabTab.arena;
  String _difficulty = 'easy';
  String _cheatSheetFilter = 'all';

  final List<int> _seenChallengeIds = <int>[];
  UpgradeChallengeView? _challenge;
  QuizSubmissionResult? _submissionResult;
  String? _selectedOption;

  bool _isLoadingChallenge = false;
  bool _isSubmitting = false;
  String? _challengeError;
  int _activeChallengeToken = 0;

  QuizStats? _serverStats;
  int _guestTotal = 0;
  int _guestCorrect = 0;
  int _guestStreak = 0;
  int _guestBestStreak = 0;

  bool _isLoadingCheatSheet = false;
  String? _cheatSheetError;
  List<CheatSheetEntry> _cheatSheetEntries = <CheatSheetEntry>[];
  bool _cheatSheetLoadedOnce = false;
  int _activeCheatSheetToken = 0;

  final Set<String> _savingPowerWords = <String>{};
  final Set<String> _savedPowerWords = <String>{};
  bool _wasAuthenticated = false;

  static const List<({String value, String label})> _difficulties =
      <({String value, String label})>[
        (value: 'easy', label: 'Easy'),
        (value: 'medium', label: 'Medium'),
        (value: 'advanced', label: 'Advanced'),
      ];

  @override
  void initState() {
    super.initState();
    _wasAuthenticated = widget.repository.isAuthenticated;
    widget.repository.authListenable.addListener(_handleAuthChanged);
    unawaited(_loadNextChallenge());
    if (_wasAuthenticated) {
      unawaited(_loadQuizStats());
    }
  }

  @override
  void didUpdateWidget(covariant GameLabScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      oldWidget.repository.authListenable.removeListener(_handleAuthChanged);
      widget.repository.authListenable.addListener(_handleAuthChanged);
      _wasAuthenticated = widget.repository.isAuthenticated;
      ++_activeChallengeToken;
      ++_activeCheatSheetToken;
      _seenChallengeIds.clear();
      _challenge = null;
      _challengeError = null;
      _submissionResult = null;
      _selectedOption = null;
      _serverStats = null;
      _savedPowerWords.clear();
      _savingPowerWords.clear();
      _cheatSheetEntries = <CheatSheetEntry>[];
      _cheatSheetLoadedOnce = false;
      _cheatSheetError = null;
      _isLoadingChallenge = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_loadNextChallenge());
        if (_wasAuthenticated) {
          unawaited(_loadQuizStats());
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
      unawaited(_loadQuizStats());
    } else if (mounted) {
      setState(() {
        _serverStats = null;
        _savedPowerWords.clear();
      });
    }
  }

  bool get _animationsDisabled {
    final media = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return (widget.forceDisableAnimations ?? false) || media;
  }

  Future<void> _loadQuizStats() async {
    if (!widget.repository.isAuthenticated) return;
    try {
      final stats = await widget.repository.getQuizStats();
      if (!mounted) return;
      setState(() => _serverStats = stats);
    } catch (_) {
      // Keep UI responsive even if stats fetch fails.
    }
  }

  Future<void> _loadNextChallenge() async {
    final token = ++_activeChallengeToken;
    setState(() {
      _isLoadingChallenge = true;
      _challengeError = null;
      _submissionResult = null;
      _selectedOption = null;
    });

    try {
      final next = await widget.repository.getNextChallenge(
        _difficulty,
        excludeChallengeIds: _seenChallengeIds,
      );
      if (!mounted || token != _activeChallengeToken) return;
      if (!_seenChallengeIds.contains(next.id)) {
        _seenChallengeIds.add(next.id);
      }
      setState(() {
        _isLoadingChallenge = false;
        _challenge = next;
        _challengeError = null;
      });
    } catch (error) {
      if (!mounted || token != _activeChallengeToken) return;
      setState(() {
        _isLoadingChallenge = false;
        _challengeError = formatFriendlyError(error);
      });
    }
  }

  Future<void> _submitOption(String option) async {
    final challenge = _challenge;
    if (challenge == null || _isSubmitting || _submissionResult != null) return;

    setState(() {
      _isSubmitting = true;
      _selectedOption = option;
    });

    try {
      final result = await widget.repository.submitAnswer(challenge.id, option);
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submissionResult = result;
        if (result.stats != null) {
          _serverStats = result.stats;
        } else {
          _guestTotal += 1;
          if (result.isCorrect) {
            _guestCorrect += 1;
            _guestStreak += 1;
            if (_guestStreak > _guestBestStreak) {
              _guestBestStreak = _guestStreak;
            }
          } else {
            _guestStreak = 0;
          }
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _selectedOption = null;
      });
      _showSnack(formatFriendlyError(error), isError: true);
    }
  }

  Future<void> _loadCheatSheet() async {
    final token = ++_activeCheatSheetToken;
    setState(() {
      _isLoadingCheatSheet = true;
      _cheatSheetError = null;
    });

    try {
      final entries = await widget.repository.getUpgradeCheatSheet(
        difficulty: _cheatSheetFilter == 'all' ? null : _cheatSheetFilter,
      );
      if (!mounted || token != _activeCheatSheetToken) return;
      setState(() {
        _isLoadingCheatSheet = false;
        _cheatSheetEntries = entries;
        _cheatSheetLoadedOnce = true;
      });
    } catch (error) {
      if (!mounted || token != _activeCheatSheetToken) return;
      setState(() {
        _isLoadingCheatSheet = false;
        _cheatSheetError = formatFriendlyError(error);
      });
    }
  }

  Future<void> _savePowerWord(String word) async {
    final normalized = word.trim().toLowerCase();
    if (normalized.isEmpty || _savingPowerWords.contains(normalized)) return;

    if (!widget.repository.isAuthenticated) {
      final signedIn = await showAuthDialog(
        context,
        widget.repository,
        subtitle:
            'Sign in to save "$word" from Game Lab to your personal collection.',
      );
      if (!mounted || !signedIn) return;
    }

    setState(() => _savingPowerWords.add(normalized));
    try {
      await widget.repository.saveWordByName(word, source: 'game_lab');
      if (!mounted) return;
      setState(() {
        _savingPowerWords.remove(normalized);
        _savedPowerWords.add(normalized);
      });
      _showSnack('Saved "$word" to your collection.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _savingPowerWords.remove(normalized));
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
                  _buildHeader(isWide: isWide),
                  const SizedBox(height: 20),
                  if (_activeTab == _GameLabTab.arena)
                    _buildArenaBody(isWide: isWide)
                  else
                    _buildCheatSheetBody(isWide: isWide),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader({required bool isWide}) {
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
            'PRECISION WRITING LAB · POWER-WORD UPGRADES',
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
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                'Word Game Lab',
                style: LexiconTheme.serifStyle(
                  fontSize: isWide ? 32 : 26,
                  fontWeight: FontWeight.w600,
                  color: palette.headingInk,
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<_GameLabTab>(
                  showSelectedIcon: false,
                  segments: const <ButtonSegment<_GameLabTab>>[
                    ButtonSegment<_GameLabTab>(
                      value: _GameLabTab.arena,
                      icon: Icon(Icons.bolt_rounded, size: 18),
                      label: Text('Upgrade Arena'),
                    ),
                    ButtonSegment<_GameLabTab>(
                      value: _GameLabTab.cheatSheet,
                      icon: Icon(Icons.table_chart_outlined, size: 18),
                      label: Text('Cheat Sheet'),
                    ),
                  ],
                  selected: <_GameLabTab>{_activeTab},
                  onSelectionChanged: (selection) {
                    if (selection.isEmpty) return;
                    final next = selection.first;
                    setState(() => _activeTab = next);
                    if (next == _GameLabTab.cheatSheet &&
                        !_cheatSheetLoadedOnce) {
                      unawaited(_loadCheatSheet());
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildArenaBody({required bool isWide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _buildDifficultyAndStatsBar(isWide: isWide),
        const SizedBox(height: 18),
        if (_isLoadingChallenge)
          const WordDetailSkeleton()
        else if (_challengeError != null)
          WordErrorCard(
            title: 'Could not load upgrade challenge',
            message: _challengeError!,
            onRetry: _loadNextChallenge,
          )
        else if (_challenge != null) ...<Widget>[
          _buildChallengeCard(_challenge!, isWide: isWide),
          const SizedBox(height: 22),
          _buildPowerWordPackSection(
            _submissionResult?.powerWordPack ?? _challenge!.powerWordPack,
            isWide: isWide,
          ),
        ],
      ],
    );
  }

  Widget _buildDifficultyAndStatsBar({required bool isWide}) {
    final palette = context.palette;
    final isAuthenticated = widget.repository.isAuthenticated;
    final stats = _serverStats;
    final total = isAuthenticated ? (stats?.totalAttempts ?? 0) : _guestTotal;
    final correct = isAuthenticated
        ? (stats?.correctAttempts ?? 0)
        : _guestCorrect;
    final streak = isAuthenticated ? (stats?.currentStreak ?? 0) : _guestStreak;
    final best = isAuthenticated ? (stats?.bestStreak ?? 0) : _guestBestStreak;
    final accuracy = total == 0
        ? 0
        : isAuthenticated
        ? (stats?.accuracyPercent.round() ?? 0)
        : ((correct / total) * 100).round();

    return Container(
      padding: EdgeInsets.all(isWide ? 20 : 16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    'DIFFICULTY:',
                    style: LexiconTheme.monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: palette.mutedInk,
                    ),
                  ),
                  for (final diff in _difficulties)
                    ChoiceChip(
                      key: ValueKey<String>('gamelab_diff_${diff.value}'),
                      label: Text(diff.label),
                      selected: _difficulty == diff.value,
                      onSelected: (_) {
                        if (_difficulty == diff.value) return;
                        setState(() {
                          _difficulty = diff.value;
                          _seenChallengeIds.clear();
                        });
                        unawaited(_loadNextChallenge());
                      },
                    ),
                ],
              ),
              if (!isAuthenticated)
                ActionChip(
                  avatar: Icon(
                    Icons.login_rounded,
                    size: 16,
                    color: palette.isMonochrome
                        ? palette.headingInk
                        : LexiconColors.cobalt,
                  ),
                  label: const Text('Sign in to save stats'),
                  onPressed: () => showAuthDialog(
                    context,
                    widget.repository,
                    subtitle:
                        'Sign in to persist your Game Lab score, accuracy, and streak.',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: palette.divider, height: 1),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: <Widget>[
              _StatPill(
                label: 'SCORE',
                value: '$correct / $total',
                accent: palette.headingInk,
              ),
              _StatPill(
                label: 'ACCURACY',
                value: '$accuracy%',
                accent: palette.successFg,
              ),
              _StatPill(
                label: 'STREAK',
                value: '$streak',
                accent: palette.sparkle,
              ),
              _StatPill(
                label: 'BEST STREAK',
                value: '$best',
                accent: palette.isMonochrome
                    ? palette.bodyInk
                    : LexiconColors.cobalt,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeCard(
    UpgradeChallengeView challenge, {
    required bool isWide,
  }) {
    final palette = context.palette;
    final result = _submissionResult;
    final animDuration = _animationsDisabled
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return AnimatedContainer(
      duration: animDuration,
      padding: EdgeInsets.all(isWide ? 26 : 18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: result == null
              ? palette.border
              : result.isCorrect
              ? palette.successFg.withValues(alpha: 0.65)
              : palette.errorFg.withValues(alpha: 0.6),
          width: result == null ? 1 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: palette.highlightBg,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: palette.highlightBorder),
                ),
                child: Text(
                  'REPLACE BASIC WORD: “${challenge.basicWord.toUpperCase()}”',
                  style: LexiconTheme.monoStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: palette.highlightFg,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: palette.chipSurface,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: palette.border),
                ),
                child: Text(
                  challenge.difficulty.toUpperCase(),
                  style: LexiconTheme.monoStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: palette.mutedInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            challenge.contextSentence,
            style: LexiconTheme.serifStyle(
              fontSize: isWide ? 24 : 20,
              fontWeight: FontWeight.w500,
              height: 1.4,
              color: palette.headingInk,
            ),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoColumn = constraints.maxWidth >= 560;
              final itemWidth = twoColumn
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  for (var i = 0; i < challenge.options.length; i++)
                    SizedBox(
                      width: itemWidth,
                      child: _QuizOptionButton(
                        index: i,
                        label: challenge.options[i],
                        isSelected: _selectedOption == challenge.options[i],
                        isCorrectOption:
                            result != null &&
                            challenge.options[i] == result.correctOption,
                        isSubmitted: result != null,
                        isBusy: _isSubmitting,
                        animDuration: animDuration,
                        onTap: () => _submitOption(challenge.options[i]),
                      ),
                    ),
                ],
              );
            },
          ),
          AnimatedSize(
            duration: animDuration,
            curve: Curves.easeOutCubic,
            child: result == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Container(
                      key: const ValueKey<String>('gamelab_feedback_banner'),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: result.isCorrect
                            ? palette.successBg
                            : palette.errorBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: (result.isCorrect
                                  ? palette.successFg
                                  : palette.errorFg)
                              .withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Icon(
                                result.isCorrect
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                                color: result.isCorrect
                                    ? palette.successFg
                                    : palette.errorFg,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  result.isCorrect
                                      ? 'Exact upgrade! “${result.correctOption}” fits best.'
                                      : 'Not quite — best upgrade is “${result.correctOption}”.',
                                  style: LexiconTheme.sansStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: palette.headingInk,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            result.explanation,
                            style: LexiconTheme.sansStyle(
                              fontSize: 14,
                              color: palette.bodyInk,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            key: const ValueKey<String>(
                              'gamelab_next_challenge',
                            ),
                            onPressed: _loadNextChallenge,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('Next Challenge'),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPowerWordPackSection(
    List<PowerWordItem> pack, {
    required bool isWide,
  }) {
    if (pack.isEmpty) return const SizedBox.shrink();
    final palette = context.palette;

    return Container(
      padding: EdgeInsets.all(isWide ? 24 : 18),
      decoration: BoxDecoration(
        color: palette.chipSurface.withValues(
          alpha: palette.isMonochrome ? 0.55 : 0.42,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'POWER-WORD PACK',
            style: LexiconTheme.monoStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: palette.isMonochrome
                  ? palette.mutedInk
                  : LexiconColors.cobalt,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Sharper alternatives with Hindi nuance — open in Explore or save directly.',
            style: LexiconTheme.sansStyle(
              fontSize: 13.5,
              color: palette.mutedInk,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < pack.length; i++) ...<Widget>[
            _PowerWordCard(
              item: pack[i],
              isSaved: _savedPowerWords.contains(
                pack[i].word.trim().toLowerCase(),
              ),
              isSaving: _savingPowerWords.contains(
                pack[i].word.trim().toLowerCase(),
              ),
              onOpen: () => widget.onOpenWord(
                pack[i].word,
                recordHistory: false,
              ),
              onSave: () => _savePowerWord(pack[i].word),
            ),
            if (i < pack.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildCheatSheetBody({required bool isWide}) {
    final palette = context.palette;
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
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                'LEVEL:',
                style: LexiconTheme.monoStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: palette.mutedInk,
                ),
              ),
              for (final option in const <({String value, String label})>[
                (value: 'all', label: 'All Levels'),
                (value: 'easy', label: 'Easy'),
                (value: 'medium', label: 'Medium'),
                (value: 'advanced', label: 'Advanced'),
              ])
                ChoiceChip(
                  label: Text(option.label),
                  selected: _cheatSheetFilter == option.value,
                  onSelected: (_) {
                    setState(() => _cheatSheetFilter = option.value);
                    unawaited(_loadCheatSheet());
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (_isLoadingCheatSheet)
          const WordDetailSkeleton()
        else if (_cheatSheetError != null)
          WordErrorCard(
            title: 'Could not load Cheat Sheet',
            message: _cheatSheetError!,
            onRetry: _loadCheatSheet,
          )
        else if (_cheatSheetEntries.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No cheat sheet entries found for this filter.'),
          )
        else
          for (var i = 0; i < _cheatSheetEntries.length; i++) ...<Widget>[
            _CheatSheetCard(
              entry: _cheatSheetEntries[i],
              savedWords: _savedPowerWords,
              savingWords: _savingPowerWords,
              onOpenWord: (word) => widget.onOpenWord(
                word,
                recordHistory: false,
              ),
              onSaveWord: _savePowerWord,
            ),
            if (i < _cheatSheetEntries.length - 1) const SizedBox(height: 14),
          ],
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            '$label ',
            style: LexiconTheme.monoStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: palette.mutedInk,
            ),
          ),
          Text(
            value,
            style: LexiconTheme.monoStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizOptionButton extends StatefulWidget {
  const _QuizOptionButton({
    required this.index,
    required this.label,
    required this.isSelected,
    required this.isCorrectOption,
    required this.isSubmitted,
    required this.isBusy,
    required this.animDuration,
    required this.onTap,
  });

  final int index;
  final String label;
  final bool isSelected;
  final bool isCorrectOption;
  final bool isSubmitted;
  final bool isBusy;
  final Duration animDuration;
  final VoidCallback onTap;

  @override
  State<_QuizOptionButton> createState() => _QuizOptionButtonState();
}

class _QuizOptionButtonState extends State<_QuizOptionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final letter = String.fromCharCode(65 + widget.index);

    Color bg = _hovered ? palette.chipSurface : palette.surface;
    Color border = _hovered ? palette.accent : palette.border;
    Color badgeColor = palette.chipSurface;
    Color badgeText = palette.headingInk;

    if (widget.isSubmitted) {
      if (widget.isCorrectOption) {
        bg = palette.successBg;
        border = palette.successFg;
        badgeColor = palette.successFg;
        badgeText = palette.isMonochrome ? const Color(0xFF0D0D0F) : Colors.white;
      } else if (widget.isSelected) {
        bg = palette.errorBg;
        border = palette.errorFg;
        badgeColor = palette.errorFg;
        badgeText = palette.isMonochrome ? const Color(0xFF0D0D0F) : Colors.white;
      }
    } else if (widget.isSelected) {
      bg = palette.audioActiveBg;
      border = palette.accent;
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey<String>('gamelab_option_${widget.label}'),
          borderRadius: BorderRadius.circular(14),
          onTap: (widget.isSubmitted || widget.isBusy) ? null : widget.onTap,
          child: AnimatedContainer(
            duration: widget.animDuration,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: 1.3),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    letter,
                    style: LexiconTheme.monoStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: badgeText,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.label,
                    style: LexiconTheme.sansStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: palette.headingInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PowerWordCard extends StatelessWidget {
  const _PowerWordCard({
    required this.item,
    required this.isSaved,
    required this.isSaving,
    required this.onOpen,
    required this.onSave,
  });

  final PowerWordItem item;
  final bool isSaved;
  final bool isSaving;
  final VoidCallback onOpen;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      item.word,
                      style: LexiconTheme.serifStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: palette.headingInk,
                      ),
                    ),
                    Text(
                      item.hindiMeaning,
                      style: LexiconTheme.sansStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: palette.isMonochrome
                            ? palette.headingInk
                            : LexiconColors.cobalt,
                      ),
                    ),
                    if (item.hindiTransliteration.trim().isNotEmpty)
                      Text(
                        '(${item.hindiTransliteration})',
                        style: LexiconTheme.monoStyle(
                          fontSize: 11.5,
                          color: palette.mutedInk,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.shortMeaning,
                  style: LexiconTheme.sansStyle(
                    fontSize: 13.5,
                    color: palette.mutedInk,
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              OutlinedButton.icon(
                key: ValueKey<String>('powerword_open_${item.word}'),
                onPressed: onOpen,
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Open'),
              ),
              FilledButton.tonalIcon(
                key: ValueKey<String>('powerword_save_${item.word}'),
                onPressed: (isSaved || isSaving) ? null : onSave,
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_add_outlined,
                  size: 16,
                ),
                label: Text(
                  isSaving
                      ? 'Saving…'
                      : isSaved
                      ? 'Saved'
                      : 'Save',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheatSheetCard extends StatelessWidget {
  const _CheatSheetCard({
    required this.entry,
    required this.savedWords,
    required this.savingWords,
    required this.onOpenWord,
    required this.onSaveWord,
  });

  final CheatSheetEntry entry;
  final Set<String> savedWords;
  final Set<String> savingWords;
  final ValueChanged<String> onOpenWord;
  final ValueChanged<String> onSaveWord;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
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
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                'Instead of “${entry.basicWord}”',
                style: LexiconTheme.serifStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  color: palette.headingInk,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.highlightBg,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: palette.highlightBorder),
                ),
                child: Text(
                  entry.difficulty.toUpperCase(),
                  style: LexiconTheme.monoStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: palette.highlightFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < entry.upgrades.length; i++) ...<Widget>[
            _PowerWordCard(
              item: entry.upgrades[i],
              isSaved: savedWords.contains(
                entry.upgrades[i].word.trim().toLowerCase(),
              ),
              isSaving: savingWords.contains(
                entry.upgrades[i].word.trim().toLowerCase(),
              ),
              onOpen: () => onOpenWord(entry.upgrades[i].word),
              onSave: () => onSaveWord(entry.upgrades[i].word),
            ),
            if (i < entry.upgrades.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
