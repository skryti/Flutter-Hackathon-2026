import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../theme/lexicon_theme.dart';
import '../theme/lexicon_theme_controller.dart';

/// Cinematic interactive 3D "Lexicon Prism & Word Atlas" hero stage.
///
/// Renders a desktop/tablet split stage (`width >= 720`) with a pure-Flutter
/// `CustomPainter` + `Matrix4` 3D wireframe polyhedral prism, glowing meridian
/// rings, and orbiting lexical specimen badges driven by pointer tracking,
/// continuous orbital animation, and [scrollOffset] parallax. On narrow viewports
/// (`width < 720`), smoothly switches to a compact 2.5D layered motion fallback.
class LexiconHero extends StatefulWidget {
  const LexiconHero({
    super.key,
    required this.searchController,
    required this.searchFocusNode,
    required this.onSearchSubmit,
    required this.onChipTap,
    this.recentWords = const <String>[],
    this.isLoading = false,
    this.scrollOffset,
    this.forceDisableAnimations,
    this.wordOfTheDayLabel,
    this.onWordOfTheDayTap,
    this.themeController,
  });

  /// Controller shared with the Explore search field.
  final TextEditingController searchController;

  /// Focus node shared with the Explore search field.
  final FocusNode searchFocusNode;

  /// Invoked when the user submits a search query.
  final ValueChanged<String> onSearchSubmit;

  /// Invoked when the user taps a recent or curated quick-search chip.
  final ValueChanged<String> onChipTap;

  /// Recent words shown as quick-search chips; falls back to curated starters
  /// when empty.
  final List<String> recentWords;

  /// Displays subtle loading feedback on the search submit button when `true`.
  final bool isLoading;

  /// Optional scroll offset listenable driving subtle 3D parallax.
  final ValueListenable<double>? scrollOffset;

  /// Optional override for deterministic reduced-motion widget tests.
  final bool? forceDisableAnimations;

  /// Optional Word-of-the-Day badge label displayed in the hero masthead.
  final String? wordOfTheDayLabel;

  /// Invoked when the user taps the Word-of-the-Day badge.
  final VoidCallback? onWordOfTheDayTap;

  /// Optional global Color / B&W theme switch controller.
  final LexiconThemeController? themeController;

  static const List<String> _curatedStarterChips = <String>[
    'serendipity',
    'eloquent',
    'ephemeral',
    'lucid',
    'resilient',
  ];

  @override
  State<LexiconHero> createState() => _LexiconHeroState();
}

