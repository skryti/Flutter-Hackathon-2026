import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

import '../core/app_constants.dart';
import '../core/pronunciation_player.dart';
import '../theme/lexicon_theme.dart';

/// Asymmetric, editorial display of a complete [WordDetails] lexicon entry.
///
/// Designed to sit inside a parent scrollable surface (Explore or Discover)
/// with distinct visual bands:
/// 1. Masthead band (display word, POS, IPA, audio button, verification, save).
/// 2. Bilingual Insight & Editorial Marginalia split (Hindi + simple meaning
///    paired with left-accented Usage / Tone / Confused Words notes).
/// 3. Part-of-speech grouped numbered meanings with inline examples.
/// 4. Interactive color-coded lexical network (tap any chip to look it up).
/// 5. Contextual editorial examples.
class WordDetailView extends StatefulWidget {
  const WordDetailView({
    super.key,
    required this.details,
    required this.pronunciationPlayer,
    this.onToggleSave,
    this.isSaving = false,
    this.onLookupRelatedWord,
    this.headerTrailing,
  });

  final WordDetails details;
  final PronunciationPlayer pronunciationPlayer;
  final VoidCallback? onToggleSave;
  final bool isSaving;
  final ValueChanged<String>? onLookupRelatedWord;
  final Widget? headerTrailing;

  @override
  State<WordDetailView> createState() => _WordDetailViewState();
}

