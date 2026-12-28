import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/lexicon_theme.dart';

/// Vintage letterpress face + darker 3D extrusion color pairing.
class _LetterPalette {
  const _LetterPalette({
    required this.face,
    required this.side,
    this.needsLightRim = false,
  });

  final Color face;
  final Color side;
  final bool needsLightRim;
}

const List<_LetterPalette> _kEditorialPalettes = <_LetterPalette>[
  _LetterPalette(face: Color(0xFFD94E3B), side: Color(0xFF8E2A1E)), // Tomato-Vermilion
  _LetterPalette(
    face: Color(0xFF18367A),
    side: Color(0xFF0C1C45),
    needsLightRim: true,
  ), // Deep Cobalt Ink
  _LetterPalette(face: Color(0xFFE5B339), side: Color(0xFF9B7416)), // Rich Marigold Gold
  _LetterPalette(face: Color(0xFFF6DC83), side: Color(0xFFB8952D)), // Warm Buttercream
  _LetterPalette(face: Color(0xFF1F5E4B), side: Color(0xFF10382C)), // Editorial Pine Green
  _LetterPalette(face: Color(0xFF466DB5), side: Color(0xFF274175)), // Dusty Cornflower Blue
  _LetterPalette(face: Color(0xFF6B2742), side: Color(0xFF3E1425)), // Plum Berry Wine
  _LetterPalette(face: Color(0xFFC76833), side: Color(0xFF803C19)), // Burnt Terracotta
  _LetterPalette(face: Color(0xFF232B3D), side: Color(0xFF10141F)), // Warm Ink Charcoal
];

const List<String> _kAlphabet = <String>[
  'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
  'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
];

const int _kBurstCount = 78;
const int _kMaxActiveLetters = 110;

enum _DepthTier { background, midground, foreground }

class _FallingLetter {
  _FallingLetter({
    required this.glyph,
    required this.tier,
    required this.fontSize,
    required this.extrusionSlices,
    required this.opacity,
    required this.startX,
    required this.startY,
    required this.delay,
    required this.initialSpeedY,
    required this.gravity,
    required this.swayAmplitude,
    required this.swayFrequency,
    required this.swayPhase,
    required this.driftVelocityX,
    required this.rotX0,
    required this.rotY0,
    required this.rotZ0,
    required this.velRotX,
    required this.velRotY,
    required this.velRotZ,
    required this.spawnTime,
    required this.palette,
    required this.shadowPainter,
    required this.frontPainter,
    required this.slicePainters,
    this.rimPainter,
    this.glintPainter,
  });

  final String glyph;
  final _DepthTier tier;
  final double fontSize;
  final int extrusionSlices;
  final double opacity;

  final double startX;
  final double startY;
  final double delay;
  final double initialSpeedY;
  final double gravity;
  final double swayAmplitude;
  final double swayFrequency;
  final double swayPhase;
  final double driftVelocityX;

  final double rotX0;
  final double rotY0;
  final double rotZ0;
  final double velRotX;
  final double velRotY;
  final double velRotZ;

  final double spawnTime;
  final _LetterPalette palette;

  final TextPainter shadowPainter;
  final TextPainter frontPainter;
  final List<TextPainter> slicePainters;
  final TextPainter? rimPainter;
  final TextPainter? glintPainter;

  double get depthOrder => switch (tier) {
    _DepthTier.background => 0.0,
    _DepthTier.midground => 1.0,
    _DepthTier.foreground => 2.0,
  };

  double get maxExtrusionDepth => switch (tier) {
    _DepthTier.background => fontSize * 0.14,
    _DepthTier.midground => fontSize * 0.18,
    _DepthTier.foreground => fontSize * 0.22,
  };

  void dispose() {
    shadowPainter.dispose();
    frontPainter.dispose();
    for (final painter in slicePainters) {
      painter.dispose();
    }
    rimPainter?.dispose();
    glintPainter?.dispose();
  }
}

