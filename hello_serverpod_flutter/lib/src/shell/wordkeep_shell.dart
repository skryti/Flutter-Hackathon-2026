import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/pronunciation_player.dart';
import '../data/vocabulary_repository.dart';
import '../screens/calendar_screen.dart';
import '../screens/collection_screen.dart';
import '../screens/discover_screen.dart';
import '../screens/explore_screen.dart';
import '../screens/game_lab_screen.dart';
import '../theme/lexicon_theme.dart';
import '../theme/lexicon_theme_controller.dart';
import '../widgets/alphabet_rain_easter_egg.dart';
import '../widgets/auth_sheet.dart';

/// Top-level sections in the Wordkeep navigation shell.
enum WordkeepSection {
  explore,
  collection,
  discover,
  gameLab,
  calendar,
}

/// Responsive editorial navigation shell for Wordkeep.
///
/// Renders a persistent left [NavigationRail] on tablet/desktop viewports
/// (`width >= kDesktopBreakpoint`) and a compact editorial top bar + bottom
/// [NavigationBar] on mobile viewports (`width < kDesktopBreakpoint`).
class WordkeepShell extends StatefulWidget {
  const WordkeepShell({
    super.key,
    required this.repository,
    required this.pronunciationPlayer,
    this.themeController,
    this.forceDisableAnimations,
  });

  final VocabularyRepository repository;
  final PronunciationPlayer pronunciationPlayer;
  final LexiconThemeController? themeController;
  final bool? forceDisableAnimations;

  @override
  State<WordkeepShell> createState() => _WordkeepShellState();
}

class _WordkeepShellState extends State<WordkeepShell> {
  WordkeepSection _activeSection = WordkeepSection.explore;
  String? _pendingExploreWord;
  bool _pendingRecordHistory = true;

