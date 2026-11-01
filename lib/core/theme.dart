import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Palette ────────────────────────────────────────────────────────────────

/// One full named-color set, shared shape between light and dark mode.
/// [AppColors.dark] and [AppColors.light] are the two concrete instances.
class AppColorPalette {
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceBright;
  final Color border;
  final Color borderLight;

  final Color primary;
  final Color primaryLight;
  final Color primaryGlow;

  final Color gold;
  final Color goldLight;
  final Color goldGlow;

  final Color teal;
  final Color tealGlow;

  final Color emerald;
  final Color emeraldGlow;

  final Color rose;
  final Color roseGlow;

  final Color violet;
  final Color violetGlow;

  final Color amber;
  final Color amberGlow;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  const AppColorPalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceBright,
    required this.border,
    required this.borderLight,
    required this.primary,
    required this.primaryLight,
    required this.primaryGlow,
    required this.gold,
    required this.goldLight,
    required this.goldGlow,
    required this.teal,
    required this.tealGlow,
    required this.emerald,
    required this.emeraldGlow,
    required this.rose,
    required this.roseGlow,
    required this.violet,
    required this.violetGlow,
    required this.amber,
    required this.amberGlow,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });
}

/// Theme-aware color lookup.
///
/// Every field here used to be `static const`. They're now getters that
/// resolve against a global mutable [Brightness] flag, set by
/// [ThemeModeNotifier] (see providers.dart) whenever the user's theme
/// preference loads or changes. This keeps every existing `AppColors.xyz`
/// call site — well over a thousand of them across the app — working
/// completely unchanged; the alternative (threading `Theme.of(context)`
/// through every access, including context-free helpers like [AppFonts]'s
/// static methods) would have required rewriting each of those call sites
/// individually for the same end result. The one thing this approach still
/// requires is dropping `const` wherever a widget tree previously embedded
/// an `AppColors.*` reference in a compile-time-constant expression, since
/// the value is no longer known at compile time.
///
/// Widgets pick up a mode change because [MilestoneOSApp] rebuilds its
/// entire subtree whenever it changes, so every build() re-reads these
/// getters with fresh values — the same effect an InheritedWidget-based
/// mechanism would give, without needing a BuildContext at every call site.
abstract final class AppColors {
  static Brightness _brightness = Brightness.dark;
  static bool get isLight => _brightness == Brightness.light;

  static void setBrightness(Brightness brightness) {
    _brightness = brightness;
  }

  static AppColorPalette get _current => isLight ? light : dark;

  // Dark mode ("Deep obsidian" — High Contrast values).
  // Interactive Accent: vibrant cyan. Focal/Alert (`gold` field, kept for
  // call-site compatibility): electric orange — used sparingly for badges
  // and alerts, not as a general accent. Secondary taxonomy colors (teal /
  // emerald / rose / violet / amber) are clean, vivid, mutually-distinct
  // hues fitting the "electric" aesthetic.
  static const dark = AppColorPalette(
    background: Color(0xFF0B0F19),
    surface: Color(0xFF111622),
    surfaceElevated: Color(0xFF171E2B),
    surfaceBright: Color(0xFF1F2737),
    border: Color(0xFF1E2636),
    borderLight: Color(0xFF283245),
    primary: Color(0xFF00D2FF),
    primaryLight: Color(0xFF66E5FF),
    primaryGlow: Color(0x3300D2FF),
    gold: Color(0xFFFF9100),
    goldLight: Color(0xFFFFB157),
    goldGlow: Color(0x33FF9100),
    teal: Color(0xFF60A5FA),
    tealGlow: Color(0x3360A5FA),
    emerald: Color(0xFF4ADE80),
    emeraldGlow: Color(0x334ADE80),
    rose: Color(0xFFFB7185),
    roseGlow: Color(0x33FB7185),
    violet: Color(0xFFC4B5FD),
    violetGlow: Color(0x33C4B5FD),
    amber: Color(0xFFFBBF24),
    amberGlow: Color(0x33FBBF24),
    textPrimary: Color(0xFFE2E8F0),
    textSecondary: Color(0xFF94A3B8),
    // Lightened from #64748B — computed contrast against background/surface/
    // surfaceElevated was 3.80-4.02:1, failing WCAG AA's 4.5:1 body-text
    // minimum. Same hue/saturation, just lighter (l 0.469 -> 0.539).
    textMuted: Color(0xFF76869D),
  );