/// Self-contained secret **3D Falling Alphabet Easter Egg**.
///
/// Uses a `rootOverlay: true` [OverlayEntry] wrapped in [IgnorePointer] and
/// [RepaintBoundary] so extruded 3D serif letters tumble from above the top
/// edge straight across the full viewport (including over the left sidebar)
/// without blocking clicks, typing, scrolling, or tab switches.
abstract final class AlphabetRainEasterEgg {
  static final math.Random _rng = math.Random();
  static _AlphabetRainSession? _activeSession;

  /// Launches a fresh 3D falling alphabet shower across the entire viewport.
  ///
  /// Respects `MediaQuery.maybeDisableAnimationsOf(context)` by skipping the
  /// shower and showing a brief editorial toast instead.
  static void trigger(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(
        const SnackBar(
          duration: Duration(milliseconds: 2200),
          content: Text('VocabExplore — kept for the word-curious.'),
        ),
      );
      return;
    }

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final viewportSize = MediaQuery.sizeOf(context);
    if (viewportSize.isEmpty) return;

    final existing = _activeSession;
    final isMonochrome = context.palette.isMonochrome;
    if (existing != null && existing.isMounted) {
      existing.addBurst(viewportSize, isMonochrome: isMonochrome);
      return;
    }

    final session = _AlphabetRainSession(
      overlay: overlay,
      rng: _rng,
      onComplete: () {
        if (_activeSession != null && !_activeSession!.isMounted) {
          _activeSession = null;
        }
      },
    );
    _activeSession = session;
    session.start(viewportSize, isMonochrome: isMonochrome);
  }
}

class _AlphabetRainSession {
  _AlphabetRainSession({
    required this.overlay,
    required this.rng,
    required this.onComplete,
  });

  final OverlayState overlay;
  final math.Random rng;
  final VoidCallback onComplete;

  final List<_FallingLetter> _letters = <_FallingLetter>[];
  final ValueNotifier<double> _clockNotifier = ValueNotifier<double>(0.0);

  OverlayEntry? _entry;
  Ticker? _ticker;
  double _elapsedSeconds = 0.0;
  Size _viewportSize = Size.zero;
  bool _isMounted = false;
  int _lastPaletteIndex = -1;

  bool get isMounted => _isMounted;