class _WordDetailViewState extends State<WordDetailView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _revealController;
  late final List<CurvedAnimation> _bandCurves;
  late final List<Animation<Offset>> _bandSlides;

  bool _animationsDisabled = false;
  bool _didStartInitialReveal = false;
  bool _isPlayingAudio = false;
  bool _audioUnavailable = false;
  Timer? _audioResetTimer;

  static const List<(double, double)> _bandIntervals = <(double, double)>[
    (0.00, 0.45),
    (0.12, 0.60),
    (0.24, 0.74),
    (0.36, 0.88),
    (0.48, 1.00),
  ];

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _bandCurves = <CurvedAnimation>[
      for (final (begin, end) in _bandIntervals)
        CurvedAnimation(
          parent: _revealController,
          curve: Interval(begin, end, curve: Curves.easeOutCubic),
        ),
    ];
    _bandSlides = <Animation<Offset>>[
      for (final curve in _bandCurves)
        Tween<Offset>(
          begin: const Offset(0, 0.035),
          end: Offset.zero,
        ).animate(curve),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _animationsDisabled = disabled;
    if (disabled) {
      _revealController.stop();
      _revealController.value = 1.0;
    } else if (!_didStartInitialReveal) {
      _didStartInitialReveal = true;
      _revealController.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(covariant WordDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wordChanged =
        oldWidget.details.entry.word != widget.details.entry.word;
    if (wordChanged ||
        oldWidget.details.entry.audioUrl != widget.details.entry.audioUrl) {
      _audioResetTimer?.cancel();
      _isPlayingAudio = false;
      _audioUnavailable = false;
    }
    if (wordChanged) {
      if (_animationsDisabled) {
        _revealController.stop();
        _revealController.value = 1.0;
      } else {
        _revealController.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _audioResetTimer?.cancel();
    for (final curve in _bandCurves) {
      curve.dispose();
    }
    _revealController.dispose();
    super.dispose();
  }

  Widget _wrapBand(int index, Widget child) {
    if (_animationsDisabled) {
      return child;
    }
    return FadeTransition(
      opacity: _bandCurves[index],
      child: SlideTransition(
        position: _bandSlides[index],
        child: child,
      ),
    );
  }

  Future<void> _handleAudioTap() async {
    final audioUrl = widget.details.entry.audioUrl?.trim() ?? '';
    final word = widget.details.entry.displayWord.trim();
    if (audioUrl.isEmpty && word.isEmpty) {
      setState(() {
        _isPlayingAudio = false;
        _audioUnavailable = true;
      });
      return;
    }

    if (_isPlayingAudio) {
      _audioResetTimer?.cancel();
      await widget.pronunciationPlayer.stop();
      if (!mounted) return;
      setState(() {
        _isPlayingAudio = false;
      });
      return;
    }

    setState(() {
      _isPlayingAudio = true;
      _audioUnavailable = false;
    });

    final started = await widget.pronunciationPlayer.play(
      audioUrl,
      word: word,
    );
    if (!mounted) return;

    if (!started) {
      _audioResetTimer?.cancel();
      setState(() {
        _isPlayingAudio = false;
        _audioUnavailable = true;
      });
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(
        SnackBar(
          backgroundColor: context.palette.isMonochrome
              ? context.palette.errorBg
              : LexiconColors.errorCrimson,
          content: Text(
            'Could not play pronunciation audio in this browser.',
            style: TextStyle(
              color: context.palette.isMonochrome
                  ? context.palette.errorFg
                  : Colors.white,
            ),
          ),
        ),
      );
      return;
    }

    _audioResetTimer?.cancel();
    _audioResetTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      setState(() {
        _isPlayingAudio = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final details = widget.details;
    final entry = details.entry;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= kHeroDesktopBreakpoint;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _wrapBand(
              0,
              _MastheadBand(
                details: details,
                isWide: isWide,
                isPlayingAudio: _isPlayingAudio,
                audioUnavailable: _audioUnavailable,
                isSaving: widget.isSaving,
                onAudioTap: _handleAudioTap,
                onToggleSave: widget.onToggleSave,
                headerTrailing: widget.headerTrailing,
              ),
            ),
            const SizedBox(height: 24),
            _wrapBand(
              1,
              _BilingualAndMarginaliaSplit(
                details: details,
                isWide: isWide,
              ),
            ),
            if (details.meanings.isNotEmpty) ...<Widget>[
              const SizedBox(height: 28),
              _wrapBand(
                2,
                _MeaningsSection(
                  meanings: details.meanings,
                  isWide: isWide,
                ),
              ),
            ],
            if (_hasAnyRelations(details)) ...<Widget>[
              const SizedBox(height: 28),
              _wrapBand(
                3,
                _LexicalNetworkSection(
                  details: details,
                  onLookupRelatedWord: widget.onLookupRelatedWord,
                ),
              ),
            ],
            if (details.examples.isNotEmpty) ...<Widget>[
              const SizedBox(height: 28),
              _wrapBand(
                4,
                _ContextualExamplesSection(
                  examples: details.examples,
                  displayWord: entry.displayWord,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  bool _hasAnyRelations(WordDetails details) {
    return details.synonyms.isNotEmpty ||
        details.antonyms.isNotEmpty ||
        details.easierAlternatives.isNotEmpty ||
        details.relatedWords.isNotEmpty;
  }
}

class _MastheadBand extends StatelessWidget {
  const _MastheadBand({
    required this.details,
    required this.isWide,
    required this.isPlayingAudio,
    required this.audioUnavailable,
    required this.isSaving,
    required this.onAudioTap,
    this.onToggleSave,
    this.headerTrailing,
  });

  final WordDetails details;
  final bool isWide;
  final bool isPlayingAudio;
  final bool audioUnavailable;
  final bool isSaving;
  final VoidCallback onAudioTap;
  final VoidCallback? onToggleSave;
  final Widget? headerTrailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final entry = details.entry;
    final canListen =
        (entry.audioUrl != null && entry.audioUrl!.trim().isNotEmpty) ||
        entry.displayWord.trim().isNotEmpty;
    final isVerified = entry.verificationStatus == 'dictionary_and_ai';

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(
              alpha: palette.isMonochrome ? 0.32 : 0.035,
            ),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              height: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: palette.isMonochrome
                      ? const <Color>[
                          Color(0xFF7DA2FF),
                          Color(0xFFF6DC83),
                          Color(0xFFE35B49),
                        ]
                      : const <Color>[
                          LexiconColors.cobalt,
                          LexiconColors.buttercreamActive,
                          LexiconColors.vermilion,
                        ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isWide ? 28 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      _PosPill(pos: entry.primaryPos),
                      _VerificationBadge(isVerified: isVerified),
                      if (details.cacheHit)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: palette.chipSurface,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: palette.border),
                          ),
                          child: Text(
                            'ARCHIVE HIT',
                            style: LexiconTheme.monoStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: palette.mutedInk,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          entry.displayWord,
                          style: LexiconTheme.serifStyle(
                            fontSize: isWide ? 44 : 34,
                            fontWeight: FontWeight.w600,
                            height: 1.06,
                            letterSpacing: -0.9,
                            color: palette.headingInk,
                          ),
                        ),
                      ),
                      if (isWide) ...<Widget>[
                        const SizedBox(width: 16),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (headerTrailing != null) ...<Widget>[
                              headerTrailing!,
                              const SizedBox(width: 10),
                            ],
                            if (onToggleSave != null)
                              _AnimatedBookmarkButton(
                                wordKey: entry.word,
                                isSaved: details.isSaved,
                                isSaving: isSaving,
                                onPressed: onToggleSave!,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      if (entry.ipa != null && entry.ipa!.trim().isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: palette.chipSurface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: palette.border),
                          ),
                          child: Text(
                            entry.ipa!.trim(),
                            style: LexiconTheme.monoStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: palette.headingInk,
                            ),
                          ),
                        ),
                      _PronunciationButton(
                        canPlay: canListen,
                        isPlaying: isPlayingAudio,
                        isUnavailable: audioUnavailable || !canListen,
                        onTap: onAudioTap,
                      ),
                      if (!isWide && onToggleSave != null)
                        _AnimatedBookmarkButton(
                          wordKey: entry.word,
                          isSaved: details.isSaved,
                          isSaving: isSaving,
                          onPressed: onToggleSave!,
                        ),
                      if (!isWide && headerTrailing != null) headerTrailing!,
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PosPill extends StatelessWidget {
  const _PosPill({required this.pos});

  final String pos;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: palette.chipSurface,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        pos.trim().toUpperCase(),
        style: LexiconTheme.monoStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: palette.isMonochrome
              ? palette.headingInk
              : LexiconColors.cobalt,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}

class _VerificationBadge extends StatelessWidget {
  const _VerificationBadge({required this.isVerified});

  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bgColor = isVerified ? palette.successBg : palette.highlightBg;
    final borderColor = isVerified
        ? palette.successFg.withValues(alpha: 0.35)
        : palette.highlightBorder;
    final textColor = isVerified ? palette.successFg : palette.highlightFg;
    final iconColor = isVerified ? palette.successFg : palette.sparkle;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            isVerified ? Icons.verified_rounded : Icons.auto_awesome_rounded,
            size: 14,
            color: iconColor,
          ),
          const SizedBox(width: 6),
          Text(
            isVerified ? 'Verified Dictionary + AI' : 'AI Enriched',
            style: LexiconTheme.monoStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _PronunciationButton extends StatelessWidget {
  const _PronunciationButton({
    required this.canPlay,
    required this.isPlaying,
    required this.isUnavailable,
    required this.onTap,
  });

  final bool canPlay;
  final bool isPlaying;
  final bool isUnavailable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final effectiveUnavailable = !canPlay || isUnavailable;
    final label = isPlaying
        ? 'Playing…'
        : effectiveUnavailable
        ? 'Audio unavailable'
        : 'Listen';

    final accentColor = palette.isMonochrome
        ? palette.headingInk
        : LexiconColors.cobalt;
    final bgColor = isPlaying
        ? palette.audioActiveBg
        : effectiveUnavailable
        ? palette.canvas
        : palette.chipSurface;
    final borderColor = isPlaying ? accentColor : palette.border;
    final fgColor = isPlaying
        ? accentColor
        : effectiveUnavailable
        ? palette.mutedInk
        : accentColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey<String>('word_detail_audio_button'),
        borderRadius: BorderRadius.circular(100),
        onTap: canPlay ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                isPlaying
                    ? Icons.graphic_eq_rounded
                    : effectiveUnavailable
                    ? Icons.volume_off_rounded
                    : Icons.volume_up_rounded,
                size: 18,
                color: fgColor,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: LexiconTheme.sansStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: fgColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedBookmarkButton extends StatefulWidget {
  const _AnimatedBookmarkButton({
    required this.wordKey,
    required this.isSaved,
    required this.isSaving,
    required this.onPressed,
  });

  final String wordKey;
  final bool isSaved;
  final bool isSaving;
  final VoidCallback onPressed;

  @override
  State<_AnimatedBookmarkButton> createState() =>
      _AnimatedBookmarkButtonState();
}

class _AnimatedBookmarkButtonState extends State<_AnimatedBookmarkButton>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _entranceScale;
  late final Animation<double> _entranceOpacity;

  late final AnimationController _hopController;
  late final Animation<double> _hopOffsetY;
  late final Animation<double> _hopScale;

  late final AnimationController _sheenController;

  late final AnimationController _toggleBounceController;
  late final Animation<double> _toggleScale;

  late final AnimationController _burstController;

  Timer? _hopTimer;
  bool _hovered = false;
  bool _pressed = false;
  bool _animationsDisabled = false;
  bool _didStartInitial = false;

  @override
  void initState() {
    super.initState();

    // Entrance pop: 0.90 -> 1.06 -> 1.0 (~400ms)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _entranceScale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.90, end: 1.06).chain(
          CurveTween(curve: Curves.easeOutCubic),
        ),
        weight: 60,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.06, end: 1.0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 40,
      ),
    ]).animate(_entranceController);
    _entranceOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );

    // Periodic gentle jump/hop while unsaved (~550ms every ~3.5s).
    _hopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _hopOffsetY = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: -4.0).chain(
          CurveTween(curve: Curves.easeOutBack),
        ),
        weight: 45,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: -4.0, end: 0.0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 55,
      ),
    ]).animate(_hopController);
    _hopScale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 1.045).chain(
          CurveTween(curve: Curves.easeOutBack),
        ),
        weight: 45,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.045, end: 1.0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 55,
      ),
    ]).animate(_hopController);

    // Soft diagonal sheen sweep triggered alongside each hop.
    _sheenController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // On-click save/unsave bounce: 1.0 -> 1.12 -> 1.0
    _toggleBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _toggleScale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 1.12).chain(
          CurveTween(curve: Curves.easeOutCubic),
        ),
        weight: 42,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.12, end: 1.0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 58,
      ),
    ]).animate(_toggleBounceController);

    // Lightweight 8-dot sparkle burst overlay on save (~500ms).
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  void _syncPeriodicHop() {
    _hopTimer?.cancel();
    _hopTimer = null;
    if (_animationsDisabled || widget.isSaved) return;
    _hopTimer = Timer.periodic(const Duration(milliseconds: 3500), (_) {
      if (!mounted || _animationsDisabled || widget.isSaved) return;
      _hopController.forward(from: 0.0);
      _sheenController.forward(from: 0.0);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _animationsDisabled = disabled;
    if (disabled) {
      _hopTimer?.cancel();
      _hopTimer = null;
      _entranceController.value = 1.0;
      _hopController.stop();
      _hopController.value = 0.0;
      _sheenController.stop();
      _sheenController.value = 0.0;
      _toggleBounceController.value = 0.0;
      _burstController.value = 0.0;
    } else if (!_didStartInitial) {
      _didStartInitial = true;
      _playEntrance();
    }
  }

  @override
  void didUpdateWidget(covariant _AnimatedBookmarkButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.wordKey != widget.wordKey) {
      if (!_animationsDisabled) {
        _playEntrance();
      } else {
        _entranceController.value = 1.0;
      }
    } else if (oldWidget.isSaved != widget.isSaved) {
      if (widget.isSaved) {
        _hopTimer?.cancel();
        _hopTimer = null;
        _hopController.stop();
        _hopController.value = 0.0;
        _sheenController.stop();
        _sheenController.value = 0.0;
        if (!_animationsDisabled) {
          _burstController.forward(from: 0.0);
        }
      } else {
        _syncPeriodicHop();
      }
      if (!_animationsDisabled) {
        _toggleBounceController.forward(from: 0.0);
      }
    }
  }

  void _playEntrance() {
    _entranceController.forward(from: 0.0);
    if (!widget.isSaved) {
      _sheenController.forward(from: 0.0);
      _syncPeriodicHop();
    } else {
      _hopTimer?.cancel();
      _hopTimer = null;
    }
  }

  @override
  void dispose() {
    _hopTimer?.cancel();
    _entranceController.dispose();
    _hopController.dispose();
    _sheenController.dispose();
    _toggleBounceController.dispose();
    _burstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = palette.isMonochrome;
    final isSaved = widget.isSaved;

    final bgColor = isSaved
        ? palette.successBg
        : const Color(0xFFF6DC83);
    final borderColor = isSaved
        ? palette.successFg
        : (isDark ? const Color(0xFFFFE58F) : LexiconColors.cobalt);
    final fgColor = isSaved
        ? palette.successFg
        : (isDark ? const Color(0xFF0C1838) : LexiconColors.cobalt);

    final interactionScale = _pressed
        ? 0.96
        : _hovered
        ? 1.04
        : 1.0;
    final hoverOffsetY = (_hovered && !_pressed && !_animationsDisabled)
        ? -2.0
        : 0.0;

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        _entranceController,
        _hopController,
        _sheenController,
        _toggleBounceController,
        _burstController,
      ]),
      builder: (context, _) {
        final combinedScale =
            (_animationsDisabled ? 1.0 : _entranceScale.value) *
            (_animationsDisabled || isSaved ? 1.0 : _hopScale.value) *
            (_animationsDisabled ? 1.0 : _toggleScale.value) *
            interactionScale;
        final combinedOffsetY =
            (_animationsDisabled || isSaved ? 0.0 : _hopOffsetY.value) +
            hoverOffsetY;
        final opacity = _animationsDisabled ? 1.0 : _entranceOpacity.value;
        final sheenT = _sheenController.isAnimating
            ? _sheenController.value
            : -1.0;
        final burstT = _burstController.isAnimating
            ? _burstController.value
            : 0.0;

        final buttonCore = Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, combinedOffsetY),
            child: Transform.scale(
              scale: combinedScale,
              child: MouseRegion(
                cursor: widget.isSaving
                    ? SystemMouseCursors.basic
                    : SystemMouseCursors.click,
                onEnter: (_) => setState(() => _hovered = true),
                onExit: (_) => setState(() => _hovered = false),
                child: GestureDetector(
                  onTapDown: (_) => setState(() => _pressed = true),
                  onTapUp: (_) => setState(() => _pressed = false),
                  onTapCancel: () => setState(() => _pressed = false),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: const ValueKey<String>('word_detail_save_button'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: widget.isSaving ? null : widget.onPressed,
                      child: AnimatedContainer(
                        duration: _animationsDisabled
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        constraints: const BoxConstraints(minHeight: 48),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: borderColor,
                            width: isSaved ? 1.5 : 2.0,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: isSaved
                                  ? palette.successFg.withValues(
                                      alpha: _hovered ? 0.24 : 0.14,
                                    )
                                  : isDark
                                  ? const Color(0xFFFFE58F).withValues(
                                      alpha: _hovered ? 0.42 : 0.24,
                                    )
                                  : const Color(0xFFF6DC83).withValues(
                                      alpha: _hovered ? 0.65 : 0.42,
                                    ),
                              blurRadius: _hovered ? 18 : 12,
                              offset: Offset(0, _hovered ? 6 : 4),
                            ),
                            if (!isSaved && !isDark)
                              BoxShadow(
                                color: LexiconColors.cobalt.withValues(
                                  alpha: _hovered ? 0.22 : 0.12,
                                ),
                                blurRadius: _hovered ? 14 : 8,
                                offset: Offset(0, _hovered ? 5 : 3),
                              ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 12,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    if (widget.isSaving)
                                      SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: fgColor,
                                        ),
                                      )
                                    else
                                      AnimatedRotation(
                                        turns: (_hovered && !_animationsDisabled)
                                            ? -0.04
                                            : 0.0,
                                        duration: _animationsDisabled
                                            ? Duration.zero
                                            : const Duration(milliseconds: 180),
                                        curve: Curves.easeOutBack,
                                        child: AnimatedSwitcher(
                                          duration: _animationsDisabled
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 180,
                                                ),
                                          child: Icon(
                                            isSaved
                                                ? Icons.bookmark_rounded
                                                : Icons.bookmark_add_rounded,
                                            key: ValueKey<bool>(isSaved),
                                            size: 20,
                                            color: fgColor,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(width: 9),
                                    AnimatedSwitcher(
                                      duration: _animationsDisabled
                                          ? Duration.zero
                                          : const Duration(milliseconds: 180),
                                      child: Text(
                                        isSaved
                                            ? 'Saved in Collection'
                                            : 'Save to Collection',
                                        key: ValueKey<bool>(isSaved),
                                        style: LexiconTheme.sansStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: fgColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!isSaved && sheenT >= 0.0)
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: CustomPaint(
                                      painter: _DiagonalSheenPainter(
                                        progress: sheenT,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: <Widget>[
            buttonCore,
            if (burstT > 0.0 && burstT < 1.0)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _SparkleBurstPainter(
                      progress: burstT,
                      isDark: isDark,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DiagonalSheenPainter extends CustomPainter {
  const _DiagonalSheenPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeInOut.transform(progress);
    final bandX = -size.width * 0.4 + (size.width * 1.8) * eased;
    final bandWidth = size.width * 0.28;

    final path = Path()
      ..moveTo(bandX - 18, size.height)
      ..lineTo(bandX + 18, 0)
      ..lineTo(bandX + bandWidth + 18, 0)
      ..lineTo(bandX + bandWidth - 18, size.height)
      ..close();

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: <Color>[
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.48),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(bandX - 20, 0, bandWidth + 40, size.height));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DiagonalSheenPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _SparkleBurstPainter extends CustomPainter {
  const _SparkleBurstPainter({
    required this.progress,
    required this.isDark,
  });

  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final eased = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    final colors = <Color>[
      const Color(0xFFD94E3B),
      const Color(0xFFF6DC83),
      const Color(0xFF245C46),
      isDark ? const Color(0xFF7DA2FF) : const Color(0xFF18367A),
    ];

    for (var i = 0; i < 8; i++) {
      final angle = (i / 8.0) * math.pi * 2.0 + 0.25;
      final rx = (size.width * 0.42 + 26.0 * eased);
      final ry = (size.height * 0.48 + 20.0 * eased);
      final pos = Offset(
        center.dx + math.cos(angle) * rx,
        center.dy + math.sin(angle) * ry,
      );
      final radius = (i.isEven ? 3.8 : 2.8) * (1.0 - progress * 0.45);
      canvas.drawCircle(
        pos,
        radius,
        Paint()..color = colors[i % colors.length].withValues(alpha: fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparkleBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}

class _BilingualAndMarginaliaSplit extends StatelessWidget {
  const _BilingualAndMarginaliaSplit({
    required this.details,
    required this.isWide,
  });

  final WordDetails details;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final entry = details.entry;
    final hasMarginalia =
        entry.usageNote.trim().isNotEmpty ||
        entry.toneNote.trim().isNotEmpty ||
        entry.confusedWordsNote.trim().isNotEmpty;

    final leftColumn = _BilingualCorePane(details: details);
    final rightColumn = _MarginaliaPane(entry: entry);

    if (!hasMarginalia) {
      return leftColumn;
    }

    if (!isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          leftColumn,
          const SizedBox(height: 18),
          rightColumn,
        ],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(flex: 6, child: leftColumn),
          const SizedBox(width: 24),
          Expanded(flex: 5, child: rightColumn),
        ],
      ),
    );
  }
}

class _BilingualCorePane extends StatelessWidget {
  const _BilingualCorePane({required this.details});

  final WordDetails details;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final entry = details.entry;
    final savedNote = details.savedNote?.trim();
    final noteAccent = palette.isMonochrome
        ? palette.headingInk
        : LexiconColors.cobalt;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: palette.highlightBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.highlightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'HINDI NUANCE & SIMPLE MEANING',
            style: LexiconTheme.monoStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: palette.highlightFg.withValues(alpha: 0.78),
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                entry.hindiMeaning.trim(),
                style: LexiconTheme.sansStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: palette.highlightFg,
                  height: 1.25,
                ),
              ),
              if (entry.hindiTransliteration.trim().isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: palette.highlightBorder),
                  ),
                  child: Text(
                    entry.hindiTransliteration.trim(),
                    style: LexiconTheme.monoStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: noteAccent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: palette.highlightBorder, height: 1),
          const SizedBox(height: 14),
          Text(
            entry.simpleExplanation.trim(),
            style: LexiconTheme.sansStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: palette.highlightBodyFg,
              height: 1.6,
            ),
          ),
          if (savedNote != null && savedNote.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: BoxDecoration(
                color: palette.surface.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(10),
                border: Border(
                  left: BorderSide(color: noteAccent, width: 3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'YOUR JOURNAL NOTE',
                    style: LexiconTheme.monoStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: noteAccent,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    savedNote,
                    style: LexiconTheme.sansStyle(
                      fontSize: 14,
                      color: palette.headingInk,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MarginaliaPane extends StatelessWidget {
  const _MarginaliaPane({required this.entry});

  final WordEntry entry;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final notes = <({String label, String body, Color accent})>[
      if (entry.usageNote.trim().isNotEmpty)
        (
          label: 'USAGE CONTEXT',
          body: entry.usageNote.trim(),
          accent: palette.isMonochrome
              ? palette.headingInk
              : LexiconColors.cobalt,
        ),
      if (entry.toneNote.trim().isNotEmpty)
        (
          label: 'TONE & REGISTER',
          body: entry.toneNote.trim(),
          accent: palette.isMonochrome
              ? const Color(0xFFD4D4D8)
              : LexiconColors.emeraldSage,
        ),
      if (entry.confusedWordsNote.trim().isNotEmpty)
        (
          label: 'CONFUSED WORDS',
          body: entry.confusedWordsNote.trim(),
          accent: palette.isMonochrome
              ? const Color(0xFFA1A1AA)
              : LexiconColors.vermilion,
        ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (var i = 0; i < notes.length; i++) ...<Widget>[
            _MarginaliaRuleItem(
              label: notes[i].label,
              body: notes[i].body,
              accentColor: notes[i].accent,
            ),
            if (i < notes.length - 1) const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class _MarginaliaRuleItem extends StatelessWidget {
  const _MarginaliaRuleItem({
    required this.label,
    required this.body,
    required this.accentColor,
  });

  final String label;
  final String body;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 14),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: accentColor, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: LexiconTheme.monoStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: accentColor,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: LexiconTheme.sansStyle(
              fontSize: 14,
              color: context.palette.headingInk,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MeaningsSection extends StatelessWidget {
  const _MeaningsSection({
    required this.meanings,
    required this.isWide,
  });

  final List<WordMeaningGroup> meanings;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionHeading(
          eyebrow: 'LEXICON DEFINITIONS',
          title: 'Meanings by Part of Speech',
        ),
        const SizedBox(height: 16),
        for (var g = 0; g < meanings.length; g++) ...<Widget>[
          _MeaningGroupBlock(
            group: meanings[g],
            isWide: isWide,
          ),
          if (g < meanings.length - 1) const SizedBox(height: 18),
        ],
      ],
    );
  }
}

class _MeaningGroupBlock extends StatelessWidget {
  const _MeaningGroupBlock({
    required this.group,
    required this.isWide,
  });

  final WordMeaningGroup group;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: EdgeInsets.all(isWide ? 22 : 18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: palette.audioActiveBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              group.partOfSpeech.trim(),
              style: LexiconTheme.serifStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
                color: palette.isMonochrome
                    ? palette.headingInk
                    : LexiconColors.cobalt,
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < group.definitions.length; i++) ...<Widget>[
            _NumberedDefinitionRow(
              index: i + 1,
              item: group.definitions[i],
            ),
            if (i < group.definitions.length - 1) ...<Widget>[
              const SizedBox(height: 12),
              Divider(color: palette.divider, height: 1),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }
}

class _NumberedDefinitionRow extends StatelessWidget {
  const _NumberedDefinitionRow({
    required this.index,
    required this.item,
  });

  final int index;
  final WordMeaningItem item;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final example = item.example?.trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 30,
          child: Text(
            index.toString().padLeft(2, '0'),
            style: LexiconTheme.monoStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: palette.isMonochrome
                  ? palette.mutedInk
                  : LexiconColors.cobalt,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                item.definition.trim(),
                style: LexiconTheme.sansStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: palette.headingInk,
                  height: 1.5,
                ),
              ),
              if (example != null && example.isNotEmpty) ...<Widget>[
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.only(left: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(color: palette.border, width: 2),
                    ),
                  ),
                  child: Text(
                    '“$example”',
                    style: LexiconTheme.sansStyle(
                      fontSize: 13.5,
                      fontStyle: FontStyle.italic,
                      color: palette.mutedInk,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LexicalNetworkSection extends StatelessWidget {
  const _LexicalNetworkSection({
    required this.details,
    this.onLookupRelatedWord,
  });

  final WordDetails details;
  final ValueChanged<String>? onLookupRelatedWord;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final mono = palette.isMonochrome;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionHeading(
          eyebrow: 'LEXICAL NETWORK',
          title: 'Synonyms, Contrasts & Connections',
        ),
        const SizedBox(height: 14),
        if (details.synonyms.isNotEmpty) ...<Widget>[
          _RelationGroup(
            title: 'Synonyms',
            accentColor: mono ? palette.headingInk : LexiconColors.cobalt,
            chipFill: palette.chipSurface,
            relations: details.synonyms,
            onTapWord: onLookupRelatedWord,
          ),
          const SizedBox(height: 14),
        ],
        if (details.antonyms.isNotEmpty) ...<Widget>[
          _RelationGroup(
            title: 'Antonyms',
            accentColor: palette.errorFg,
            chipFill: mono
                ? palette.errorBg
                : LexiconColors.errorBg.withValues(alpha: 0.65),
            relations: details.antonyms,
            onTapWord: onLookupRelatedWord,
          ),
          const SizedBox(height: 14),
        ],
        if (details.easierAlternatives.isNotEmpty) ...<Widget>[
          _RelationGroup(
            title: 'Easier Alternatives',
            accentColor: palette.highlightFg,
            chipFill: palette.highlightBg,
            relations: details.easierAlternatives,
            onTapWord: onLookupRelatedWord,
          ),
          const SizedBox(height: 14),
        ],
        if (details.relatedWords.isNotEmpty)
          _RelationGroup(
            title: 'Related Words',
            accentColor: mono ? palette.bodyInk : LexiconColors.cobalt,
            chipFill: palette.audioActiveBg,
            relations: details.relatedWords,
            showRelationshipTag: true,
            onTapWord: onLookupRelatedWord,
          ),
      ],
    );
  }
}

class _RelationGroup extends StatelessWidget {
  const _RelationGroup({
    required this.title,
    required this.accentColor,
    required this.chipFill,
    required this.relations,
    this.showRelationshipTag = false,
    this.onTapWord,
  });

  final String title;
  final Color accentColor;
  final Color chipFill;
  final List<WordRelation> relations;
  final bool showRelationshipTag;
  final ValueChanged<String>? onTapWord;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title.toUpperCase(),
                style: LexiconTheme.monoStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                  letterSpacing: 0.7,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final relation in relations)
                _InteractiveRelationChip(
                  relation: relation,
                  accentColor: accentColor,
                  fillColor: chipFill,
                  showRelationshipTag: showRelationshipTag,
                  onTap: onTapWord == null
                      ? null
                      : () => onTapWord!(relation.word),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InteractiveRelationChip extends StatelessWidget {
  const _InteractiveRelationChip({
    required this.relation,
    required this.accentColor,
    required this.fillColor,
    required this.showRelationshipTag,
    this.onTap,
  });

  final WordRelation relation;
  final Color accentColor;
  final Color fillColor;
  final bool showRelationshipTag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final relationship = relation.relationship?.trim();
    final meaning = relation.meaning.trim();

    return Tooltip(
      message: meaning.isNotEmpty ? meaning : 'Explore "${relation.word}"',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      relation.word,
                      style: LexiconTheme.sansStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: context.palette.headingInk,
                      ),
                    ),
                    if (showRelationshipTag &&
                        relationship != null &&
                        relationship.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.palette.surface.withValues(
                            alpha: 0.85,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          relationship,
                          style: LexiconTheme.monoStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: accentColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (meaning.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 230),
                    child: Text(
                      meaning,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: LexiconTheme.sansStyle(
                        fontSize: 12,
                        color: context.palette.mutedInk,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContextualExamplesSection extends StatelessWidget {
  const _ContextualExamplesSection({
    required this.examples,
    required this.displayWord,
  });

  final List<String> examples;
  final String displayWord;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SectionHeading(
          eyebrow: 'LIVING CONTEXT',
          title: '“$displayWord” in Sentences',
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (var i = 0; i < examples.length; i++) ...<Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.audioActiveBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        (i + 1).toString().padLeft(2, '0'),
                        style: LexiconTheme.monoStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: palette.isMonochrome
                              ? palette.headingInk
                              : LexiconColors.cobalt,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        examples[i].trim(),
                        style: LexiconTheme.serifStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: palette.headingInk,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
                if (i < examples.length - 1) ...<Widget>[
                  const SizedBox(height: 14),
                  Divider(color: palette.divider, height: 1),
                  const SizedBox(height: 14),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
  });

  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          eyebrow,
          style: LexiconTheme.monoStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: palette.isMonochrome
                ? palette.mutedInk
                : LexiconColors.cobalt,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: LexiconTheme.serifStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: palette.headingInk,
          ),
        ),
      ],
    );
  }
}

/// Editorial pulsing skeleton placeholder displayed while a word lookup is in flight.
class WordDetailSkeleton extends StatefulWidget {
  const WordDetailSkeleton({super.key});

  @override
  State<WordDetailSkeleton> createState() => _WordDetailSkeletonState();
}

class _WordDetailSkeletonState extends State<WordDetailSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final pulseColor = Color.lerp(
          palette.skeletonBase,
          palette.skeletonHighlight,
          _controller.value,
        )!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      _SkeletonBlock(width: 72, height: 24, color: pulseColor),
                      const SizedBox(width: 10),
                      _SkeletonBlock(width: 140, height: 24, color: pulseColor),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SkeletonBlock(width: 240, height: 40, color: pulseColor),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      _SkeletonBlock(width: 120, height: 34, color: pulseColor),
                      const SizedBox(width: 10),
                      _SkeletonBlock(width: 96, height: 34, color: pulseColor),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _SkeletonBlock(width: 160, height: 14, color: pulseColor),
                  const SizedBox(height: 14),
                  _SkeletonBlock(width: 210, height: 28, color: pulseColor),
                  const SizedBox(height: 16),
                  _SkeletonBlock(
                    width: double.infinity,
                    height: 16,
                    color: pulseColor,
                  ),
                  const SizedBox(height: 8),
                  _SkeletonBlock(width: 280, height: 16, color: pulseColor),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

/// Clear typed error panel with optional Retry callback for lookup and network failures.
class WordErrorCard extends StatelessWidget {
  const WordErrorCard({
    super.key,
    required this.message,
    this.title = 'Could not load word',
    this.onRetry,
    this.retryLabel = 'Try Again',
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      key: const ValueKey<String>('word_error_card'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: palette.errorFg.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: palette.errorBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.error_outline_rounded,
              color: palette.errorFg,
              size: 22,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: LexiconTheme.serifStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: palette.headingInk,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: LexiconTheme.sansStyle(
                    fontSize: 14.5,
                    color: palette.mutedInk,
                    height: 1.5,
                  ),
                ),
                if (onRetry != null) ...<Widget>[
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: const ValueKey<String>('word_error_retry_button'),
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(retryLabel),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
