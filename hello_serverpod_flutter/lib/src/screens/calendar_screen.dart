import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

import '../core/app_constants.dart';
import '../data/vocabulary_repository.dart';
import '../theme/lexicon_theme.dart';

/// 5th top-level section: GitHub-style daily activity heatmap.
///
/// Green square intensity reflects ALL real user activities (Saved Words,
/// Search History, Discovery History, and Game Lab / Quiz plays) grouped by
/// the user's local calendar day. Hovering a cell on desktop (or tapping on
/// mobile) shows **ONLY** the words saved to Collection on that date — never
/// searches, viewed words, or skipped words.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.repository,
    required this.onOpenWord,
    required this.onSignIn,
    required this.onEnterDemo,
    this.forceDisableAnimations,
  });

  final VocabularyRepository repository;
  final void Function(String word, {bool recordHistory}) onOpenWord;
  final VoidCallback onSignIn;
  final VoidCallback onEnterDemo;
  final bool? forceDisableAnimations;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const int _rollingSentinel = -1;

  int _selectedYear = _rollingSentinel; // -1 = last 52 weeks
  bool _isLoading = false;
  String? _errorMessage;
  List<ActivityCalendarDay> _rawDays = const <ActivityCalendarDay>[];
  Map<String, ActivityCalendarDay> _dayMap =
      const <String, ActivityCalendarDay>{};

  // Hover/pin state for desktop OverlayEntry popover.
  OverlayEntry? _popoverEntry;
  Timer? _hidePopoverTimer;
  String? _hoveredDateKey;
  String? _pinnedDateKey;
  bool _isPointerOverPopover = false;

  // Mobile/touch selected date panel.
  String? _selectedMobileDateKey;

  bool _wasAuthenticated = false;
  bool _wasDemoMode = false;

  final ScrollController _gridScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _wasAuthenticated = widget.repository.isAuthenticated;
    _wasDemoMode = widget.repository.isDemoMode;
    widget.repository.authListenable.addListener(_handleAuthChanged);
    if (widget.repository.isAuthenticated) {
      unawaited(_loadCalendar());
    }
  }

  @override
  void didUpdateWidget(covariant CalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      oldWidget.repository.authListenable.removeListener(_handleAuthChanged);
      widget.repository.authListenable.addListener(_handleAuthChanged);
      _wasAuthenticated = widget.repository.isAuthenticated;
      _wasDemoMode = widget.repository.isDemoMode;
      _dismissPopover();
      if (widget.repository.isAuthenticated) {
        unawaited(_loadCalendar());
      } else {
        setState(() {
          _rawDays = const <ActivityCalendarDay>[];
          _dayMap = const <String, ActivityCalendarDay>{};
          _errorMessage = null;
        });
      }
    }
  }

  @override
  void dispose() {
    _hidePopoverTimer?.cancel();
    _dismissPopover();
    widget.repository.authListenable.removeListener(_handleAuthChanged);
    _gridScrollController.dispose();
    super.dispose();
  }

  void _handleAuthChanged() {
    final nowAuth = widget.repository.isAuthenticated;
    final nowDemo = widget.repository.isDemoMode;
    if (nowAuth == _wasAuthenticated && nowDemo == _wasDemoMode) return;
    _wasAuthenticated = nowAuth;
    _wasDemoMode = nowDemo;
    _dismissPopover();
    if (!mounted) return;
    if (nowAuth) {
      unawaited(_loadCalendar());
    } else {
      setState(() {
        _rawDays = const <ActivityCalendarDay>[];
        _dayMap = const <String, ActivityCalendarDay>{};
        _selectedMobileDateKey = null;
        _pinnedDateKey = null;
        _errorMessage = null;
      });
    }
  }

  Future<void> _loadCalendar() async {
    if (!widget.repository.isAuthenticated) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final offsetMinutes = DateTime.now().timeZoneOffset.inMinutes;
      final days = await widget.repository.getActivityCalendar(
        year: _selectedYear == _rollingSentinel ? null : _selectedYear,
        tzOffsetMinutes: offsetMinutes,
      );
      if (!mounted) return;
      final map = <String, ActivityCalendarDay>{
        for (final day in days) day.dateKey: day,
      };
      setState(() {
        _rawDays = days;
        _dayMap = map;
        _isLoading = false;
      });
      // Gently scroll heatmap to the most recent end on smaller widths.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_gridScrollController.hasClients) return;
        final max = _gridScrollController.position.maxScrollExtent;
        if (max > 0) {
          _gridScrollController.jumpTo(max);
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = formatFriendlyError(error);
      });
    }
  }

  static String _formatDateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String _formatDisplayDate(DateTime dt) {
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
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  _CalendarRange _computeRange() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (_selectedYear == _rollingSentinel) {
      // Rolling 52 weeks ending on the Saturday of the current week.
      final daysToSaturday = DateTime.saturday - (today.weekday % 7);
      final endDate = today.add(Duration(days: daysToSaturday));
      final startDate = endDate.subtract(const Duration(days: 52 * 7 - 1));
      return _CalendarRange(start: startDate, end: endDate, today: today);
    }

    final jan1 = DateTime(_selectedYear, 1, 1);
    final dec31 = DateTime(_selectedYear, 12, 31);
    // Align start backward to Sunday.
    final startShift = jan1.weekday % 7;
    final endShift = DateTime.saturday - (dec31.weekday % 7);
    return _CalendarRange(
      start: jan1.subtract(Duration(days: startShift)),
      end: dec31.add(Duration(days: endShift)),
      today: today,
      clipYear: _selectedYear,
    );
  }

  _CalendarStats _computeStats() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final activeKeys = <String>{};
    var totalSaved = 0;
    for (final day in _rawDays) {
      if (day.totalCount > 0) {
        activeKeys.add(day.dateKey);
      }
      totalSaved += day.savedWords.length;
    }

    // Current streak (counting backward from today, or yesterday if today has no activity yet).
    var currentStreak = 0;
    var cursor = activeKeys.contains(_formatDateKey(today))
        ? today
        : today.subtract(const Duration(days: 1));
    while (activeKeys.contains(_formatDateKey(cursor))) {
      currentStreak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    // Longest streak across returned days.
    final sortedKeys = activeKeys.toList()..sort();
    var longestStreak = 0;
    var run = 0;
    DateTime? prevDate;
    for (final key in sortedKeys) {
      final parts = key.split('-');
      if (parts.length != 3) continue;
      final dt = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      if (prevDate != null && dt.difference(prevDate).inDays == 1) {
        run += 1;
      } else {
        run = 1;
      }
      if (run > longestStreak) longestStreak = run;
      prevDate = dt;
    }

    return _CalendarStats(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      activeDays: activeKeys.length,
      totalSavedWords: totalSaved,
    );
  }

  int _levelForCount(int count) {
    if (count <= 0) return 0;
    if (count == 1) return 1;
    if (count <= 3) return 2;
    if (count <= 6) return 3;
    return 4;
  }

  void _scheduleHidePopover() {
    _hidePopoverTimer?.cancel();
    _hidePopoverTimer = Timer(const Duration(milliseconds: 140), () {
      if (!mounted) return;
      if (_isPointerOverPopover || _pinnedDateKey != null) return;
      _dismissPopover();
    });
  }

  void _dismissPopover() {
    _hidePopoverTimer?.cancel();
    _popoverEntry?.remove();
    _popoverEntry = null;
    if (_hoveredDateKey != null && mounted) {
      setState(() => _hoveredDateKey = null);
    } else {
      _hoveredDateKey = null;
    }
  }

  void _showPopoverForCell({
    required BuildContext cellContext,
    required DateTime date,
    required ActivityCalendarDay? day,
    required bool isPinned,
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    final box = cellContext.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final cellTopLeft = box.localToGlobal(Offset.zero);
    final cellRect = cellTopLeft & box.size;
    final viewport = MediaQuery.sizeOf(context);
    final dateKey = _formatDateKey(date);

    _hidePopoverTimer?.cancel();
    _popoverEntry?.remove();

    final palette = context.palette;
    _hoveredDateKey = dateKey;
    if (isPinned) {
      setState(() => _pinnedDateKey = dateKey);
    }

    _popoverEntry = OverlayEntry(
      builder: (overlayContext) {
        const popoverWidth = 286.0;
        const margin = 12.0;

        // Place horizontally centered over the cell, clamped inside viewport.
        final desiredLeft = cellRect.center.dx - popoverWidth / 2;
        final left = desiredLeft
            .clamp(
              margin,
              math.max(margin, viewport.width - popoverWidth - margin),
            )
            .toDouble();

        // Prefer above the cell; flip below if near the top edge.
        final showAbove = cellRect.top > 210;
        final top = showAbove ? null : cellRect.bottom + 8;
        final bottom = showAbove
            ? (viewport.height - cellRect.top + 8)
            : null;

        return Positioned(
          left: left,
          top: top,
          bottom: bottom,
          width: popoverWidth,
          child: MouseRegion(
            onEnter: (_) {
              _hidePopoverTimer?.cancel();
              _isPointerOverPopover = true;
            },
            onExit: (_) {
              _isPointerOverPopover = false;
              _scheduleHidePopover();
            },
            child: Material(
              color: Colors.transparent,
              child: _SavedWordsPopoverCard(
                palette: palette,
                dateLabel: _formatDisplayDate(date),
                day: day,
                isPinned: isPinned,
                onClose: () {
                  setState(() => _pinnedDateKey = null);
                  _dismissPopover();
                },
                onOpenWord: (word) {
                  setState(() => _pinnedDateKey = null);
                  _dismissPopover();
                  widget.onOpenWord(word, recordHistory: false);
                },
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(_popoverEntry!);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isWide = MediaQuery.sizeOf(context).width >= kHeroDesktopBreakpoint;
    final horizontalPadding = isWide ? 32.0 : 16.0;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (_pinnedDateKey != null && !_isPointerOverPopover) {
          setState(() => _pinnedDateKey = null);
          _dismissPopover();
        }
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          isWide ? 28 : 16,
          horizontalPadding,
          isWide ? 36 : 48,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1680),
            child: !widget.repository.isAuthenticated
                ? _buildSignedOutPrompt(palette, isWide)
                : _buildAuthenticatedBody(palette, isWide),
          ),
        ),
      ),
    );
  }

  Widget _buildSignedOutPrompt(LexiconPalette palette, bool isWide) {
    return Container(
      padding: EdgeInsets.all(isWide ? 40 : 24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(
              alpha: palette.isMonochrome ? 0.35 : 0.04,
            ),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.highlightBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.highlightBorder),
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: palette.isMonochrome
                      ? palette.headingInk
                      : LexiconColors.cobalt,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'ACTIVITY CALENDAR',
                      style: LexiconTheme.monoStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: palette.mutedInk,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Track every day you grow your vocabulary',
                      style: LexiconTheme.serifStyle(
                        fontSize: isWide ? 28 : 22,
                        fontWeight: FontWeight.w700,
                        color: palette.headingInk,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Sign in or try Demo Mode to track your daily word streak and saved calendar. '
            'Every green square captures your searches, saves, discoveries, and quiz sessions — '
            'hovering any date reveals only the words saved to your Collection on that day.',
            style: LexiconTheme.sansStyle(
              fontSize: 15,
              color: palette.bodyInk,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 22),
          // Subtle preview legend strip (zero fake stats).
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                'Less',
                style: LexiconTheme.monoStyle(
                  fontSize: 11,
                  color: palette.mutedInk,
                ),
              ),
              for (final swatch in palette.heatmapColors)
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: swatch,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              Text(
                'More',
                style: LexiconTheme.monoStyle(
                  fontSize: 11,
                  color: palette.mutedInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              FilledButton.icon(
                key: const ValueKey<String>('calendar_sign_in_button'),
                onPressed: widget.onSignIn,
                icon: const Icon(Icons.person_outline_rounded, size: 18),
                label: const Text('Sign In'),
              ),
              OutlinedButton.icon(
                key: const ValueKey<String>('calendar_demo_button'),
                onPressed: widget.onEnterDemo,
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: const Text('Explore Demo Mode'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAuthenticatedBody(LexiconPalette palette, bool isWide) {
    final stats = _computeStats();
    final range = _computeRange();
    final currentYear = DateTime.now().year;
    final years = <int>[
      _rollingSentinel,
      currentYear,
      currentYear - 1,
      currentYear - 2,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Top Header Card
        Container(
          padding: EdgeInsets.all(isWide ? 28 : 20),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.border),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: palette.isMonochrome ? 0.32 : 0.04,
                ),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Wrap(
            spacing: 16,
            runSpacing: 14,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.calendar_month_rounded,
                          size: 16,
                          color: palette.sparkle,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          widget.repository.isDemoMode
                              ? 'DEMO ACTIVITY JOURNAL'
                              : 'PERSONAL ACTIVITY JOURNAL',
                          style: LexiconTheme.monoStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: palette.mutedInk,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Vocabulary Calendar',
                      style: LexiconTheme.serifStyle(
                        fontSize: isWide ? 36 : 28,
                        fontWeight: FontWeight.w700,
                        color: palette.headingInk,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Green squares glow for every search, save, discovery, and quiz session. '
                      '${isWide ? 'Hover' : 'Tap'} any square to see only the words saved to your Collection on that date.',
                      style: LexiconTheme.sansStyle(
                        fontSize: 14.5,
                        color: palette.bodyInk,
                        height: 1.48,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: palette.chipSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedYear,
                    dropdownColor: palette.surface,
                    style: LexiconTheme.sansStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: palette.headingInk,
                    ),
                    icon: Icon(
                      Icons.expand_more_rounded,
                      color: palette.headingInk,
                    ),
                    items: <DropdownMenuItem<int>>[
                      for (final y in years)
                        DropdownMenuItem<int>(
                          value: y,
                          child: Text(
                            y == _rollingSentinel ? 'Last 12 Months' : '$y',
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null || value == _selectedYear) return;
                      _dismissPopover();
                      setState(() {
                        _selectedYear = value;
                        _pinnedDateKey = null;
                        _selectedMobileDateKey = null;
                      });
                      unawaited(_loadCalendar());
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Real Stats Strip
        _StatsStrip(stats: stats, palette: palette, isWide: isWide),
        const SizedBox(height: 18),

        // Error Banner
        if (_errorMessage != null) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.errorBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.errorFg.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.error_outline_rounded, color: palette.errorFg),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: LexiconTheme.sansStyle(
                      fontSize: 13.5,
                      color: palette.errorFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _loadCalendar,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],

        // Heatmap Grid Card
        Container(
          padding: EdgeInsets.all(isWide ? 26 : 16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (_isLoading)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 38),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: palette.accent,
                      ),
                    ),
                  ),
                )
              else ...<Widget>[
                _HeatmapGrid(
                  range: range,
                  dayMap: _dayMap,
                  palette: palette,
                  scrollController: _gridScrollController,
                  hoveredDateKey: _hoveredDateKey,
                  pinnedDateKey: _pinnedDateKey,
                  selectedMobileDateKey: _selectedMobileDateKey,
                  isWide: isWide,
                  levelForCount: _levelForCount,
                  formatDateKey: _formatDateKey,
                  onHoverEnter: (cellCtx, date, day) {
                    if (!isWide) return;
                    if (_pinnedDateKey != null &&
                        _pinnedDateKey != _formatDateKey(date)) {
                      return;
                    }
                    _showPopoverForCell(
                      cellContext: cellCtx,
                      date: date,
                      day: day,
                      isPinned: _pinnedDateKey == _formatDateKey(date),
                    );
                  },
                  onHoverExit: () {
                    if (!isWide) return;
                    _scheduleHidePopover();
                  },
                  onCellTap: (cellCtx, date, day) {
                    final key = _formatDateKey(date);
                    if (isWide) {
                      if (_pinnedDateKey == key) {
                        setState(() => _pinnedDateKey = null);
                        _dismissPopover();
                      } else {
                        _showPopoverForCell(
                          cellContext: cellCtx,
                          date: date,
                          day: day,
                          isPinned: true,
                        );
                      }
                    } else {
                      setState(() {
                        _selectedMobileDateKey =
                            _selectedMobileDateKey == key ? null : key;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      '${isWide ? 'Hover or click' : 'Tap'} a square to inspect saved words only',
                      style: LexiconTheme.sansStyle(
                        fontSize: 12.5,
                        color: palette.mutedInk,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'Less',
                          style: LexiconTheme.monoStyle(
                            fontSize: 11,
                            color: palette.mutedInk,
                          ),
                        ),
                        const SizedBox(width: 6),
                        for (final color in palette.heatmapColors) ...<Widget>[
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        const SizedBox(width: 2),
                        Text(
                          'More',
                          style: LexiconTheme.monoStyle(
                            fontSize: 11,
                            color: palette.mutedInk,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Mobile / touch selected date panel (strictly saved words only)
        if (!isWide && _selectedMobileDateKey != null) ...<Widget>[
          const SizedBox(height: 16),
          _buildMobileSelectedPanel(palette),
        ],
      ],
    );
  }

  Widget _buildMobileSelectedPanel(LexiconPalette palette) {
    final key = _selectedMobileDateKey!;
    final parts = key.split('-');
    final date = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    final day = _dayMap[key];
    return _SavedWordsPopoverCard(
      palette: palette,
      dateLabel: _formatDisplayDate(date),
      day: day,
      isPinned: false,
      onClose: () => setState(() => _selectedMobileDateKey = null),
      onOpenWord: (word) => widget.onOpenWord(word, recordHistory: false),
    );
  }
}

class _CalendarRange {
  const _CalendarRange({
    required this.start,
    required this.end,
    required this.today,
    this.clipYear,
  });

  final DateTime start;
  final DateTime end;
  final DateTime today;
  final int? clipYear;
}

class _CalendarStats {
  const _CalendarStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.activeDays,
    required this.totalSavedWords,
  });

  final int currentStreak;
  final int longestStreak;
  final int activeDays;
  final int totalSavedWords;
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({
    required this.stats,
    required this.palette,
    required this.isWide,
  });

  final _CalendarStats stats;
  final LexiconPalette palette;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final items = <({String label, String value, IconData icon})>[
      (
        label: 'Current Streak',
        value: '${stats.currentStreak} ${stats.currentStreak == 1 ? 'day' : 'days'}',
        icon: Icons.local_fire_department_rounded,
      ),
      (
        label: 'Longest Streak',
        value: '${stats.longestStreak} ${stats.longestStreak == 1 ? 'day' : 'days'}',
        icon: Icons.emoji_events_outlined,
      ),
      (
        label: 'Active Days',
        value: '${stats.activeDays}',
        icon: Icons.grid_view_rounded,
      ),
      (
        label: 'Saved Words',
        value: '${stats.totalSavedWords}',
        icon: Icons.bookmark_rounded,
      ),
    ];

    if (!isWide) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.15,
        children: <Widget>[
          for (final item in items) _StatTile(item: item, palette: palette),
        ],
      );
    }

    return Row(
      children: <Widget>[
        for (var i = 0; i < items.length; i++) ...<Widget>[
          Expanded(child: _StatTile(item: items[i], palette: palette)),
          if (i < items.length - 1) const SizedBox(width: 14),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.item, required this.palette});

  final ({String label, String value, IconData icon}) item;
  final LexiconPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: palette.chipSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              item.icon,
              size: 18,
              color: palette.isMonochrome
                  ? palette.headingInk
                  : LexiconColors.cobalt,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  item.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LexiconTheme.serifStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: palette.headingInk,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LexiconTheme.monoStyle(
                    fontSize: 10.5,
                    color: palette.mutedInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeatmapGrid extends StatelessWidget {
  const _HeatmapGrid({
    required this.range,
    required this.dayMap,
    required this.palette,
    required this.scrollController,
    required this.hoveredDateKey,
    required this.pinnedDateKey,
    required this.selectedMobileDateKey,
    required this.isWide,
    required this.levelForCount,
    required this.formatDateKey,
    required this.onHoverEnter,
    required this.onHoverExit,
    required this.onCellTap,
  });

  final _CalendarRange range;
  final Map<String, ActivityCalendarDay> dayMap;
  final LexiconPalette palette;
  final ScrollController scrollController;
  final String? hoveredDateKey;
  final String? pinnedDateKey;
  final String? selectedMobileDateKey;
  final bool isWide;
  final int Function(int count) levelForCount;
  final String Function(DateTime date) formatDateKey;
  final void Function(BuildContext ctx, DateTime date, ActivityCalendarDay? day)
  onHoverEnter;
  final VoidCallback onHoverExit;
  final void Function(BuildContext ctx, DateTime date, ActivityCalendarDay? day)
  onCellTap;

  @override
  Widget build(BuildContext context) {
    const cellSize = 14.0;
    const cellGap = 4.0;
    const colWidth = cellSize + cellGap;
    const weekdayWidth = 34.0;
    const monthNames = <String>[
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

    final totalDays = range.end.difference(range.start).inDays + 1;
    final weekCount = (totalDays / 7).ceil();

    // Determine month label positions cleanly without overlapping.
    final monthLabels = <int, String>{};
    int? lastMonth;
    var lastLabelCol = -4;
    for (var w = 0; w < weekCount; w++) {
      final weekStart = range.start.add(Duration(days: w * 7));
      final labelDate = range.clipYear != null && weekStart.year < range.clipYear!
          ? DateTime(range.clipYear!, 1, 1)
          : weekStart;
      if (labelDate.month != lastMonth && (w - lastLabelCol) >= 3) {
        if (range.clipYear == null || labelDate.year == range.clipYear) {
          monthLabels[w] = monthNames[labelDate.month - 1];
          lastMonth = labelDate.month;
          lastLabelCol = w;
        }
      }
    }

    return Scrollbar(
      controller: scrollController,
      thumbVisibility: !isWide,
      child: SingleChildScrollView(
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Weekday labels column (Mon, Wed, Fri)
            Padding(
              padding: const EdgeInsets.only(top: 22),
              child: SizedBox(
                width: weekdayWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (var row = 0; row < 7; row++)
                      SizedBox(
                        height: row == 6 ? cellSize : cellSize + cellGap,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            row == 1
                                ? 'Mon'
                                : row == 3
                                ? 'Wed'
                                : row == 5
                                ? 'Fri'
                                : '',
                            style: LexiconTheme.monoStyle(
                              fontSize: 10,
                              color: palette.mutedInk,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Month labels + week columns
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  height: 20,
                  width: weekCount * colWidth,
                  child: Stack(
                    children: <Widget>[
                      for (final entry in monthLabels.entries)
                        Positioned(
                          left: entry.key * colWidth,
                          top: 0,
                          child: Text(
                            entry.value,
                            style: LexiconTheme.monoStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: palette.mutedInk,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (var w = 0; w < weekCount; w++)
                      Padding(
                        padding: EdgeInsets.only(
                          right: w == weekCount - 1 ? 0 : cellGap,
                        ),
                        child: Column(
                          children: <Widget>[
                            for (var d = 0; d < 7; d++) ...<Widget>[
                              Builder(
                                builder: (cellCtx) {
                                  final date = range.start.add(
                                    Duration(days: w * 7 + d),
                                  );
                                  final outOfYear =
                                      range.clipYear != null &&
                                      date.year != range.clipYear;
                                  final isFuture = date.isAfter(range.today);
                                  if (outOfYear) {
                                    return const SizedBox(
                                      width: cellSize,
                                      height: cellSize,
                                    );
                                  }

                                  final key = formatDateKey(date);
                                  final day = dayMap[key];
                                  final level = isFuture
                                      ? 0
                                      : levelForCount(day?.totalCount ?? 0);
                                  final color = palette.heatmapColors[level];
                                  final isToday = date == range.today;
                                  final isHighlighted =
                                      hoveredDateKey == key ||
                                      pinnedDateKey == key ||
                                      selectedMobileDateKey == key;

                                  return MouseRegion(
                                    cursor: isFuture
                                        ? SystemMouseCursors.basic
                                        : SystemMouseCursors.click,
                                    onEnter: (_) {
                                      if (!isFuture) {
                                        onHoverEnter(cellCtx, date, day);
                                      }
                                    },
                                    onExit: (_) => onHoverExit(),
                                    child: GestureDetector(
                                      onTap: isFuture
                                          ? null
                                          : () => onCellTap(cellCtx, date, day),
                                      child: Container(
                                        width: cellSize,
                                        height: cellSize,
                                        decoration: BoxDecoration(
                                          color: isFuture
                                              ? color.withValues(alpha: 0.35)
                                              : color,
                                          borderRadius:
                                              BorderRadius.circular(3),
                                          border: isHighlighted
                                              ? Border.all(
                                                  color: palette.headingInk,
                                                  width: 1.6,
                                                )
                                              : isToday
                                              ? Border.all(
                                                  color: palette.isMonochrome
                                                      ? Colors.white
                                                      : LexiconColors.cobalt,
                                                  width: 1.4,
                                                )
                                              : null,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              if (d < 6) const SizedBox(height: cellGap),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating popover (or mobile card) displaying **ONLY** the words saved to
/// Collection on the selected date. Never lists searches, viewed, or skipped words.
class _SavedWordsPopoverCard extends StatelessWidget {
  const _SavedWordsPopoverCard({
    required this.palette,
    required this.dateLabel,
    required this.day,
    required this.isPinned,
    required this.onClose,
    required this.onOpenWord,
  });

  final LexiconPalette palette;
  final String dateLabel;
  final ActivityCalendarDay? day;
  final bool isPinned;
  final VoidCallback onClose;
  final ValueChanged<String> onOpenWord;

  @override
  Widget build(BuildContext context) {
    final total = day?.totalCount ?? 0;
    final savedWords = day?.savedWords ?? const <CalendarSavedWord>[];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border, width: 1.2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(
              alpha: palette.isMonochrome ? 0.55 : 0.14,
            ),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  total == 0 ? '$dateLabel · No activity' : dateLabel,
                  style: LexiconTheme.monoStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: palette.headingInk,
                  ),
                ),
              ),
              if (isPinned)
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: onClose,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: palette.mutedInk,
                    ),
                  ),
                ),
            ],
          ),
          if (total > 0 && savedWords.isEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              'Active on this day — no words saved to Collection.',
              style: LexiconTheme.sansStyle(
                fontSize: 12.5,
                color: palette.mutedInk,
                height: 1.4,
              ),
            ),
          ] else if (savedWords.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              '${savedWords.length} ${savedWords.length == 1 ? 'word' : 'words'} saved',
              style: LexiconTheme.sansStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: palette.successFg,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final item in savedWords)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(9),
                          onTap: () => onOpenWord(item.word),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: palette.chipSurface,
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: palette.border),
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        item.displayWord,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: LexiconTheme.serifStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: palette.headingInk,
                                        ),
                                      ),
                                      if (item.hindiMeaning.trim().isNotEmpty)
                                        Text(
                                          item.hindiMeaning.trim(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: LexiconTheme.sansStyle(
                                            fontSize: 11.5,
                                            color: palette.mutedInk,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.surface,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: palette.border),
                                  ),
                                  child: Text(
                                    item.primaryPos.toUpperCase(),
                                    style: LexiconTheme.monoStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: palette.mutedInk,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
