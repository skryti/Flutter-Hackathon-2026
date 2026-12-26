import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Lexicon Atelier" color palette — light editorial ink & warm parchment.
abstract final class LexiconColors {
  static const Color canvasParchment = Color(0xFFF7F3EB);
  static const Color paperElevated = Color(0xFFFFFDF8);
  static const Color warmSand = Color(0xFFEFE8DA);
  static const Color obsidianInk = Color(0xFF16161A);
  static const Color slateInk = Color(0xFF55535E);
  static const Color terracotta = Color(0xFFC84B31);
  static const Color emeraldSage = Color(0xFF2D6A4F);
  static const Color antiqueBrass = Color(0xFFB8860B);
  static const Color hairlineRule = Color(0xFFE2D9C8);
  static const Color errorCrimson = Color(0xFFA62639);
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

  /// Builds the cohesive light editorial [ThemeData] for Wordkeep.
  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: LexiconColors.terracotta,
      onPrimary: LexiconColors.paperElevated,
      primaryContainer: Color(0xFFF6DFD8),
      onPrimaryContainer: Color(0xFF5D1D10),
      secondary: LexiconColors.emeraldSage,
      onSecondary: LexiconColors.paperElevated,
      secondaryContainer: Color(0xFFDCEBE3),
      onSecondaryContainer: Color(0xFF133827),
      tertiary: LexiconColors.antiqueBrass,
      onTertiary: LexiconColors.paperElevated,
      tertiaryContainer: Color(0xFFF5ECCF),
      onTertiaryContainer: Color(0xFF4D3802),
      error: LexiconColors.errorCrimson,
      onError: LexiconColors.paperElevated,
      errorContainer: Color(0xFFF7DCDF),
      onErrorContainer: Color(0xFF5A0F1B),
      surface: LexiconColors.paperElevated,
      onSurface: LexiconColors.obsidianInk,
      onSurfaceVariant: LexiconColors.slateInk,
      surfaceContainerLowest: LexiconColors.paperElevated,
      surfaceContainerLow: LexiconColors.canvasParchment,
      surfaceContainer: LexiconColors.warmSand,
      surfaceContainerHigh: Color(0xFFE8DFCE),
      surfaceContainerHighest: Color(0xFFE1D7C4),
      outline: LexiconColors.hairlineRule,
      outlineVariant: LexiconColors.hairlineRule,
      shadow: Color(0x1F16161A),
      scrim: Color(0x6616161A),
      inverseSurface: LexiconColors.obsidianInk,
      onInverseSurface: LexiconColors.paperElevated,
      inversePrimary: Color(0xFFF29A86),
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
        color: LexiconColors.obsidianInk,
        height: 1.55,
      ),
      bodyMedium: baseSans.bodyMedium?.copyWith(
        color: LexiconColors.obsidianInk,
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
        color: LexiconColors.hairlineRule,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: LexiconColors.canvasParchment,
        foregroundColor: LexiconColors.obsidianInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
        shape: const Border(
          bottom: BorderSide(color: LexiconColors.hairlineRule),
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
          color: LexiconColors.slateInk,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: LexiconColors.slateInk,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: LexiconColors.terracotta,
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
            color: LexiconColors.terracotta,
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
        selectedColor: LexiconColors.terracotta.withValues(alpha: 0.14),
        disabledColor: LexiconColors.warmSand.withValues(alpha: 0.5),
        side: const BorderSide(color: LexiconColors.hairlineRule),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
        ),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: LexiconColors.obsidianInk,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: LexiconColors.terracotta,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LexiconColors.terracotta,
          foregroundColor: LexiconColors.paperElevated,
          disabledBackgroundColor: LexiconColors.hairlineRule,
          disabledForegroundColor: LexiconColors.slateInk,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LexiconColors.obsidianInk,
          side: const BorderSide(color: LexiconColors.hairlineRule),
          backgroundColor: LexiconColors.paperElevated,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LexiconColors.terracotta,
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: LexiconColors.paperElevated,
        indicatorColor: LexiconColors.terracotta.withValues(alpha: 0.13),
        selectedIconTheme: const IconThemeData(
          color: LexiconColors.terracotta,
          size: 22,
        ),
        unselectedIconTheme: const IconThemeData(
          color: LexiconColors.slateInk,
          size: 22,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: LexiconColors.terracotta,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: LexiconColors.slateInk,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: LexiconColors.paperElevated,
        surfaceTintColor: Colors.transparent,
        indicatorColor: LexiconColors.terracotta.withValues(alpha: 0.13),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? LexiconColors.terracotta
                : LexiconColors.slateInk,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: isSelected
                ? LexiconColors.terracotta
                : LexiconColors.slateInk,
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
          color: LexiconColors.paperElevated,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
