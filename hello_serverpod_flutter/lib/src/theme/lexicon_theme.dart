import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Cobalt Ink + Alabaster + Buttercream + Tomato-Vermilion color palette.
abstract final class LexiconColors {
  // Core Surfaces & Borders
  static const Color canvasParchment = Color(0xFFF7F4EE); // Warm Alabaster Paper
  static const Color paperElevated = Color(0xFFFFFFFF); // Crisp White
  static const Color warmSand = Color(0xFFF3EEE3); // Warm Cream-Stone
  static const Color diagramIvory = Color(0xFFFAF8F3); // Soft Ivory
  static const Color diagramRing = Color(0xFFE5DFD3); // Astrolabe Circle Ring
  static const Color hairlineRule = Color(0xFFDDD7CC); // Warm Stone 1px Border
  static const Color softDivider = Color(0xFFEAE4D8); // Soft Internal Divider

  // Brand Cobalt Ink Blue
  static const Color cobalt = Color(0xFF18367A); // Primary Cobalt Ink Blue
  static const Color cobaltDark = Color(0xFF122B63); // Rail Divider & Hover
  static const Color cobaltPressed = Color(0xFF0E214E); // Button Pressed
  static const Color sidebarSubtitle = Color(0xFFCBD5EC); // Soft Ice-Blue-Cream
  static const Color sidebarInactive = Color(0xD9E8ECF5); // ~85% opacity
  static const Color mobileNavInactive = Color(0xFFD8E0F0);
  static const Color sidebarHoverFill = Color(0x14FFFFFF); // rgba(255,255,255,0.08)
  static const Color sidebarSignInFill = Color(0x1AFFFFFF); // rgba(255,255,255,0.10)
  static const Color sidebarSignInHover = Color(0x29FFFFFF); // rgba(255,255,255,0.16)
  static const Color sidebarSignInBorder = Color(0x38F7F4EE); // rgba(247,244,238,0.22)

  // Highlight / Buttercream Accent Surfaces
  static const Color buttercream = Color(0xFFF8E8AA); // Soft Buttercream Yellow
  static const Color buttercreamActive = Color(0xFFF6DC83); // Active Nav Pill
  static const Color buttercreamBorder = Color(0xFFE8D38A); // Warm Gold Hairline
  static const Color buttercreamStar = Color(0xFFFCEFC0); // Corner Star Watermark

  // Typography / Ink Colors
  static const Color obsidianInk = Color(0xFF1B2335); // Deep Charcoal-Navy
  static const Color bodyInk = Color(0xFF3D4659); // Slate-Navy Body Copy
  static const Color slateInk = Color(0xFF626B7D); // Secondary / Muted Labels
  static const Color placeholderInk = Color(0xFF7B8291); // Input Placeholder
  static const Color wotdBodyInk = Color(0xFF353D4D); // Copy on Buttercream

  // Micro-Accent (use sparingly) & Semantic Feedback
  static const Color vermilion = Color(0xFFD94E3B); // Tomato-Vermilion
  static const Color terracotta = vermilion; // Backwards-compatible alias
  static const Color antiqueBrass = buttercreamBorder; // Backwards-compatible alias
  static const Color emeraldSage = Color(0xFF245C46); // Success Text/Border
  static const Color successBg = Color(0xFFE5F2EC); // Success Fill
  static const Color errorCrimson = Color(0xFFB93B2A); // Error Text/Border
  static const Color errorBg = Color(0xFFFBEAE7); // Error Fill
  static const Color audioActiveBg = Color(0xFFE6ECF8); // Active Audio / Soft Cobalt Tint

  // Loading Skeleton
  static const Color skeletonBase = Color(0xFFECE7DC);
  static const Color skeletonHighlight = Color(0xFFFAF8F3);
}