class _LexiconHeroState extends State<LexiconHero>
    with TickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final AnimationController _tiltResetController;

  Offset _targetTilt = Offset.zero;
  Offset _currentTilt = Offset.zero;
  Offset _resetStartTilt = Offset.zero;
  double _scrollValue = 0.0;
  bool _animationsDisabled = false;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    );
    _tiltResetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..addListener(_handleTiltLerp);

    _attachScrollListener(widget.scrollOffset);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimationState();
  }

  @override
  void didUpdateWidget(covariant LexiconHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollOffset != widget.scrollOffset) {
      _detachScrollListener(oldWidget.scrollOffset);
      _attachScrollListener(widget.scrollOffset);
    }
    if (oldWidget.forceDisableAnimations != widget.forceDisableAnimations) {
      _syncAnimationState();
    }
  }

  void _attachScrollListener(ValueListenable<double>? listenable) {
    if (listenable == null) return;
    _scrollValue = listenable.value;
    listenable.addListener(_onScrollChanged);
  }

  void _detachScrollListener(ValueListenable<double>? listenable) {
    listenable?.removeListener(_onScrollChanged);
  }

  void _onScrollChanged() {
    final next = widget.scrollOffset?.value ?? 0.0;
    if ((next - _scrollValue).abs() < 0.5) return;
    setState(() {
      _scrollValue = next;
    });
  }

  void _syncAnimationState() {
    final mediaDisabled = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final disabled = (widget.forceDisableAnimations ?? false) || mediaDisabled;
    _animationsDisabled = disabled;

    if (disabled) {
      _ambientController.stop();
      _tiltResetController.stop();
      _currentTilt = Offset.zero;
      _targetTilt = Offset.zero;
    } else if (!_ambientController.isAnimating) {
      _ambientController.repeat();
    }
  }

  void _handleTiltLerp() {
    final t = Curves.easeOutCubic.transform(_tiltResetController.value);
    setState(() {
      _currentTilt =
          Offset.lerp(_resetStartTilt, _targetTilt, t) ?? _targetTilt;
    });
  }

  void _updatePointerTilt(Offset localPosition, Size size) {
    if (_animationsDisabled || size.width <= 0 || size.height <= 0) return;
    final nx = ((localPosition.dx / size.width) - 0.5) * 2.0;
    final ny = ((localPosition.dy / size.height) - 0.5) * 2.0;
    final clamped = Offset(
      nx.clamp(-1.0, 1.0),
      ny.clamp(-1.0, 1.0),
    );
    setState(() {
      _targetTilt = clamped;
      _currentTilt = Offset.lerp(_currentTilt, clamped, 0.35) ?? clamped;
    });
  }

  void _resetPointerTilt() {
    if (_animationsDisabled) {
      if (_currentTilt != Offset.zero) {
        setState(() {
          _currentTilt = Offset.zero;
          _targetTilt = Offset.zero;
        });
      }
      return;
    }
    _resetStartTilt = _currentTilt;
    _targetTilt = Offset.zero;
    _tiltResetController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _detachScrollListener(widget.scrollOffset);
    _ambientController.dispose();
    _tiltResetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final chips = widget.recentWords.isNotEmpty
        ? widget.recentWords.take(6).toList(growable: false)
        : LexiconHero._curatedStarterChips;
    final isRecent = widget.recentWords.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= kHeroDesktopBreakpoint;
        final isLargeDesktop = constraints.maxWidth >= 1100;
        final parallaxProgress = (_scrollValue / 280.0).clamp(0.0, 1.0);

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(isDesktop ? 24 : 20),
            border: Border.all(color: palette.border),
            color: palette.surface,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: palette.isMonochrome ? 0.36 : 0.05,
                ),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(isDesktop ? 24 : 20),
            child: isDesktop
                ? _buildDesktopStage(
                    context,
                    chips: chips,
                    isRecent: isRecent,
                    isLargeDesktop: isLargeDesktop,
                    parallaxProgress: parallaxProgress,
                  )
                : _buildMobileStage(
                    context,
                    chips: chips,
                    isRecent: isRecent,
                    parallaxProgress: parallaxProgress,
                  ),
          ),
        );
      },
    );
  }

  Widget _buildDesktopStage(
    BuildContext context, {
    required List<String> chips,
    required bool isRecent,
    required bool isLargeDesktop,
    required double parallaxProgress,
  }) {
    final theme = Theme.of(context);
    final palette = context.palette;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isLargeDesktop ? 36 : 28,
        isLargeDesktop ? 34 : 26,
        isLargeDesktop ? 32 : 24,
        isLargeDesktop ? 34 : 26,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _HeroMastheadRow(
                  wordOfTheDayLabel: widget.wordOfTheDayLabel,
                  onWordOfTheDayTap: widget.onWordOfTheDayTap,
                  themeController: widget.themeController,
                ),
                const SizedBox(height: 16),
                Text(
                  'Every word carries\na world of nuance.',
                  style: LexiconTheme.serifStyle(
                    fontSize: isLargeDesktop ? 52 : 40,
                    fontWeight: FontWeight.w700,
                    height: 1.06,
                    letterSpacing: -1.1,
                    color: palette.headingInk,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Search any English word for verified meanings, IPA & audio '
                  'pronunciation, concise Hindi nuance, and memorable context.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: palette.bodyInk,
                    fontSize: isLargeDesktop ? 16 : 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                _HeroSearchBar(
                  controller: widget.searchController,
                  focusNode: widget.searchFocusNode,
                  isLoading: widget.isLoading,
                  compact: false,
                  onSubmit: widget.onSearchSubmit,
                ),
                const SizedBox(height: 16),
                _HeroQuickChips(
                  chips: chips,
                  isRecent: isRecent,
                  onChipTap: widget.onChipTap,
                ),
              ],
            ),
          ),
          SizedBox(width: isLargeDesktop ? 36 : 24),
          Expanded(
            flex: 5,
            child: _InteractivePrismStage(
              ambientAnimation: _ambientController,
              tilt: _currentTilt,
              parallaxProgress: parallaxProgress,
              animationsDisabled: _animationsDisabled,
              onPointerHoverOrMove: _updatePointerTilt,
              onPointerExit: _resetPointerTilt,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileStage(
    BuildContext context, {
    required List<String> chips,
    required bool isRecent,
    required double parallaxProgress,
  }) {
    final theme = Theme.of(context);
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _CompactMobileAtlasBanner(
          ambientAnimation: _ambientController,
          parallaxProgress: parallaxProgress,
          animationsDisabled: _animationsDisabled,
          wordOfTheDayLabel: widget.wordOfTheDayLabel,
          onWordOfTheDayTap: widget.onWordOfTheDayTap,
          themeController: widget.themeController,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Every word carries a world of nuance.',
                style: LexiconTheme.serifStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  height: 1.14,
                  letterSpacing: -0.5,
                  color: palette.headingInk,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Verified meanings, IPA audio, concise Hindi, and living examples.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.bodyInk,
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              _HeroSearchBar(
                controller: widget.searchController,
                focusNode: widget.searchFocusNode,
                isLoading: widget.isLoading,
                compact: true,
                onSubmit: widget.onSearchSubmit,
              ),
              const SizedBox(height: 14),
              _HeroQuickChips(
                chips: chips,
                isRecent: isRecent,
                onChipTap: widget.onChipTap,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroMastheadRow extends StatelessWidget {
  const _HeroMastheadRow({
    this.wordOfTheDayLabel,
    this.onWordOfTheDayTap,
    this.themeController,
  });

  final String? wordOfTheDayLabel;
  final VoidCallback? onWordOfTheDayTap;
  final LexiconThemeController? themeController;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: palette.sparkle,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  '${appName.toUpperCase()} · LEXICON ATELIER',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LexiconTheme.monoStyle(
                    fontSize: 10.0,
                    fontWeight: FontWeight.w600,
                    color: palette.headingInk,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (wordOfTheDayLabel != null && wordOfTheDayLabel!.trim().isNotEmpty)
          InkWell(
            borderRadius: BorderRadius.circular(100),
            onTap: onWordOfTheDayTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: palette.highlightBg,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: palette.highlightBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 13,
                    color: palette.sparkle,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'Daily: $wordOfTheDayLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LexiconTheme.monoStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: palette.highlightFg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (themeController != null)
          _ThemeModeTogglePill(controller: themeController!),
      ],
    );
  }
}

class _ThemeModeTogglePill extends StatelessWidget {
  const _ThemeModeTogglePill({required this.controller});

  final LexiconThemeController controller;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isMono = palette.isMonochrome;

    return Semantics(
      button: true,
      toggled: isMono,
      label: 'Switch between Light Mode and Dark Mode',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const ValueKey<String>('theme_mode_toggle_button'),
            borderRadius: BorderRadius.circular(100),
            onTap: controller.toggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isMono ? const Color(0xFFF6DC83) : palette.chipSurface,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: isMono ? const Color(0xFFF6DC83) : palette.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.contrast_rounded,
                    size: 14,
                    color: isMono
                        ? const Color(0xFF0C1838)
                        : LexiconColors.cobalt,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isMono ? 'Light Mode' : 'Dark Mode',
                    style: LexiconTheme.monoStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isMono
                          ? const Color(0xFF0C1838)
                          : palette.headingInk,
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

class _HeroSearchBar extends StatelessWidget {
  const _HeroSearchBar({
    required this.controller,
    required this.focusNode,
    required this.isLoading,
    required this.compact,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isLoading;
  final bool compact;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border, width: 1.25),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(
              alpha: palette.isMonochrome ? 0.25 : 0.04,
            ),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 5 : 6,
      ),
      child: Row(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(left: 6, right: 4),
            child: Icon(
              Icons.search_rounded,
              color: palette.mutedInk,
              size: 21,
            ),
          ),
          Expanded(
            child: TextField(
              key: const ValueKey<String>('explore_search_input'),
              controller: controller,
              focusNode: focusNode,
              textInputAction: TextInputAction.search,
              onSubmitted: onSubmit,
              style: LexiconTheme.sansStyle(
                fontSize: compact ? 15 : 16,
                fontWeight: FontWeight.w500,
                color: palette.headingInk,
              ),
              decoration: InputDecoration(
                hintText: 'Search a word (e.g., serendipity, candid)…',
                hintStyle: LexiconTheme.sansStyle(
                  fontSize: compact ? 14 : 15,
                  color: palette.placeholderInk,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 11,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'Clear search',
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  controller.clear();
                  focusNode.requestFocus();
                },
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: palette.mutedInk,
                ),
              );
            },
          ),
          const SizedBox(width: 4),
          FilledButton(
            key: const ValueKey<String>('explore_search_submit'),
            onPressed: isLoading ? null : () => onSubmit(controller.text),
            style: FilledButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 14 : 18,
                vertical: compact ? 11 : 13,
              ),
              minimumSize: const Size(44, 42),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            child: isLoading
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: palette.onAccent,
                    ),
                  )
                : Text(compact ? 'Go' : 'Explore'),
          ),
        ],
      ),
    );
  }
}

