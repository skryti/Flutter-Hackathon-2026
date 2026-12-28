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
}