/// Dynamic theme palette resolved via `context.palette`, supporting both the
/// default **Color** editorial theme and the sharp **B&W** monochrome dark theme.
@immutable
class LexiconPalette extends ThemeExtension<LexiconPalette> {
  const LexiconPalette({
    required this.isMonochrome,
    required this.canvas,
    required this.surface,
    required this.chipSurface,
    required this.diagramBg,
    required this.diagramRing,
    required this.border,
    required this.divider,
    required this.sidebarBg,
    required this.sidebarDivider,
    required this.sidebarTitle,
    required this.sidebarSubtitle,
    required this.sidebarInactive,
    required this.sidebarHover,
    required this.sidebarActiveBg,
    required this.sidebarActiveFg,
    required this.accent,
    required this.accentHover,
    required this.onAccent,
    required this.highlightBg,
    required this.highlightBorder,
    required this.highlightFg,
    required this.highlightBodyFg,
    required this.sparkle,
    required this.headingInk,
    required this.bodyInk,
    required this.mutedInk,
    required this.placeholderInk,
    required this.successFg,
    required this.successBg,
    required this.errorFg,
    required this.errorBg,
    required this.audioActiveBg,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.heatmapColors,
  });

  final bool isMonochrome;
  final Color canvas;
  final Color surface;
  final Color chipSurface;
  final Color diagramBg;
  final Color diagramRing;
  final Color border;
  final Color divider;
  final Color sidebarBg;
  final Color sidebarDivider;
  final Color sidebarTitle;
  final Color sidebarSubtitle;
  final Color sidebarInactive;
  final Color sidebarHover;
  final Color sidebarActiveBg;
  final Color sidebarActiveFg;
  final Color accent;
  final Color accentHover;
  final Color onAccent;
  final Color highlightBg;
  final Color highlightBorder;
  final Color highlightFg;
  final Color highlightBodyFg;
  final Color sparkle;
  final Color headingInk;
  final Color bodyInk;
  final Color mutedInk;
  final Color placeholderInk;
  final Color successFg;
  final Color successBg;
  final Color errorFg;
  final Color errorBg;
  final Color audioActiveBg;
  final Color skeletonBase;
  final Color skeletonHighlight;
  final List<Color> heatmapColors;

  /// Default **Color** palette (100% identical to existing Cobalt/Alabaster/Buttercream/Vermilion).
  static const LexiconPalette color = LexiconPalette(
    isMonochrome: false,
    canvas: LexiconColors.canvasParchment,
    surface: LexiconColors.paperElevated,
    chipSurface: LexiconColors.warmSand,
    diagramBg: LexiconColors.diagramIvory,
    diagramRing: LexiconColors.diagramRing,
    border: LexiconColors.hairlineRule,
    divider: LexiconColors.softDivider,
    sidebarBg: LexiconColors.cobalt,
    sidebarDivider: LexiconColors.cobaltDark,
    sidebarTitle: LexiconColors.canvasParchment,
    sidebarSubtitle: LexiconColors.sidebarSubtitle,
    sidebarInactive: LexiconColors.sidebarInactive,
    sidebarHover: LexiconColors.sidebarHoverFill,
    sidebarActiveBg: LexiconColors.buttercreamActive,
    sidebarActiveFg: LexiconColors.cobalt,
    accent: LexiconColors.cobalt,
    accentHover: LexiconColors.cobaltDark,
    onAccent: LexiconColors.paperElevated,
    highlightBg: LexiconColors.buttercream,
    highlightBorder: LexiconColors.buttercreamBorder,
    highlightFg: LexiconColors.obsidianInk,
    highlightBodyFg: LexiconColors.wotdBodyInk,
    sparkle: LexiconColors.vermilion,
    headingInk: LexiconColors.obsidianInk,
    bodyInk: LexiconColors.bodyInk,
    mutedInk: LexiconColors.slateInk,
    placeholderInk: LexiconColors.placeholderInk,
    successFg: LexiconColors.emeraldSage,
    successBg: LexiconColors.successBg,
    errorFg: LexiconColors.errorCrimson,
    errorBg: LexiconColors.errorBg,
    audioActiveBg: LexiconColors.audioActiveBg,
    skeletonBase: LexiconColors.skeletonBase,
    skeletonHighlight: LexiconColors.skeletonHighlight,
    heatmapColors: <Color>[
      Color(0xFFEAE4D8),
      Color(0xFFC7E8C3),
      Color(0xFF7BC96F),
      Color(0xFF30A14E),
      Color(0xFF216E39),
    ],
  );