class _HeroQuickChips extends StatelessWidget {
  const _HeroQuickChips({
    required this.chips,
    required this.isRecent,
    required this.onChipTap,
  });

  final List<String> chips;
  final bool isRecent;
  final ValueChanged<String> onChipTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(
          isRecent ? 'Recent:' : 'Try:',
          style: LexiconTheme.monoStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: palette.mutedInk,
          ),
        ),
        for (final word in chips)
          ActionChip(
            label: Text(word),
            onPressed: () => onChipTap(word),
            backgroundColor: palette.chipSurface,
            side: BorderSide(color: palette.border),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            labelStyle: LexiconTheme.sansStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: palette.headingInk,
            ),
          ),
      ],
    );
  }
}

class _InteractivePrismStage extends StatelessWidget {
  const _InteractivePrismStage({
    required this.ambientAnimation,
    required this.tilt,
    required this.parallaxProgress,
    required this.animationsDisabled,
    required this.onPointerHoverOrMove,
    required this.onPointerExit,
  });

  final Animation<double> ambientAnimation;
  final Offset tilt;
  final double parallaxProgress;
  final bool animationsDisabled;
  final void Function(Offset localPosition, Size size) onPointerHoverOrMove;
  final VoidCallback onPointerExit;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stageHeight = (constraints.maxWidth * 0.56).clamp(
            280.0,
            310.0,
          );
          final stageSize = Size(constraints.maxWidth, stageHeight);
          final rotateY = tilt.dx * 0.22;
          final rotateX = -tilt.dy * 0.18 + (parallaxProgress * 0.08);