  void _selectSection(WordkeepSection nextSection) {
    final wasOnAnotherTab = _activeSection != WordkeepSection.explore;
    final goingToExplore = nextSection == WordkeepSection.explore;

    setState(() => _activeSection = nextSection);

    if (wasOnAnotherTab && goingToExplore) {
      final disableAnimations =
          (widget.forceDisableAnimations ?? false) ||
          (MediaQuery.maybeOf(context)?.disableAnimations ?? false);
      if (!disableAnimations) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          AlphabetRainEasterEgg.trigger(context);
        });
      }
    }
  }

  void _openWordInExplore(String word, {bool recordHistory = true}) {
    final trimmed = word.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _pendingExploreWord = trimmed;
      _pendingRecordHistory = recordHistory;
      _activeSection = WordkeepSection.explore;
    });
  }

  void _consumePendingExploreWord() {
    if (_pendingExploreWord == null) return;
    setState(() {
      _pendingExploreWord = null;
      _pendingRecordHistory = true;
    });
  }

  Future<void> _openAccountDialog() async {
    await showAuthDialog(context, widget.repository);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final mediaDisableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final disableAnimations =
        (widget.forceDisableAnimations ?? false) || mediaDisableAnimations;

    return ListenableBuilder(
      listenable: widget.repository.authListenable,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= kDesktopBreakpoint;
            final isWideDesktop = constraints.maxWidth >= kWideBreakpoint;

            final bodyContent = Column(
              children: <Widget>[
                Expanded(
                  child: AnimatedSwitcher(
                    duration: disableAnimations
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: _buildActiveSection(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: Center(
                    child: Text(
                      'Developed by Sanskriti Yadav',
                      style: LexiconTheme.sansStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: palette.mutedInk,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ],
            );

            if (isDesktop) {
              return Material(
                color: palette.canvas,
                child: SafeArea(
                  child: Row(
                    children: <Widget>[
                      _DesktopNavRail(
                        activeSection: _activeSection,
                        extended: isWideDesktop,
                        isAuthenticated: widget.repository.isAuthenticated,
                        isDemoMode: widget.repository.isDemoMode,
                        userEmail: widget.repository.currentUserEmail,
                        onSelectSection: _selectSection,
                        onAccountTap: _openAccountDialog,
                        onExitDemo: widget.repository.exitDemoMode,
                      ),
                      Expanded(
                        child: Scaffold(
                          backgroundColor: palette.canvas,
                          body: bodyContent,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Scaffold(
              backgroundColor: palette.canvas,
              appBar: AppBar(
                backgroundColor: palette.sidebarBg,
                foregroundColor: palette.sidebarTitle,
                titleSpacing: 16,
                title: Row(
                  children: <Widget>[
                    const _BrandMonogramBadge(size: 32),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        appName,
                        overflow: TextOverflow.ellipsis,
                        style: LexiconTheme.serifStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: palette.sidebarTitle,
                        ),
                      ),
                    ),
                  ],
                ),
                actions: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _MobileAccountButton(
                      isAuthenticated: widget.repository.isAuthenticated,
                      isDemoMode: widget.repository.isDemoMode,
                      onPressed: _openAccountDialog,
                    ),
                  ),
                ],
              ),
              body: bodyContent,
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                  color: palette.sidebarBg,
                  border: Border(
                    top: BorderSide(color: palette.sidebarDivider),
                  ),
                ),
                child: NavigationBar(
                  backgroundColor: palette.sidebarBg,
                  indicatorColor: palette.sidebarActiveBg,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  selectedIndex: _activeSection.index,
                  onDestinationSelected: (index) =>
                      _selectSection(WordkeepSection.values[index]),
                  destinations: const <NavigationDestination>[
                    NavigationDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore_rounded),
                      label: 'Explore',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.bookmarks_outlined),
                      selectedIcon: Icon(Icons.bookmarks_rounded),
                      label: 'Collection',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.auto_awesome_outlined),
                      selectedIcon: Icon(Icons.auto_awesome_rounded),
                      label: 'Discover',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.bolt_outlined),
                      selectedIcon: Icon(Icons.bolt_rounded),
                      label: 'Games',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.calendar_month_outlined),
                      selectedIcon: Icon(Icons.calendar_month_rounded),
                      label: 'Calendar',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActiveSection() {
    return switch (_activeSection) {
      WordkeepSection.explore => ExploreScreen(
        key: const ValueKey<WordkeepSection>(WordkeepSection.explore),
        repository: widget.repository,
        pronunciationPlayer: widget.pronunciationPlayer,
        themeController: widget.themeController,
        pendingWord: _pendingExploreWord,
        pendingRecordHistory: _pendingRecordHistory,
        onPendingWordConsumed: _consumePendingExploreWord,
        forceDisableAnimations: widget.forceDisableAnimations,
      ),
      WordkeepSection.collection => CollectionScreen(
        key: const ValueKey<WordkeepSection>(WordkeepSection.collection),
        repository: widget.repository,
        onOpenWord: _openWordInExplore,
        forceDisableAnimations: widget.forceDisableAnimations,
      ),
      WordkeepSection.discover => DiscoverScreen(
        key: const ValueKey<WordkeepSection>(WordkeepSection.discover),
        repository: widget.repository,
        pronunciationPlayer: widget.pronunciationPlayer,
        onOpenWord: _openWordInExplore,
        forceDisableAnimations: widget.forceDisableAnimations,
      ),
      WordkeepSection.gameLab => GameLabScreen(
        key: const ValueKey<WordkeepSection>(WordkeepSection.gameLab),
        repository: widget.repository,
        onOpenWord: _openWordInExplore,
        forceDisableAnimations: widget.forceDisableAnimations,
      ),
      WordkeepSection.calendar => CalendarScreen(
        key: const ValueKey<WordkeepSection>(WordkeepSection.calendar),
        repository: widget.repository,
        onOpenWord: _openWordInExplore,
        onSignIn: _openAccountDialog,
        onEnterDemo: widget.repository.enterDemoMode,
        forceDisableAnimations: widget.forceDisableAnimations,
      ),
    };
  }
}

class _DesktopNavRail extends StatelessWidget {
  const _DesktopNavRail({
    required this.activeSection,
    required this.extended,
    required this.isAuthenticated,
    required this.isDemoMode,
    required this.userEmail,
    required this.onSelectSection,
    required this.onAccountTap,
    required this.onExitDemo,
  });

  final WordkeepSection activeSection;
  final bool extended;
  final bool isAuthenticated;
  final bool isDemoMode;
  final String? userEmail;
  final ValueChanged<WordkeepSection> onSelectSection;
  final VoidCallback onAccountTap;
  final VoidCallback onExitDemo;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    const navItems = <({
      WordkeepSection section,
      IconData icon,
      IconData selectedIcon,
      String label,
    })>[
      (
        section: WordkeepSection.explore,
        icon: Icons.explore_outlined,
        selectedIcon: Icons.explore_rounded,
        label: 'Explore',
      ),
      (
        section: WordkeepSection.collection,
        icon: Icons.bookmarks_outlined,
        selectedIcon: Icons.bookmarks_rounded,
        label: 'Collection',
      ),
      (
        section: WordkeepSection.discover,
        icon: Icons.auto_awesome_outlined,
        selectedIcon: Icons.auto_awesome_rounded,
        label: 'Discover',
      ),
      (
        section: WordkeepSection.gameLab,
        icon: Icons.bolt_outlined,
        selectedIcon: Icons.bolt_rounded,
        label: 'Game Lab',
      ),
      (
        section: WordkeepSection.calendar,
        icon: Icons.calendar_month_outlined,
        selectedIcon: Icons.calendar_month_rounded,
        label: 'Calendar',
      ),
    ];

    return Container(
      width: extended ? 252 : 88,
      decoration: BoxDecoration(
        color: palette.sidebarBg,
        border: Border(
          right: BorderSide(color: palette.sidebarDivider),
        ),
      ),
      child: Column(
        children: <Widget>[
          if (extended) ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 26),
              child: Row(
                children: <Widget>[
                  const _BrandMonogramBadge(size: 36),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            appName,
                            maxLines: 1,
                            softWrap: false,
                            style: LexiconTheme.serifStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: palette.sidebarTitle,
                            ),
                          ),
                        ),
                        Text(
                          'Lexicon Atelier',
                          overflow: TextOverflow.ellipsis,
                          style: LexiconTheme.monoStyle(
                            fontSize: 10,
                            color: palette.sidebarSubtitle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                children: <Widget>[
                  for (final item in navItems) ...<Widget>[
                    _DesktopSidebarNavPill(
                      icon: item.icon,
                      selectedIcon: item.selectedIcon,
                      label: item.label,
                      selected: activeSection == item.section,
                      disableAnimations: disableAnimations,
                      onTap: () => onSelectSection(item.section),
                    ),
                    const SizedBox(height: 6),
                  ],
                ],
              ),
            ),
          ] else
            Expanded(
              child: NavigationRail(
                extended: false,
                minWidth: 86,
                backgroundColor: palette.sidebarBg,
                useIndicator: true,
                indicatorColor: palette.sidebarActiveBg,
                indicatorShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                selectedIconTheme: IconThemeData(
                  color: palette.sidebarActiveFg,
                  size: 22,
                ),
                unselectedIconTheme: IconThemeData(
                  color: palette.sidebarInactive,
                  size: 22,
                ),
                selectedLabelTextStyle: LexiconTheme.sansStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.sidebarActiveBg,
                ),
                unselectedLabelTextStyle: LexiconTheme.sansStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: palette.sidebarInactive,
                ),
                labelType: NavigationRailLabelType.all,
                selectedIndex: activeSection.index,
                onDestinationSelected: (index) =>
                    onSelectSection(WordkeepSection.values[index]),
                leading: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 18, 8, 20),
                  child: Column(
                    children: <Widget>[
                      const _BrandMonogramBadge(size: 36),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          appName,
                          maxLines: 1,
                          softWrap: false,
                          style: LexiconTheme.serifStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: palette.sidebarTitle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                destinations: const <NavigationRailDestination>[
                  NavigationRailDestination(
                    icon: Icon(Icons.explore_outlined),
                    selectedIcon: Icon(Icons.explore_rounded),
                    label: Text('Explore'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.bookmarks_outlined),
                    selectedIcon: Icon(Icons.bookmarks_rounded),
                    label: Text('Collection'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.auto_awesome_outlined),
                    selectedIcon: Icon(Icons.auto_awesome_rounded),
                    label: Text('Discover'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.bolt_outlined),
                    selectedIcon: Icon(Icons.bolt_rounded),
                    label: Text('Game Lab'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.calendar_month_outlined),
                    selectedIcon: Icon(Icons.calendar_month_rounded),
                    label: Text('Calendar'),
                  ),
                ],
              ),
            ),
          Divider(color: palette.sidebarDivider, height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 16),
            child: _RailAccountPill(
              extended: extended,
              isAuthenticated: isAuthenticated,
              isDemoMode: isDemoMode,
              userEmail: userEmail,
              onTap: onAccountTap,
              onExitDemo: onExitDemo,
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopSidebarNavPill extends StatefulWidget {
  const _DesktopSidebarNavPill({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.disableAnimations,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final bool disableAnimations;
  final VoidCallback onTap;

  @override
  State<_DesktopSidebarNavPill> createState() => _DesktopSidebarNavPillState();
}

class _DesktopSidebarNavPillState extends State<_DesktopSidebarNavPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isSelected = widget.selected;
    final bgColor = isSelected
        ? palette.sidebarActiveBg
        : _hovered
        ? palette.sidebarHover
        : Colors.transparent;
    final fgColor = isSelected
        ? palette.sidebarActiveFg
        : palette.sidebarInactive;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: widget.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: widget.disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    isSelected ? widget.selectedIcon : widget.icon,
                    size: 21,
                    color: fgColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LexiconTheme.sansStyle(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: fgColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMonogramBadge extends StatefulWidget {
  const _BrandMonogramBadge({required this.size});

  final double size;

  @override
  State<_BrandMonogramBadge> createState() => _BrandMonogramBadgeState();
}

class _BrandMonogramBadgeState extends State<_BrandMonogramBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tapController;
  late final Animation<double> _tapScale;
  late final Animation<double> _tapTilt;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _tapScale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 0.88).chain(
          CurveTween(curve: Curves.easeOutCubic),
        ),
        weight: 28,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.88, end: 1.14).chain(
          CurveTween(curve: Curves.easeOutBack),
        ),
        weight: 42,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.14, end: 1.0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 30,
      ),
    ]).animate(_tapController);
    _tapTilt = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: -0.10),
        weight: 25,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: -0.10, end: 0.11),
        weight: 35,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.11, end: 0.0),
        weight: 40,
      ),
    ]).animate(_tapController);
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  void _handleTap() {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!disableAnimations) {
      _tapController.forward(from: 0.0);
    }
    AlphabetRainEasterEgg.trigger(context);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final hoverScale = (!_hovered || disableAnimations) ? 1.0 : 1.06;
    final hoverAngle = (!_hovered || disableAnimations) ? 0.0 : -0.07;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        child: AnimatedBuilder(
          animation: _tapController,
          builder: (context, child) {
            final scale =
                (disableAnimations ? 1.0 : _tapScale.value) * hoverScale;
            final angle =
                (disableAnimations ? 0.0 : _tapTilt.value) + hoverAngle;
            return Transform.rotate(
              angle: angle,
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: Container(
            width: widget.size,
            height: widget.size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.isMonochrome
                  ? const Color(0xFFE35B49)
                  : LexiconColors.vermilion,
              borderRadius: BorderRadius.circular(10),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: (palette.isMonochrome
                          ? const Color(0xFFE35B49)
                          : LexiconColors.vermilion)
                      .withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              appMonogram,
              style: LexiconTheme.serifStyle(
                fontSize: widget.size * 0.56,
                fontWeight: FontWeight.w700,
                color: LexiconColors.canvasParchment,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RailAccountPill extends StatelessWidget {
  const _RailAccountPill({
    required this.extended,
    required this.isAuthenticated,
    required this.isDemoMode,
    required this.userEmail,
    required this.onTap,
    required this.onExitDemo,
  });

  final bool extended;
  final bool isAuthenticated;
  final bool isDemoMode;
  final String? userEmail;
  final VoidCallback onTap;
  final VoidCallback onExitDemo;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bgColor = isDemoMode
        ? palette.sidebarActiveBg.withValues(alpha: 0.22)
        : isAuthenticated
        ? palette.sidebarActiveBg.withValues(alpha: 0.16)
        : const Color(0x1AFFFFFF);
    final fgColor = isAuthenticated
        ? LexiconColors.buttercreamActive
        : palette.sidebarTitle;

    final accountPill = Tooltip(
      message: isDemoMode
          ? 'Demo Mode active — click to Sign In or Exit Demo'
          : isAuthenticated
          ? (userEmail ?? 'Signed in — manage account')
          : 'Sign in or create an account',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey<String>('shell_account_button'),
          borderRadius: BorderRadius.circular(12),
          hoverColor: LexiconColors.sidebarSignInHover,
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: extended ? 12 : 8,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isAuthenticated
                    ? LexiconColors.buttercreamActive.withValues(alpha: 0.55)
                    : LexiconColors.sidebarSignInBorder,
              ),
            ),
            child: extended
                ? Row(
                    children: <Widget>[
                      Icon(
                        isDemoMode
                            ? Icons.auto_awesome_rounded
                            : isAuthenticated
                            ? Icons.verified_user_rounded
                            : Icons.person_outline_rounded,
                        size: 18,
                        color: fgColor,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          isDemoMode
                              ? 'Demo Mode'
                              : isAuthenticated
                              ? (userEmail ?? 'Signed In')
                              : 'Sign In',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LexiconTheme.sansStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: fgColor,
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        isDemoMode
                            ? Icons.auto_awesome_rounded
                            : isAuthenticated
                            ? Icons.verified_user_rounded
                            : Icons.person_outline_rounded,
                        size: 20,
                        color: fgColor,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isDemoMode
                            ? 'Demo'
                            : isAuthenticated
                            ? 'Account'
                            : 'Sign In',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LexiconTheme.sansStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: fgColor,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );

    if (!isDemoMode || !extended) {
      return accountPill;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        accountPill,
        const SizedBox(height: 6),
        TextButton.icon(
          key: const ValueKey<String>('shell_exit_demo_button'),
          onPressed: onExitDemo,
          style: TextButton.styleFrom(
            foregroundColor: LexiconColors.canvasParchment,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(Icons.logout_rounded, size: 15),
          label: Text(
            'Exit Demo',
            style: LexiconTheme.sansStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: LexiconColors.canvasParchment,
            ),
          ),
        ),
      ],
    );
  }
}

class _MobileAccountButton extends StatelessWidget {
  const _MobileAccountButton({
    required this.isAuthenticated,
    required this.isDemoMode,
    required this.onPressed,
  });

  final bool isAuthenticated;
  final bool isDemoMode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final activeTint = LexiconColors.buttercreamActive;
    return OutlinedButton.icon(
      key: const ValueKey<String>('shell_account_button'),
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 36),
        backgroundColor: isAuthenticated
            ? activeTint.withValues(alpha: 0.16)
            : LexiconColors.sidebarSignInFill,
        side: BorderSide(
          color: isAuthenticated
              ? activeTint.withValues(alpha: 0.55)
              : LexiconColors.sidebarSignInBorder,
        ),
      ),
      icon: Icon(
        isDemoMode
            ? Icons.auto_awesome_rounded
            : isAuthenticated
            ? Icons.verified_user_rounded
            : Icons.person_outline_rounded,
        size: 16,
        color: isAuthenticated ? activeTint : palette.sidebarTitle,
      ),
      label: Text(
        isDemoMode
            ? 'Demo'
            : isAuthenticated
            ? 'Account'
            : 'Sign In',
        style: LexiconTheme.sansStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: isAuthenticated ? activeTint : palette.sidebarTitle,
        ),
      ),
    );
  }
}