  /// Color-inverted **Dark Mode** midnight-navy editorial palette.
  /// Heatmap squares intentionally remain green so activity pops clearly.
  static const LexiconPalette monochrome = LexiconPalette(
    isMonochrome: true,
    canvas: Color(0xFF0B1224),
    surface: Color(0xFF131F3A),
    chipSurface: Color(0xFF192748),
    diagramBg: Color(0xFF0E172E),
    diagramRing: Color(0xFF22345E),
    border: Color(0xFF24355E),
    divider: Color(0xFF1B2B50),
    sidebarBg: Color(0xFF070D1D),
    sidebarDivider: Color(0xFF1B2B50),
    sidebarTitle: Color(0xFFF7F4EE),
    sidebarSubtitle: Color(0xFFA3B3D6),
    sidebarInactive: Color(0xFFB4C2E0),
    sidebarHover: Color(0x1FF6DC83), // rgba(246, 220, 131, 0.12)
    sidebarActiveBg: Color(0xFFF6DC83),
    sidebarActiveFg: Color(0xFF0C1838),
    accent: Color(0xFFF6DC83),
    accentHover: Color(0xFFFFE58F),
    onAccent: Color(0xFF0C1838),
    highlightBg: Color(0xFF221D11),
    highlightBorder: Color(0xFF6B5825),
    highlightFg: Color(0xFFF8E8AA),
    highlightBodyFg: Color(0xFFE8D89E),
    sparkle: Color(0xFFE35B49),
    headingInk: Color(0xFFF7F4EE),
    bodyInk: Color(0xFFF7F4EE),
    mutedInk: Color(0xFFA3B3D6),
    placeholderInk: Color(0xFF7C8EB5),
    successFg: Color(0xFF6EE7B7),
    successBg: Color(0xFF153528),
    errorFg: Color(0xFFFF8A7A),
    errorBg: Color(0xFF3B191A),
    audioActiveBg: Color(0xFF1D2E54),
    skeletonBase: Color(0xFF182544),
    skeletonHighlight: Color(0xFF22335C),
    heatmapColors: <Color>[
      Color(0xFF182442),
      Color(0xFF0E4429),
      Color(0xFF006D32),
      Color(0xFF26A641),
      Color(0xFF39D353),
    ],
  );

  @override
  LexiconPalette copyWith({bool? isMonochrome}) {
    return isMonochrome == true ? monochrome : color;
  }