  void start(Size viewportSize, {required bool isMonochrome}) {
    _viewportSize = viewportSize;
    _spawnBurst(viewportSize, isMonochrome: isMonochrome);
    _isMounted = true;

    _entry = OverlayEntry(
      builder: (context) {
        return Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _AlphabetRainPainter(
                  letters: _letters,
                  clockNotifier: _clockNotifier,
                ),
                isComplex: true,
                willChange: true,
              ),
            ),
          ),
        );
      },
    );
    overlay.insert(_entry!);

    _ticker = Ticker(_onTick)..start();
  }

  void addBurst(Size viewportSize, {required bool isMonochrome}) {
    _viewportSize = viewportSize;
    _spawnBurst(viewportSize, isMonochrome: isMonochrome);
  }

  void _onTick(Duration elapsed) {
    _elapsedSeconds = elapsed.inMicroseconds / 1000000.0;

    // Cull letters that have cleanly exited below the viewport.
    final cullY = _viewportSize.height + 160.0;
    _letters.removeWhere((letter) {
      final localT = _elapsedSeconds - letter.spawnTime - letter.delay;
      if (localT <= 0) return false;
      final y =
          letter.startY +
          letter.initialSpeedY * localT +
          0.5 * letter.gravity * localT * localT;
      if (y > cullY) {
        letter.dispose();
        return true;
      }
      return false;
    });

    if (_letters.isEmpty) {
      _cleanup();
      return;
    }

    _clockNotifier.value = _elapsedSeconds;
  }

  void _cleanup() {
    if (!_isMounted) return;
    _isMounted = false;
    _ticker?.stop();
    _ticker?.dispose();
    _ticker = null;
    for (final letter in _letters) {
      letter.dispose();
    }
    _letters.clear();
    _entry?.remove();
    _entry = null;
    _clockNotifier.dispose();
    onComplete();
  }

  void _spawnBurst(Size viewportSize, {required bool isMonochrome}) {
    // Enforce the safe active letter cap by retiring the oldest particles first.
    final overflow = (_letters.length + _kBurstCount) - _kMaxActiveLetters;
    if (overflow > 0) {
      final removeCount = math.min(overflow, _letters.length);
      for (var i = 0; i < removeCount; i++) {
        _letters[i].dispose();
      }
      _letters.removeRange(0, removeCount);
    }

    // Build 78 uppercase letters: 2 Fisher-Yates shuffled A–Z sets + 26 random.
    final pool = <String>[
      ..._shuffledAlphabet(),
      ..._shuffledAlphabet(),
      for (var i = 0; i < 26; i++) _kAlphabet[rng.nextInt(_kAlphabet.length)],
    ];

    final width = viewportSize.width;
    final slotWidth = width / pool.length;

    // Shuffle X slot assignments so letters scatter organically with zero grid.
    final slotIndices = List<int>.generate(pool.length, (i) => i)..shuffle(rng);

    for (var i = 0; i < pool.length; i++) {
      final tierRoll = rng.nextDouble();
      final tier = tierRoll < 0.25
          ? _DepthTier.background
          : (tierRoll < 0.75 ? _DepthTier.midground : _DepthTier.foreground);

      final (fontSize, slices, opacity, v0Min, v0Max, gMin, gMax) =
          switch (tier) {
            _DepthTier.background => (
              22.0 + rng.nextDouble() * 10.0,
              4,
              0.75,
              240.0,
              360.0,
              1050.0,
              1250.0,
            ),
            _DepthTier.midground => (
              34.0 + rng.nextDouble() * 16.0,
              5,
              0.96,
              300.0,
              440.0,
              1180.0,
              1420.0,
            ),
            _DepthTier.foreground => (
              52.0 + rng.nextDouble() * 22.0,
              7,
              1.0,
              370.0,
              520.0,
              1300.0,
              1550.0,
            ),
          };

      final baseSlotX = (slotIndices[i] + 0.5) * slotWidth;
      final jitter = (rng.nextDouble() - 0.5) * math.max(28.0, slotWidth * 1.4);
      final startX = (baseSlotX + jitter)
          .clamp(6.0, math.max(6.0, width - 6.0))
          .toDouble();
      final startY = -65.0 - rng.nextDouble() * 95.0;

      final palette = _nextPalette();
      final glyph = pool[i];

      // Pre-layout TextPainters once per particle for buttery 60fps painting.
      final frontPainter = _buildPainter(
        glyph: glyph,
        fontSize: fontSize,
        color: palette.face.withValues(alpha: opacity),
      );
      final shadowAlpha = switch (tier) {
        _DepthTier.background => 0.16,
        _DepthTier.midground => 0.20,
        _DepthTier.foreground => 0.24,
      };
      final shadowPainter = _buildPainter(
        glyph: glyph,
        fontSize: fontSize,
        color: Color(0xFF0F1626).withValues(alpha: shadowAlpha * opacity),
      );

      final slicePainters = <TextPainter>[
        for (var s = 0; s < slices; s++)
          _buildPainter(
            glyph: glyph,
            fontSize: fontSize,
            color: Color.lerp(
              palette.side,
              Color.lerp(palette.side, palette.face, 0.42)!,
              slices <= 1 ? 0.0 : s / (slices - 1),
            )!.withValues(alpha: opacity),
          ),
      ];

      final rimPainter = (palette.needsLightRim || isMonochrome)
          ? _buildStrokePainter(
              glyph: glyph,
              fontSize: fontSize,
              color: const Color(0xFFFAF8F3).withValues(alpha: 0.42 * opacity),
              strokeWidth: tier == _DepthTier.foreground ? 1.1 : 0.85,
            )
          : null;

      final glintPainter = _buildStrokePainter(
        glyph: glyph,
        fontSize: fontSize,
        color: Colors.white.withValues(alpha: 0.18 * opacity),
        strokeWidth: tier == _DepthTier.foreground ? 1.15 : 0.8,
      );

      _letters.add(
        _FallingLetter(
          glyph: glyph,
          tier: tier,
          fontSize: fontSize,
          extrusionSlices: slices,
          opacity: opacity,
          startX: startX,
          startY: startY,
          delay: rng.nextDouble() * 0.55,
          initialSpeedY: v0Min + rng.nextDouble() * (v0Max - v0Min),
          gravity: gMin + rng.nextDouble() * (gMax - gMin),
          swayAmplitude: 8.0 + rng.nextDouble() * 18.0,
          swayFrequency: 2.2 + rng.nextDouble() * 2.8,
          swayPhase: rng.nextDouble() * math.pi * 2.0,
          driftVelocityX: (rng.nextDouble() - 0.5) * 44.0,
          rotX0: rng.nextDouble() * math.pi * 2.0,
          rotY0: rng.nextDouble() * math.pi * 2.0,
          rotZ0: (rng.nextDouble() - 0.5) * 0.8,
          velRotX: (rng.nextBool() ? 1 : -1) * (2.6 + rng.nextDouble() * 3.8),
          velRotY: (rng.nextBool() ? 1 : -1) * (3.0 + rng.nextDouble() * 4.4),
          velRotZ: (rng.nextBool() ? 1 : -1) * (1.4 + rng.nextDouble() * 2.8),
          spawnTime: _elapsedSeconds,
          palette: palette,
          shadowPainter: shadowPainter,
          frontPainter: frontPainter,
          slicePainters: slicePainters,
          rimPainter: rimPainter,
          glintPainter: glintPainter,
        ),
      );
    }

    // Sort back-to-front so foreground blocks naturally glide in front.
    _letters.sort((a, b) => a.depthOrder.compareTo(b.depthOrder));
  }

  List<String> _shuffledAlphabet() {
    final copy = List<String>.of(_kAlphabet);
    for (var i = copy.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = copy[i];
      copy[i] = copy[j];
      copy[j] = tmp;
    }
    return copy;
  }

  _LetterPalette _nextPalette() {
    var index = rng.nextInt(_kEditorialPalettes.length);
    if (index == _lastPaletteIndex) {
      index = (index + 1 + rng.nextInt(_kEditorialPalettes.length - 1)) %
          _kEditorialPalettes.length;
    }
    _lastPaletteIndex = index;
    return _kEditorialPalettes[index];
  }

  TextPainter _buildPainter({
    required String glyph,
    required double fontSize,
    required Color color,
  }) {
    return TextPainter(
      text: TextSpan(
        text: glyph,
        style: LexiconTheme.serifStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: color,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
  }

  TextPainter _buildStrokePainter({
    required String glyph,
    required double fontSize,
    required Color color,
    required double strokeWidth,
  }) {
    final base = LexiconTheme.serifStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      height: 1.0,
    );
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    return TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontFamily: base.fontFamily,
          fontFamilyFallback: base.fontFamilyFallback,
          fontSize: base.fontSize,
          fontWeight: base.fontWeight,
          height: base.height,
          foreground: strokePaint,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
  }
}