  // Light mode ("Alabaster cream" — Cognitive Boost values).
  // Interactive Accent: deep teal. Addictive Pop (`gold` field): energetic
  // persimmon orange, reserved for XP / level / streaks / primary CTAs /
  // milestones per the 60-30-10 rule.
  static const light = AppColorPalette(
    background: Color(0xFFFAF8F5),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceBright: Color(0xFFF1ECE3),
    border: Color(0xFFE6E2DC),
    borderLight: Color(0xFFEFEBE4),
    primary: Color(0xFF0F766E),
    primaryLight: Color(0xFF14B8A6),
    primaryGlow: Color(0x1F0F766E),
    gold: Color(0xFFFF6B00),
    goldLight: Color(0xFFFF8C42),
    goldGlow: Color(0x1FFF6B00),
    teal: Color(0xFF0C5A7A),
    tealGlow: Color(0x1F0C5A7A),
    emerald: Color(0xFF0D9467),
    emeraldGlow: Color(0x1F0D9467),
    rose: Color(0xFFDC2626),
    roseGlow: Color(0x1FDC2626),
    violet: Color(0xFF6D28D9),
    violetGlow: Color(0x1F6D28D9),
    amber: Color(0xFF92400E),
    amberGlow: Color(0x1F92400E),
    textPrimary: Color(0xFF1E2229),
    textSecondary: Color(0xFF57534E),
    // Darkened from #8A8478 — computed contrast against cream/surface was
    // 3.50-3.72:1, failing WCAG AA's 4.5:1 body-text minimum (verified via
    // /impeccable audit). Same hue/saturation, just darker (l 0.506 -> 0.437),
    // now 4.51-4.78:1.
    textMuted: Color(0xFF777267),
  );

  static Color get background => _current.background;
  static Color get surface => _current.surface;
  static Color get surfaceElevated => _current.surfaceElevated;
  static Color get surfaceBright => _current.surfaceBright;
  static Color get border => _current.border;
  static Color get borderLight => _current.borderLight;

  static Color get primary => _current.primary;
  static Color get primaryLight => _current.primaryLight;
  static Color get primaryGlow => _current.primaryGlow;

  static Color get gold => _current.gold;
  static Color get goldLight => _current.goldLight;
  static Color get goldGlow => _current.goldGlow;

  static Color get teal => _current.teal;
  static Color get tealGlow => _current.tealGlow;

  static Color get emerald => _current.emerald;
  static Color get emeraldGlow => _current.emeraldGlow;

  static Color get rose => _current.rose;
  static Color get roseGlow => _current.roseGlow;

  static Color get violet => _current.violet;
  static Color get violetGlow => _current.violetGlow;

  static Color get amber => _current.amber;
  static Color get amberGlow => _current.amberGlow;

  static Color get textPrimary => _current.textPrimary;
  static Color get textSecondary => _current.textSecondary;
  static Color get textMuted => _current.textMuted;
}

abstract final class AppFonts {
  static TextStyle serif({
    required double fontSize,
    required FontWeight fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) => GoogleFonts.fraunces(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? AppColors.textPrimary,
    height: height,
    letterSpacing: letterSpacing,
    fontStyle: fontStyle,
  );

  static TextStyle sans({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) => GoogleFonts.inter(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? AppColors.textSecondary,
    height: height,
    letterSpacing: letterSpacing,
  );
}

abstract final class AppTheme {
  static ThemeData get darkTheme => _build(AppColors.dark, Brightness.dark);
  static ThemeData get lightTheme => _build(AppColors.light, Brightness.light);

  static ThemeData _build(AppColorPalette c, Brightness brightness) {
    final base = brightness == Brightness.dark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);
    final textTheme = GoogleFonts.interTextTheme(base.textTheme).copyWith(
      displayLarge: GoogleFonts.fraunces(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        color: c.textPrimary,
        letterSpacing: -0.5,
        height: 1.1,
      ),
      displayMedium: GoogleFonts.fraunces(
        fontSize: 27,
        fontWeight: FontWeight.w700,
        color: c.textPrimary,
        letterSpacing: -0.3,
        height: 1.15,
      ),
      headlineLarge: GoogleFonts.fraunces(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        color: c.textPrimary,
        height: 1.2,
      ),
      headlineMedium: GoogleFonts.fraunces(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        color: c.textPrimary,
        height: 1.25,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: c.textPrimary,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: c.textPrimary,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: c.textSecondary,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: c.textSecondary,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: c.textPrimary,
        letterSpacing: 0.5,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: c.textMuted,
        letterSpacing: 0.3,
      ),
    );

    return base.copyWith(
      colorScheme: brightness == Brightness.dark
          ? ColorScheme.dark(
              surface: c.surface,
              onSurface: c.textPrimary,
              primary: c.primary,
              onPrimary: Colors.white,
              secondary: c.teal,
              onSecondary: Colors.white,
              tertiary: c.violet,
              error: c.rose,
            )
          : ColorScheme.light(
              surface: c.surface,
              onSurface: c.textPrimary,
              primary: c.primary,
              onPrimary: Colors.white,
              secondary: c.teal,
              onSecondary: Colors.white,
              tertiary: c.violet,
              error: c.rose,
            ),
      scaffoldBackgroundColor: c.background,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: c.surfaceElevated,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceElevated,
        selectedColor: c.primaryGlow,
        side: BorderSide(color: c.border),
        labelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: c.textSecondary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.primary, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(color: c.textMuted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      dividerColor: c.border,
      dividerTheme: DividerThemeData(color: c.border, thickness: 1),
    );
  }
}