  @override
  LexiconPalette lerp(ThemeExtension<LexiconPalette>? other, double t) {
    if (other is! LexiconPalette) return this;
    return LexiconPalette(
      isMonochrome: t < 0.5 ? isMonochrome : other.isMonochrome,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      chipSurface: Color.lerp(chipSurface, other.chipSurface, t)!,
      diagramBg: Color.lerp(diagramBg, other.diagramBg, t)!,
      diagramRing: Color.lerp(diagramRing, other.diagramRing, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      sidebarBg: Color.lerp(sidebarBg, other.sidebarBg, t)!,
      sidebarDivider: Color.lerp(sidebarDivider, other.sidebarDivider, t)!,
      sidebarTitle: Color.lerp(sidebarTitle, other.sidebarTitle, t)!,
      sidebarSubtitle: Color.lerp(sidebarSubtitle, other.sidebarSubtitle, t)!,
      sidebarInactive: Color.lerp(sidebarInactive, other.sidebarInactive, t)!,
      sidebarHover: Color.lerp(sidebarHover, other.sidebarHover, t)!,
      sidebarActiveBg: Color.lerp(sidebarActiveBg, other.sidebarActiveBg, t)!,
      sidebarActiveFg: Color.lerp(sidebarActiveFg, other.sidebarActiveFg, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      highlightBg: Color.lerp(highlightBg, other.highlightBg, t)!,
      highlightBorder: Color.lerp(highlightBorder, other.highlightBorder, t)!,
      highlightFg: Color.lerp(highlightFg, other.highlightFg, t)!,
      highlightBodyFg: Color.lerp(highlightBodyFg, other.highlightBodyFg, t)!,
      sparkle: Color.lerp(sparkle, other.sparkle, t)!,
      headingInk: Color.lerp(headingInk, other.headingInk, t)!,
      bodyInk: Color.lerp(bodyInk, other.bodyInk, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      placeholderInk: Color.lerp(placeholderInk, other.placeholderInk, t)!,
      successFg: Color.lerp(successFg, other.successFg, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      errorFg: Color.lerp(errorFg, other.errorFg, t)!,
      errorBg: Color.lerp(errorBg, other.errorBg, t)!,
      audioActiveBg: Color.lerp(audioActiveBg, other.audioActiveBg, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
      heatmapColors: <Color>[
        for (var i = 0; i < heatmapColors.length; i++)
          Color.lerp(heatmapColors[i], other.heatmapColors[i], t)!,
      ],
    );
  }
}

extension LexiconPaletteContext on BuildContext {
  LexiconPalette get palette =>
      Theme.of(this).extension<LexiconPalette>() ?? LexiconPalette.color;
}

/// Central theme and typography factory for the "Lexicon Atelier" visual system.
abstract final class LexiconTheme {
  static bool _useTestFallbackFonts = false;

  /// Disables runtime HTTP font fetching and GoogleFonts asset loading for
  /// deterministic `flutter test` runs.
  static void configureForTest() {
    _useTestFallbackFonts = true;
    GoogleFonts.config.allowRuntimeFetching = false;
  }

  /// Editorial serif display style (`Fraunces`) for word titles and headlines.
  static TextStyle serifStyle({
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    if (_useTestFallbackFonts) {
      return TextStyle(
        fontFamily: 'serif',
        fontSize: fontSize,
        fontWeight: fontWeight ?? FontWeight.w600,
        fontStyle: fontStyle,
        color: color ?? LexiconColors.obsidianInk,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
    return GoogleFonts.fraunces(
      fontSize: fontSize,
      fontWeight: fontWeight ?? FontWeight.w600,
      fontStyle: fontStyle,
      color: color ?? LexiconColors.obsidianInk,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Humanist sans style (`Plus Jakarta Sans`) for body copy, controls, and forms.
  static TextStyle sansStyle({
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    if (_useTestFallbackFonts) {
      return TextStyle(
        fontFamily: 'sans-serif',
        fontSize: fontSize,
        fontWeight: fontWeight ?? FontWeight.w400,
        fontStyle: fontStyle,
        color: color ?? LexiconColors.obsidianInk,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight ?? FontWeight.w400,
      fontStyle: fontStyle,
      color: color ?? LexiconColors.obsidianInk,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Monospace style (`JetBrains Mono`) for IPA transcriptions, badges, and tags.
  static TextStyle monoStyle({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    if (_useTestFallbackFonts) {
      return TextStyle(
        fontFamily: 'monospace',
        fontSize: fontSize,
        fontWeight: fontWeight ?? FontWeight.w500,
        color: color ?? LexiconColors.slateInk,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight ?? FontWeight.w500,
      color: color ?? LexiconColors.slateInk,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Builds the cohesive light editorial [ThemeData] for VocabExplore.
  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: LexiconColors.cobalt,
      onPrimary: LexiconColors.paperElevated,
      primaryContainer: LexiconColors.audioActiveBg,
      onPrimaryContainer: LexiconColors.cobalt,
      secondary: LexiconColors.emeraldSage,
      onSecondary: LexiconColors.paperElevated,
      secondaryContainer: LexiconColors.successBg,
      onSecondaryContainer: LexiconColors.emeraldSage,
      tertiary: LexiconColors.buttercreamActive,
      onTertiary: LexiconColors.obsidianInk,
      tertiaryContainer: LexiconColors.buttercream,
      onTertiaryContainer: LexiconColors.obsidianInk,
      error: LexiconColors.errorCrimson,
      onError: LexiconColors.paperElevated,
      errorContainer: LexiconColors.errorBg,
      onErrorContainer: LexiconColors.errorCrimson,
      surface: LexiconColors.paperElevated,
      onSurface: LexiconColors.obsidianInk,
      onSurfaceVariant: LexiconColors.bodyInk,
      surfaceContainerLowest: LexiconColors.paperElevated,
      surfaceContainerLow: LexiconColors.canvasParchment,
      surfaceContainer: LexiconColors.warmSand,
      surfaceContainerHigh: LexiconColors.softDivider,
      surfaceContainerHighest: LexiconColors.skeletonBase,
      outline: LexiconColors.hairlineRule,
      outlineVariant: LexiconColors.softDivider,
      shadow: Color(0x0D1B2335),
      scrim: Color(0x4718367A),
      inverseSurface: LexiconColors.obsidianInk,
      onInverseSurface: LexiconColors.canvasParchment,
      inversePrimary: LexiconColors.buttercreamActive,
    );

    final fallbackTextTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
    ).textTheme;

    final baseSans = _useTestFallbackFonts
        ? fallbackTextTheme
        : GoogleFonts.plusJakartaSansTextTheme(fallbackTextTheme);

    final baseSerif = _useTestFallbackFonts
        ? fallbackTextTheme
        : GoogleFonts.frauncesTextTheme(baseSans);

    final textTheme = baseSans.copyWith(
      displayLarge: baseSerif.displayLarge?.copyWith(
        color: LexiconColors.obsidianInk,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.9,
        height: 1.08,
      ),
      displayMedium: baseSerif.displayMedium?.copyWith(
        color: LexiconColors.obsidianInk,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.6,
        height: 1.12,
      ),
      displaySmall: baseSerif.displaySmall?.copyWith(
        color: LexiconColors.obsidianInk,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        height: 1.15,
      ),
      headlineLarge: baseSerif.headlineLarge?.copyWith(
        color: LexiconColors.obsidianInk,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.35,
        height: 1.18,
      ),
      headlineMedium: baseSerif.headlineMedium?.copyWith(
        color: LexiconColors.obsidianInk,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        height: 1.22,
      ),
      headlineSmall: baseSerif.headlineSmall?.copyWith(
        color: LexiconColors.obsidianInk,
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
      titleLarge: baseSans.titleLarge?.copyWith(
        color: LexiconColors.obsidianInk,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
      ),
      titleMedium: baseSans.titleMedium?.copyWith(
        color: LexiconColors.obsidianInk,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: baseSans.titleSmall?.copyWith(
        color: LexiconColors.obsidianInk,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: baseSans.bodyLarge?.copyWith(
        color: LexiconColors.bodyInk,
        height: 1.55,
      ),
      bodyMedium: baseSans.bodyMedium?.copyWith(
        color: LexiconColors.bodyInk,
        height: 1.5,
      ),
      bodySmall: baseSans.bodySmall?.copyWith(
        color: LexiconColors.slateInk,
        height: 1.45,
      ),
      labelLarge: baseSans.labelLarge?.copyWith(
        color: LexiconColors.obsidianInk,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: baseSans.labelMedium?.copyWith(
        color: LexiconColors.slateInk,
        fontWeight: FontWeight.w600,
      ),
      labelSmall: baseSans.labelSmall?.copyWith(
        color: LexiconColors.slateInk,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    );

    final borderRadius14 = BorderRadius.circular(14);
    final borderRadius16 = BorderRadius.circular(16);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      extensions: const <ThemeExtension<dynamic>>[LexiconPalette.color],
      scaffoldBackgroundColor: LexiconColors.canvasParchment,
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: LexiconColors.softDivider,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: LexiconColors.cobalt,
        foregroundColor: LexiconColors.canvasParchment,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: LexiconColors.canvasParchment,
        ),
        shape: const Border(
          bottom: BorderSide(color: LexiconColors.cobaltDark),
        ),
      ),
      cardTheme: CardThemeData(
        color: LexiconColors.paperElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius16,
          side: const BorderSide(color: LexiconColors.hairlineRule),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LexiconColors.paperElevated,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: LexiconColors.placeholderInk,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: LexiconColors.slateInk,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: LexiconColors.cobalt,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: borderRadius14,
          borderSide: const BorderSide(color: LexiconColors.hairlineRule),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius14,
          borderSide: const BorderSide(color: LexiconColors.hairlineRule),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius14,
          borderSide: const BorderSide(
            color: LexiconColors.cobalt,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadius14,
          borderSide: const BorderSide(color: LexiconColors.errorCrimson),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius14,
          borderSide: const BorderSide(
            color: LexiconColors.errorCrimson,
            width: 1.5,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: LexiconColors.warmSand,
        selectedColor: LexiconColors.buttercreamActive,
        disabledColor: LexiconColors.warmSand.withValues(alpha: 0.5),
        side: const BorderSide(color: LexiconColors.hairlineRule),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
        ),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: LexiconColors.obsidianInk,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: LexiconColors.cobalt,
          fontWeight: FontWeight.w700,
        ),
        checkmarkColor: LexiconColors.cobalt,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return LexiconColors.hairlineRule;
            }
            if (states.contains(WidgetState.pressed)) {
              return LexiconColors.cobaltPressed;
            }
            if (states.contains(WidgetState.hovered)) {
              return LexiconColors.cobaltDark;
            }
            return LexiconColors.cobalt;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return LexiconColors.slateInk;
            }
            return LexiconColors.paperElevated;
          }),
          elevation: const WidgetStatePropertyAll(0),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(
            LexiconColors.obsidianInk,
          ),
          backgroundColor: const WidgetStatePropertyAll(
            LexiconColors.paperElevated,
          ),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return const BorderSide(color: LexiconColors.cobalt);
            }
            return const BorderSide(color: LexiconColors.hairlineRule);
          }),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LexiconColors.cobalt,
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return LexiconColors.cobalt;
            }
            return LexiconColors.softDivider;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return LexiconColors.paperElevated;
            }
            return LexiconColors.bodyInk;
          }),
          side: const WidgetStatePropertyAll(
            BorderSide(color: LexiconColors.hairlineRule),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: LexiconColors.cobalt,
        indicatorColor: LexiconColors.buttercreamActive,
        selectedIconTheme: const IconThemeData(
          color: LexiconColors.cobalt,
          size: 22,
        ),
        unselectedIconTheme: const IconThemeData(
          color: LexiconColors.sidebarInactive,
          size: 22,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: LexiconColors.buttercreamActive,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: LexiconColors.sidebarInactive,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: LexiconColors.cobalt,
        surfaceTintColor: Colors.transparent,
        indicatorColor: LexiconColors.buttercreamActive,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? LexiconColors.cobalt
                : LexiconColors.mobileNavInactive,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: isSelected
                ? LexiconColors.buttercreamActive
                : LexiconColors.mobileNavInactive,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            letterSpacing: 0.1,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: LexiconColors.paperElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: LexiconColors.hairlineRule),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: LexiconColors.obsidianInk,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: LexiconColors.canvasParchment,
        ),
        actionTextColor: LexiconColors.buttercreamActive,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  /// Builds the color-inverted **Dark Mode** midnight-navy editorial [ThemeData].
  static ThemeData darkMonochrome() {
    const p = LexiconPalette.monochrome;
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFF6DC83),
      onPrimary: Color(0xFF0C1838),
      primaryContainer: Color(0xFF1D2E54),
      onPrimaryContainer: Color(0xFFF7F4EE),
      secondary: Color(0xFF7DA2FF),
      onSecondary: Color(0xFF0C1838),
      secondaryContainer: Color(0xFF153528),
      onSecondaryContainer: Color(0xFF6EE7B7),
      tertiary: Color(0xFFE35B49),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFF221D11),
      onTertiaryContainer: Color(0xFFF8E8AA),
      error: Color(0xFFFF8A7A),
      onError: Color(0xFF0C1838),
      errorContainer: Color(0xFF3B191A),
      onErrorContainer: Color(0xFFFF8A7A),
      surface: Color(0xFF131F3A),
      onSurface: Color(0xFFF7F4EE),
      onSurfaceVariant: Color(0xFFA3B3D6),
      surfaceContainerLowest: Color(0xFF070D1D),
      surfaceContainerLow: Color(0xFF0B1224),
      surfaceContainer: Color(0xFF131F3A),
      surfaceContainerHigh: Color(0xFF192748),
      surfaceContainerHighest: Color(0xFF24355E),
      outline: Color(0xFF24355E),
      outlineVariant: Color(0xFF1B2B50),
      shadow: Color(0x66000000),
      scrim: Color(0x99070D1D),
      inverseSurface: Color(0xFFF7F4EE),
      onInverseSurface: Color(0xFF0C1838),
      inversePrimary: Color(0xFF18367A),
    );

    final fallbackTextTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
    ).textTheme;

    final baseSans = _useTestFallbackFonts
        ? fallbackTextTheme
        : GoogleFonts.plusJakartaSansTextTheme(fallbackTextTheme);

    final baseSerif = _useTestFallbackFonts
        ? fallbackTextTheme
        : GoogleFonts.frauncesTextTheme(baseSans);

    final textTheme = baseSans.copyWith(
      displayLarge: baseSerif.displayLarge?.copyWith(
        color: p.headingInk,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.9,
        height: 1.08,
      ),
      displayMedium: baseSerif.displayMedium?.copyWith(
        color: p.headingInk,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.6,
        height: 1.12,
      ),
      displaySmall: baseSerif.displaySmall?.copyWith(
        color: p.headingInk,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        height: 1.15,
      ),
      headlineLarge: baseSerif.headlineLarge?.copyWith(
        color: p.headingInk,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.35,
        height: 1.18,
      ),
      headlineMedium: baseSerif.headlineMedium?.copyWith(
        color: p.headingInk,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        height: 1.22,
      ),
      headlineSmall: baseSerif.headlineSmall?.copyWith(
        color: p.headingInk,
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
      titleLarge: baseSans.titleLarge?.copyWith(
        color: p.headingInk,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
      ),
      titleMedium: baseSans.titleMedium?.copyWith(
        color: p.headingInk,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: baseSans.titleSmall?.copyWith(
        color: p.headingInk,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: baseSans.bodyLarge?.copyWith(color: p.bodyInk, height: 1.55),
      bodyMedium: baseSans.bodyMedium?.copyWith(color: p.bodyInk, height: 1.5),
      bodySmall: baseSans.bodySmall?.copyWith(color: p.mutedInk, height: 1.45),
      labelLarge: baseSans.labelLarge?.copyWith(
        color: p.headingInk,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: baseSans.labelMedium?.copyWith(
        color: p.mutedInk,
        fontWeight: FontWeight.w600,
      ),
      labelSmall: baseSans.labelSmall?.copyWith(
        color: p.mutedInk,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    );

    final borderRadius14 = BorderRadius.circular(14);
    final borderRadius16 = BorderRadius.circular(16);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      extensions: const <ThemeExtension<dynamic>>[LexiconPalette.monochrome],
      scaffoldBackgroundColor: p.canvas,
      textTheme: textTheme,
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: p.sidebarBg,
        foregroundColor: p.sidebarTitle,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: p.sidebarTitle),
        shape: Border(bottom: BorderSide(color: p.sidebarDivider)),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius16,
          side: BorderSide(color: p.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        hintStyle: textTheme.bodyMedium?.copyWith(color: p.placeholderInk),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: p.mutedInk,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: p.headingInk,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: borderRadius14,
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius14,
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius14,
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadius14,
          borderSide: BorderSide(color: p.errorFg),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius14,
          borderSide: BorderSide(color: p.errorFg, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.chipSurface,
        selectedColor: p.accent,
        disabledColor: p.chipSurface.withValues(alpha: 0.5),
        side: BorderSide(color: p.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
        ),
        labelStyle: textTheme.labelMedium?.copyWith(color: p.headingInk),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: p.onAccent,
          fontWeight: FontWeight.w700,
        ),
        checkmarkColor: p.onAccent,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return p.border;
            if (states.contains(WidgetState.pressed)) return p.bodyInk;
            if (states.contains(WidgetState.hovered)) return p.accentHover;
            return p.accent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return p.mutedInk;
            return p.onAccent;
          }),
          elevation: const WidgetStatePropertyAll(0),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(p.headingInk),
          backgroundColor: WidgetStatePropertyAll(p.surface),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return BorderSide(color: p.accent);
            }
            return BorderSide(color: p.border);
          }),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.headingInk,
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return p.accent;
            return p.chipSurface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return p.onAccent;
            return p.bodyInk;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: p.border)),
          textStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: p.sidebarBg,
        indicatorColor: p.sidebarActiveBg,
        selectedIconTheme: IconThemeData(color: p.sidebarActiveFg, size: 22),
        unselectedIconTheme: IconThemeData(color: p.sidebarInactive, size: 22),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: p.sidebarActiveBg,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: p.sidebarInactive,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.sidebarBg,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.sidebarActiveBg,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? p.sidebarActiveFg : p.sidebarInactive,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: isSelected ? p.sidebarActiveBg : p.sidebarInactive,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            letterSpacing: 0.1,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFFF7F4EE),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: const Color(0xFF0C1838),
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: const Color(0xFF18367A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