class _AlphabetRainPainter extends CustomPainter {
  _AlphabetRainPainter({
    required this.letters,
    required this.clockNotifier,
  }) : super(repaint: clockNotifier);

  final List<_FallingLetter> letters;
  final ValueNotifier<double> clockNotifier;

  @override
  void paint(Canvas canvas, Size size) {
    final now = clockNotifier.value;

    for (final letter in letters) {
      final t = now - letter.spawnTime - letter.delay;
      if (t <= 0) continue;

      final y =
          letter.startY +
          letter.initialSpeedY * t +
          0.5 * letter.gravity * t * t;
      if (y > size.height + 140 || y < -180) continue;

      final x =
          letter.startX +
          letter.driftVelocityX * t +
          math.sin(t * letter.swayFrequency + letter.swayPhase) *
              letter.swayAmplitude;

      final rotX = letter.rotX0 + letter.velRotX * t;
      final rotY = letter.rotY0 + letter.velRotY * t;
      final rotZ = letter.rotZ0 + letter.velRotZ * t;

      final cosX = math.cos(rotX);
      final sinX = math.sin(rotX);
      final cosY = math.cos(rotY);
      final sinY = math.sin(rotY);

      // Keep a tiny floor on foreshortening so turning edge-on still shows
      // crisp solid block thickness instead of disappearing for a frame.
      final scaleX = cosY.abs().clamp(0.14, 1.0) * (cosY < 0 ? -1.0 : 1.0);
      final scaleY = cosX.abs().clamp(0.18, 1.0) * (cosX < 0 ? -1.0 : 1.0);

      // Simulated 3D extrusion vector reacting naturally to the tumble angle.
      final depth = letter.maxExtrusionDepth;
      final extrudeX = (-sinY * 0.85 + 0.35) * depth;
      final extrudeY = (-sinX * 0.85 + 0.45) * depth;

      final halfW = letter.frontPainter.width * 0.5;
      final halfH = letter.frontPainter.height * 0.5;
      final glyphOffset = Offset(-halfW, -halfH);

      // 1. Soft offset drop shadow down-right to lift the block off the canvas.
      final shadowShift = switch (letter.tier) {
        _DepthTier.background => const Offset(5, 8),
        _DepthTier.midground => const Offset(8, 12),
        _DepthTier.foreground => const Offset(12, 18),
      };
      canvas.save();
      canvas.translate(x + shadowShift.dx, y + shadowShift.dy);
      canvas.rotate(rotZ);
      canvas.transform(
        (Matrix4.identity()
              ..setEntry(0, 1, sinY * 0.14)
              ..setEntry(1, 0, sinX * 0.10)
              ..scaleByDouble(scaleX.abs(), scaleY.abs(), 1.0, 1.0))
            .storage,
      );
      letter.shadowPainter.paint(canvas, glyphOffset);
      canvas.restore();

      // 2. Stacked 3D block extrusion slices (back-to-front darker shades).
      final sliceCount = letter.slicePainters.length;
      for (var s = 0; s < sliceCount; s++) {
        final backFactor = 1.0 - (s / sliceCount);
        canvas.save();
        canvas.translate(
          x + extrudeX * backFactor,
          y + extrudeY * backFactor,
        );
        canvas.rotate(rotZ);
        canvas.transform(
          (Matrix4.identity()
                ..setEntry(0, 1, sinY * 0.16)
                ..setEntry(1, 0, sinX * 0.12)
                ..scaleByDouble(scaleX, scaleY, 1.0, 1.0))
              .storage,
        );
        letter.slicePainters[s].paint(canvas, glyphOffset);
        canvas.restore();
      }

      // 3. Front face with crisp 3D foreshortening & subtle bevel sheen.
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotZ);
      canvas.transform(
        (Matrix4.identity()
              ..setEntry(0, 1, sinY * 0.16)
              ..setEntry(1, 0, sinX * 0.12)
              ..scaleByDouble(scaleX, scaleY, 1.0, 1.0))
            .storage,
      );
      letter.frontPainter.paint(canvas, glyphOffset);

      // Subtle light-catching specular rim modulated by facing angle.
      final facingLight = (cosX.abs() * cosY.abs()).clamp(0.0, 1.0);
      if (facingLight > 0.35 && letter.glintPainter != null) {
        letter.glintPainter!.paint(canvas, glyphOffset);
      }

      // Faint alabaster rim on Deep Cobalt blocks so they stay sharp over the sidebar.
      letter.rimPainter?.paint(canvas, glyphOffset);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _AlphabetRainPainter oldDelegate) =>
      oldDelegate.letters != letters ||
      oldDelegate.clockNotifier != clockNotifier;
}
