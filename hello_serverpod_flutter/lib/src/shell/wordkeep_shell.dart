import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../core/pronunciation_player.dart';
import '../data/vocabulary_repository.dart';
import '../screens/collection_screen.dart';
import '../screens/discover_screen.dart';
import '../screens/explore_screen.dart';
import '../screens/game_lab_screen.dart';
import '../theme/lexicon_theme.dart';
import '../widgets/auth_sheet.dart';

/// Top-level sections in the Wordkeep navigation shell.
enum WordkeepSection {
  explore,
  collection,
  discover,
  gameLab,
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
    this.forceDisableAnimations,
  });

  final VocabularyRepository repository;
  final PronunciationPlayer pronunciationPlayer;
  final bool? forceDisableAnimations;

  @override
  State<WordkeepShell> createState() => _WordkeepShellState();
}

class _WordkeepShellState extends State<WordkeepShell> {
  WordkeepSection _activeSection = WordkeepSection.explore;
  String? _pendingExploreWord;
  bool _pendingRecordHistory = true;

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

            final bodyContent = AnimatedSwitcher(
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _buildActiveSection(),
            );

            if (isDesktop) {
              return Material(
                color: LexiconColors.canvasParchment,
                child: SafeArea(
                  child: Row(
                    children: <Widget>[
                      _DesktopNavRail(
                        activeSection: _activeSection,
                        extended: isWideDesktop,
                        isAuthenticated: widget.repository.isAuthenticated,
                        userEmail: widget.repository.currentUserEmail,
                        onSelectSection: (section) =>
                            setState(() => _activeSection = section),
                        onAccountTap: _openAccountDialog,
                      ),
                      Expanded(
                        child: Scaffold(
                          body: bodyContent,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Scaffold(
              appBar: AppBar(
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
                      onPressed: _openAccountDialog,
                    ),
                  ),
                ],
              ),
              body: bodyContent,
              bottomNavigationBar: Container(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: LexiconColors.hairlineRule),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: _activeSection.index,
                  onDestinationSelected: (index) => setState(
                    () => _activeSection = WordkeepSection.values[index],
                  ),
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
                      label: 'Game Lab',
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
    };
  }
}

class _DesktopNavRail extends StatelessWidget {
  const _DesktopNavRail({
    required this.activeSection,
    required this.extended,
    required this.isAuthenticated,
    required this.userEmail,
    required this.onSelectSection,
    required this.onAccountTap,
  });

  final WordkeepSection activeSection;
  final bool extended;
  final bool isAuthenticated;
  final String? userEmail;
  final ValueChanged<WordkeepSection> onSelectSection;
  final VoidCallback onAccountTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: extended ? 256 : 88,
      decoration: const BoxDecoration(
        color: LexiconColors.paperElevated,
        border: Border(
          right: BorderSide(color: LexiconColors.hairlineRule),
        ),
      ),
      child: Column(
        children: <Widget>[
          Expanded(
            child: NavigationRail(
              extended: extended,
              minWidth: 86,
              minExtendedWidth: 252,
              backgroundColor: LexiconColors.paperElevated,
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              selectedIndex: activeSection.index,
              onDestinationSelected: (index) =>
                  onSelectSection(WordkeepSection.values[index]),
              leading: Padding(
                padding: EdgeInsets.fromLTRB(
                  extended ? 16 : 8,
                  18,
                  extended ? 16 : 8,
                  20,
                ),
                child: extended
                    ? Row(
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
                                    ),
                                  ),
                                ),
                                Text(
                                  'Lexicon Atelier',
                                  overflow: TextOverflow.ellipsis,
                                  style: LexiconTheme.monoStyle(
                                    fontSize: 10,
                                    color: LexiconColors.slateInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Column(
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
              ],
            ),
          ),
          const Divider(color: LexiconColors.hairlineRule, height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _RailAccountPill(
              extended: extended,
              isAuthenticated: isAuthenticated,
              userEmail: userEmail,
              onTap: onAccountTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMonogramBadge extends StatelessWidget {
  const _BrandMonogramBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: LexiconColors.terracotta,
        borderRadius: BorderRadius.circular(10),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: LexiconColors.terracotta.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        appMonogram,
        style: LexiconTheme.serifStyle(
          fontSize: size * 0.56,
          fontWeight: FontWeight.w700,
          color: LexiconColors.paperElevated,
        ),
      ),
    );
  }
}

class _RailAccountPill extends StatelessWidget {
  const _RailAccountPill({
    required this.extended,
    required this.isAuthenticated,
    required this.userEmail,
    required this.onTap,
  });

  final bool extended;
  final bool isAuthenticated;
  final String? userEmail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isAuthenticated
        ? LexiconColors.emeraldSage.withValues(alpha: 0.12)
        : LexiconColors.warmSand;
    final fgColor = isAuthenticated
        ? LexiconColors.emeraldSage
        : LexiconColors.obsidianInk;

    return Tooltip(
      message: isAuthenticated
          ? (userEmail ?? 'Signed in — manage account')
          : 'Sign in or create an account',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey<String>('shell_account_button'),
          borderRadius: BorderRadius.circular(12),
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
                    ? LexiconColors.emeraldSage.withValues(alpha: 0.35)
                    : LexiconColors.hairlineRule,
              ),
            ),
            child: extended
                ? Row(
                    children: <Widget>[
                      Icon(
                        isAuthenticated
                            ? Icons.verified_user_rounded
                            : Icons.person_outline_rounded,
                        size: 18,
                        color: fgColor,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          isAuthenticated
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
                        isAuthenticated
                            ? Icons.verified_user_rounded
                            : Icons.person_outline_rounded,
                        size: 20,
                        color: fgColor,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isAuthenticated ? 'Account' : 'Sign In',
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
  }
}

class _MobileAccountButton extends StatelessWidget {
  const _MobileAccountButton({
    required this.isAuthenticated,
    required this.onPressed,
  });

  final bool isAuthenticated;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      key: const ValueKey<String>('shell_account_button'),
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 36),
        backgroundColor: isAuthenticated
            ? LexiconColors.emeraldSage.withValues(alpha: 0.1)
            : LexiconColors.paperElevated,
        side: BorderSide(
          color: isAuthenticated
              ? LexiconColors.emeraldSage.withValues(alpha: 0.35)
              : LexiconColors.hairlineRule,
        ),
      ),
      icon: Icon(
        isAuthenticated
            ? Icons.verified_user_rounded
            : Icons.person_outline_rounded,
        size: 16,
        color: isAuthenticated
            ? LexiconColors.emeraldSage
            : LexiconColors.obsidianInk,
      ),
      label: Text(
        isAuthenticated ? 'Account' : 'Sign In',
        style: LexiconTheme.sansStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: isAuthenticated
              ? LexiconColors.emeraldSage
              : LexiconColors.obsidianInk,
        ),
      ),
    );
  }
}