          return SizedBox(
            height: stageHeight,
            child: MouseRegion(
              onHover: (event) =>
                  onPointerHoverOrMove(event.localPosition, stageSize),
              onExit: (_) => onPointerExit(),
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerMove: (event) =>
                    onPointerHoverOrMove(event.localPosition, stageSize),
                child: AnimatedBuilder(
                  animation: ambientAnimation,
                  builder: (context, _) {
                    final phase = animationsDisabled
                        ? 0.18
                        : ambientAnimation.value;
                    final matrix = Matrix4.identity()
                      ..setEntry(3, 2, 0.0012)
                      ..rotateX(rotateX)
                      ..rotateY(rotateY);

                    return Transform(
                      alignment: Alignment.center,
                      transform: matrix,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: palette.border),
                          color: palette.diagramBg,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: CustomPaint(
                            size: stageSize,
                            painter: _LexiconPrismPainter(
                              phase: phase,
                              tilt: tilt,
                              parallaxProgress: parallaxProgress,
                              palette: palette,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CompactMobileAtlasBanner extends StatelessWidget {
  const _CompactMobileAtlasBanner({
    required this.ambientAnimation,
    required this.parallaxProgress,
    required this.animationsDisabled,
    this.wordOfTheDayLabel,
    this.onWordOfTheDayTap,
    this.themeController,
  });

  final Animation<double> ambientAnimation;
  final double parallaxProgress;
  final bool animationsDisabled;
  final String? wordOfTheDayLabel;
  final VoidCallback? onWordOfTheDayTap;
  final LexiconThemeController? themeController;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return RepaintBoundary(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 118),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: palette.border),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                palette.diagramBg,
                palette.surface,
              ],
            ),
          ),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: ambientAnimation,
                  builder: (context, _) {
                    final phase = animationsDisabled
                        ? 0.18
                        : ambientAnimation.value;
                    return CustomPaint(
                      painter: _CompactAtlasPainter(
                        phase: phase,
                        parallaxProgress: parallaxProgress,
                        palette: palette,
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _HeroMastheadRow(
                      wordOfTheDayLabel: wordOfTheDayLabel,
                      onWordOfTheDayTap: onWordOfTheDayTap,
                      themeController: themeController,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        _SpecimenPill(
                          text: 'serendipity',
                          accent: palette.isMonochrome
                              ? const Color(0xFFE35B49)
                              : LexiconColors.vermilion,
                        ),
                        _SpecimenPill(
                          text: 'सौभाग्य',
                          accent: palette.isMonochrome
                              ? const Color(0xFF7DA2FF)
                              : LexiconColors.cobalt,
                        ),
                        _SpecimenPill(
                          text: '/ˈluː.sɪd/',
                          accent: palette.isMonochrome
                              ? const Color(0xFFF6DC83)
                              : LexiconColors.vermilion,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpecimenPill extends StatelessWidget {
  const _SpecimenPill({
    required this.text,
    required this.accent,
  });

  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 5.5,
            height: 5.5,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LexiconTheme.monoStyle(
                fontSize: 10.5,
                color: palette.headingInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Vec3 {
  const _Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  _Vec3 rotate(double rx, double ry, double rz) {
    // Rotate around X
    final cosX = math.cos(rx);
    final sinX = math.sin(rx);
    final y1 = y * cosX - z * sinX;
    final z1 = y * sinX + z * cosX;

    // Rotate around Y
    final cosY = math.cos(ry);
    final sinY = math.sin(ry);
    final x2 = x * cosY + z1 * sinY;
    final z2 = -x * sinY + z1 * cosY;

    // Rotate around Z
    final cosZ = math.cos(rz);
    final sinZ = math.sin(rz);
    final x3 = x2 * cosZ - y1 * sinZ;
    final y3 = x2 * sinZ + y1 * cosZ;

    return _Vec3(x3, y3, z2);
  }

  Offset project(Offset center, double scale, double focalLength) {
    final perspective = focalLength / (focalLength - z * scale);
    return Offset(
      center.dx + x * scale * perspective,
      center.dy + y * scale * perspective,
    );
  }
}

class _ProjectedSpecimen {
  const _ProjectedSpecimen({
    required this.label,
    required this.accent,
    required this.pos,
    required this.depth,
    required this.offset2d,
  });

  final String label;
  final Color accent;
  final _Vec3 pos;
  final double depth;
  final Offset offset2d;
}

class _LexiconPrismPainter extends CustomPainter {
  const _LexiconPrismPainter({
    required this.phase,
    required this.tilt,
    required this.parallaxProgress,
    required this.palette,
  });

  final double phase;
  final Offset tilt;
  final double parallaxProgress;
  final LexiconPalette palette;

  static const List<_Vec3> _octahedronVertices = <_Vec3>[
    _Vec3(0, -1.18, 0), // 0 top
    _Vec3(0, 1.18, 0), // 1 bottom
    _Vec3(0.95, 0, 0), // 2 right
    _Vec3(-0.95, 0, 0), // 3 left
    _Vec3(0, 0, 0.95), // 4 front
    _Vec3(0, 0, -0.95), // 5 back
  ];

  static const List<(int, int)> _octahedronEdges = <(int, int)>[
    (0, 2),
    (0, 3),
    (0, 4),
    (0, 5),
    (1, 2),
    (1, 3),
    (1, 4),
    (1, 5),
    (2, 4),
    (4, 3),
    (3, 5),
    (5, 2),
  ];

  static const List<(int, int, int)> _octahedronFaces = <(int, int, int)>[
    (0, 4, 2),
    (0, 2, 5),
    (0, 5, 3),
    (0, 3, 4),
    (1, 2, 4),
    (1, 5, 2),
    (1, 3, 5),
    (1, 4, 3),
  ];

  static const List<_Vec3> _innerTetraVertices = <_Vec3>[
    _Vec3(0, -0.58, 0),
    _Vec3(0.52, 0.42, 0.30),
    _Vec3(-0.52, 0.42, 0.30),
    _Vec3(0, 0.42, -0.58),
  ];

  static const List<(int, int)> _innerTetraEdges = <(int, int)>[
    (0, 1),
    (0, 2),
    (0, 3),
    (1, 2),
    (2, 3),
    (3, 1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width * 0.5 + tilt.dx * 8,
      size.height * 0.5 - parallaxProgress * 18 + tilt.dy * 6,
    );
    final baseRadius = math.min(size.width, size.height) * 0.32;
    final focalLength = baseRadius * 4.4;
    final angle = phase * math.pi * 2.0;

    final rx = 0.36 + tilt.dy * 0.35 + parallaxProgress * 0.28;
    final ry = angle + tilt.dx * 0.45;
    final rz = 0.14 * math.sin(angle);

    // 1. Subtle editorial astrolabe rings & degree ticks.
    _paintAstrolabeGrid(canvas, size, center, baseRadius, angle);

    // 2. Back orbital specimens (behind the prism).
    final specimens = _computeSpecimens(
      center: center,
      baseRadius: baseRadius,
      focalLength: focalLength,
      angle: angle,
      rx: rx,
      ry: ry,
    );

    for (final s in specimens.where((item) => item.depth < 0)) {
      _paintSpecimenBadge(canvas, s);
    }

    // 3. Outer 3D octahedron faces (depth-sorted translucent parchment/terracotta sheen).
    final transformedOuter = _octahedronVertices
        .map((v) => v.rotate(rx, ry, rz))
        .toList(growable: false);
    final projectedOuter = transformedOuter
        .map((v) => v.project(center, baseRadius, focalLength))
        .toList(growable: false);

    final sortedFaces = _octahedronFaces.map((face) {
      final avgZ =
          (transformedOuter[face.$1].z +
              transformedOuter[face.$2].z +
              transformedOuter[face.$3].z) /
          3.0;
      return (face, avgZ);
    }).toList()..sort((a, b) => a.$2.compareTo(b.$2));

    for (final entry in sortedFaces) {
      final (i0, i1, i2) = entry.$1;
      final avgZ = entry.$2;
      if (avgZ < -0.1) continue;
      final path = Path()
        ..moveTo(projectedOuter[i0].dx, projectedOuter[i0].dy)
        ..lineTo(projectedOuter[i1].dx, projectedOuter[i1].dy)
        ..lineTo(projectedOuter[i2].dx, projectedOuter[i2].dy)
        ..close();

      final faceAlpha = (0.04 + (avgZ + 0.5) * 0.06).clamp(0.03, 0.14);
      final faceColor = palette.isMonochrome
          ? (i0 == 0
                ? const Color(0xFF7DA2FF).withValues(alpha: faceAlpha * 0.9)
                : const Color(0xFFF6DC83).withValues(alpha: faceAlpha * 0.7))
          : (i0 == 0
                ? LexiconColors.cobalt.withValues(alpha: faceAlpha * 0.8)
                : LexiconColors.buttercreamActive.withValues(alpha: faceAlpha));
      canvas.drawPath(path, Paint()..color = faceColor);
    }

    // 4. Inner counter-rotating tetrahedron core.
    final transformedInner = _innerTetraVertices
        .map((v) => v.rotate(-rx * 0.8, -ry * 1.35, rz))
        .toList(growable: false);
    final projectedInner = transformedInner
        .map((v) => v.project(center, baseRadius, focalLength))
        .toList(growable: false);

    final primaryWire = palette.isMonochrome
        ? const Color(0xFF7DA2FF)
        : LexiconColors.cobalt;
    final secondaryNode = palette.isMonochrome
        ? const Color(0xFFE35B49)
        : LexiconColors.vermilion;
    final tertiaryNode = palette.isMonochrome
        ? const Color(0xFFF6DC83)
        : LexiconColors.cobalt;

    for (final edge in _innerTetraEdges) {
      final avgZ =
          (transformedInner[edge.$1].z + transformedInner[edge.$2].z) / 2;
      final alpha = (0.28 + (avgZ + 0.6) * 0.35).clamp(0.22, 0.78);
      canvas.drawLine(
        projectedInner[edge.$1],
        projectedInner[edge.$2],
        Paint()
          ..color = primaryWire.withValues(alpha: alpha * 0.7)
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // 5. Outer 3D wireframe edges sorted back-to-front.
    final sortedEdges = _octahedronEdges.map((edge) {
      final avgZ =
          (transformedOuter[edge.$1].z + transformedOuter[edge.$2].z) / 2.0;
      return (edge, avgZ);
    }).toList()..sort((a, b) => a.$2.compareTo(b.$2));

    for (final entry in sortedEdges) {
      final (a, b) = entry.$1;
      final avgZ = entry.$2;
      final t = ((avgZ + 1.0) / 2.0).clamp(0.0, 1.0);
      final color = Color.lerp(
        primaryWire.withValues(alpha: 0.25),
        primaryWire.withValues(alpha: 0.88),
        t,
      )!;
      canvas.drawLine(
        projectedOuter[a],
        projectedOuter[b],
        Paint()
          ..color = color
          ..strokeWidth = 1.1 + t * 1.3
          ..strokeCap = StrokeCap.round,
      );
    }

    // 6. Luminous 3D vertex nodes.
    for (var i = 0; i < projectedOuter.length; i++) {
      final depth = transformedOuter[i].z;
      final t = ((depth + 1.0) / 2.0).clamp(0.0, 1.0);
      final nodeColor = i < 2
          ? secondaryNode
          : (i.isEven ? tertiaryNode : primaryWire);
      final radius = 2.6 + t * 2.2;
      canvas.drawCircle(
        projectedOuter[i],
        radius + 2.5,
        Paint()..color = nodeColor.withValues(alpha: 0.12 + t * 0.14),
      );
      canvas.drawCircle(
        projectedOuter[i],
        radius,
        Paint()..color = nodeColor.withValues(alpha: 0.45 + t * 0.55),
      );
    }

    // 7. Front orbital specimens (in front of the prism).
    for (final s in specimens.where((item) => item.depth >= 0)) {
      _paintSpecimenBadge(canvas, s);
    }
  }

  void _paintAstrolabeGrid(
    Canvas canvas,
    Size size,
    Offset center,
    double baseRadius,
    double angle,
  ) {
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = palette.diagramRing;

    canvas.drawCircle(center, baseRadius * 1.15, ringPaint);
    canvas.drawCircle(
      center,
      baseRadius * 1.48,
      ringPaint..color = palette.diagramRing,
    );

    // Tilted elliptical meridian track.
    final orbitColor = palette.isMonochrome
        ? const Color(0xFF7DA2FF).withValues(alpha: 0.28)
        : LexiconColors.cobalt.withValues(alpha: 0.24);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.32 + tilt.dx * 0.08);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: baseRadius * 2.95,
        height: baseRadius * 1.25,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = orbitColor,
    );
    canvas.restore();

    // Subtle astrolabe degree ticks around outer circle.
    final tickPaint = Paint()
      ..strokeWidth = 1.0
      ..color = palette.mutedInk.withValues(alpha: 0.28);
    final outerR = baseRadius * 1.48;
    for (var i = 0; i < 24; i++) {
      final theta = (i / 24.0) * math.pi * 2 + angle * 0.15;
      final tickLen = i % 6 == 0 ? 7.0 : 3.5;
      final p1 = Offset(
        center.dx + math.cos(theta) * outerR,
        center.dy + math.sin(theta) * outerR,
      );
      final p2 = Offset(
        center.dx + math.cos(theta) * (outerR - tickLen),
        center.dy + math.sin(theta) * (outerR - tickLen),
      );
      canvas.drawLine(p1, p2, tickPaint);
    }
  }

  List<_ProjectedSpecimen> _computeSpecimens({
    required Offset center,
    required double baseRadius,
    required double focalLength,
    required double angle,
    required double rx,
    required double ry,
  }) {
    final cA = palette.isMonochrome
        ? const Color(0xFFE35B49)
        : LexiconColors.vermilion;
    final cB = palette.isMonochrome
        ? const Color(0xFFF6DC83)
        : LexiconColors.cobalt;
    final items = <(String, Color, double, double)>[
      ('serendipity', cA, 0.0, 0.35),
      ('सौभाग्य', cB, 1.35, -0.25),
      ('/ˈluː.sɪd/', cA, 2.55, 0.18),
      ('eloquent', cB, 3.85, -0.32),
      ('ephemeral', cA, 5.10, 0.12),
    ];

    final projected = <_ProjectedSpecimen>[];
    for (final item in items) {
      final orbitTheta = item.$3 + angle * 0.65;
      final raw = _Vec3(
        math.cos(orbitTheta) * 1.38,
        item.$4 + math.sin(orbitTheta * 1.3) * 0.22,
        math.sin(orbitTheta) * 1.15,
      );
      final rotated = raw.rotate(rx * 0.45, ry * 0.15, -0.18);
      final pos2d = rotated.project(center, baseRadius, focalLength);
      projected.add(
        _ProjectedSpecimen(
          label: item.$1,
          accent: item.$2,
          pos: rotated,
          depth: rotated.z,
          offset2d: pos2d,
        ),
      );
    }

    projected.sort((a, b) => a.depth.compareTo(b.depth));
    return projected;
  }

  void _paintSpecimenBadge(Canvas canvas, _ProjectedSpecimen specimen) {
    final depthT = ((specimen.depth + 1.4) / 2.8).clamp(0.0, 1.0);
    final opacity = (0.45 + depthT * 0.55).clamp(0.45, 1.0);

    final painter = TextPainter(
      text: TextSpan(
        text: specimen.label,
        style: TextStyle(
          fontSize: 10.5 + depthT * 1.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: palette.headingInk.withValues(alpha: opacity),
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    final badgeWidth = painter.width + 22;
    final badgeHeight = painter.height + 10;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: specimen.offset2d,
        width: badgeWidth,
        height: badgeHeight,
      ),
      const Radius.circular(100),
    );

    canvas.drawRRect(
      rect,
      Paint()..color = palette.surface.withValues(alpha: 0.90 * opacity),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = palette.border.withValues(alpha: opacity),
    );

    // Accent dot.
    canvas.drawCircle(
      Offset(rect.left + 9, specimen.offset2d.dy),
      2.6,
      Paint()..color = specimen.accent.withValues(alpha: opacity),
    );

    painter.paint(
      canvas,
      Offset(
        rect.left + 15,
        specimen.offset2d.dy - painter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _LexiconPrismPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.tilt != tilt ||
        oldDelegate.parallaxProgress != parallaxProgress ||
        oldDelegate.palette.isMonochrome != palette.isMonochrome;
  }
}

class _CompactAtlasPainter extends CustomPainter {
  const _CompactAtlasPainter({
    required this.phase,
    required this.parallaxProgress,
    required this.palette,
  });

  final double phase;
  final double parallaxProgress;
  final LexiconPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final focal = Offset(
      size.width * 0.86,
      size.height * 0.42 - parallaxProgress * 10,
    );
    final angle = phase * math.pi * 2.0;
    final wireColor = palette.isMonochrome
        ? const Color(0xFF7DA2FF)
        : LexiconColors.cobalt;

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(
      focal,
      54,
      ringPaint..color = palette.diagramRing,
    );
    canvas.drawCircle(
      focal,
      36,
      ringPaint..color = wireColor.withValues(alpha: 0.28),
    );

    // Miniature 2.5D diamond prism emblem on the right side of the banner.
    const r = 20.0;
    final dx = math.sin(angle) * 6.0;
    final top = Offset(focal.dx, focal.dy - r);
    final bottom = Offset(focal.dx, focal.dy + r);
    final left = Offset(focal.dx - r * 0.78, focal.dy);
    final right = Offset(focal.dx + r * 0.78, focal.dy);
    final ridge = Offset(focal.dx + dx, focal.dy + 3);

    final edgePaint = Paint()
      ..color = wireColor.withValues(alpha: 0.78)
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(top, left, edgePaint);
    canvas.drawLine(top, right, edgePaint);
    canvas.drawLine(bottom, left, edgePaint);
    canvas.drawLine(bottom, right, edgePaint);
    canvas.drawLine(left, right, edgePaint);
    canvas.drawLine(top, ridge, edgePaint);
    canvas.drawLine(bottom, ridge, edgePaint);
  }

  @override
  bool shouldRepaint(covariant _CompactAtlasPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.parallaxProgress != parallaxProgress ||
        oldDelegate.palette.isMonochrome != palette.isMonochrome;
  }
}
