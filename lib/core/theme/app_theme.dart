import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// The app's own colours. Warm paper, plum ink, apricot light, olive calm.
/// Nothing here is red or high-contrast: the app is opened when the body is
/// already at its loudest, so the page has to be quieter than the person.
class AppPalette {
  const AppPalette({
    required this.paper,
    required this.card,
    required this.cardDeep,
    required this.ink,
    required this.inkSoft,
    required this.plum,
    required this.plumSoft,
    required this.apricot,
    required this.apricotSoft,
    required this.olive,
    required this.clay,
    required this.line,
    required this.bright,
  });

  /// The page behind everything.
  final Color paper;

  /// A raised surface: cards, sheets.
  final Color card;

  /// A surface that has to sit back: wells, dividers, quiet rows.
  final Color cardDeep;

  /// Body and heading text.
  final Color ink;

  /// Second-level text that still has to pass 4.5:1.
  final Color inkSoft;

  /// The brand colour: buttons, figures, the drawn line.
  final Color plum;

  /// A washed plum for fills behind the line.
  final Color plumSoft;

  /// The warm light in every drawing.
  final Color apricot;

  /// A wash of that light.
  final Color apricotSoft;

  /// The second calm colour, for growth and grounding.
  final Color olive;

  /// Paper texture: the third tone in the drawings.
  final Color clay;

  /// Hairlines.
  final Color line;

  /// The lightest tone, for highlights inside drawings.
  final Color bright;

  static const AppPalette light = AppPalette(
    paper: Color(0xFFF7EEE1),
    card: Color(0xFFFFFAF2),
    cardDeep: Color(0xFFF0E3D2),
    ink: Color(0xFF2E2028),
    inkSoft: Color(0xFF5B4A53),
    plum: Color(0xFF6B2F4E),
    plumSoft: Color(0xFFDCC3CE),
    apricot: Color(0xFFDE8B57),
    apricotSoft: Color(0xFFF6DCC3),
    olive: Color(0xFF6F8055),
    clay: Color(0xFFE8CDB4),
    line: Color(0xFFE2D2BD),
    bright: Color(0xFFFFFDF8),
  );

  static const AppPalette dark = AppPalette(
    paper: Color(0xFF1A1317),
    card: Color(0xFF241A20),
    cardDeep: Color(0xFF2E2229),
    ink: Color(0xFFF6EADD),
    inkSoft: Color(0xFFD3BEB6),
    plum: Color(0xFFE3A6BE),
    plumSoft: Color(0xFF4A2A3A),
    apricot: Color(0xFFE9A277),
    apricotSoft: Color(0xFF3F2A22),
    olive: Color(0xFFA9BC8B),
    clay: Color(0xFF3B2B33),
    line: Color(0xFF3A2A31),
    bright: Color(0xFF35262D),
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// One type scale for the whole app. The display face is Amiri (a serif, and a
/// Naskh in Arabic, so a heading has the same voice in both languages); the
/// reading face is Almarai in Arabic and Noto Sans in English. Serif headings
/// over sans body is the pairing; nothing in between.
class AppType {
  static const String display = 'Amiri';
  static const String sansEn = 'Noto Sans';
  static const String sansAr = 'Almarai';

  static String bodyFamily(bool arabic) => arabic ? sansAr : sansEn;

  static List<String> fallbackFor(bool arabic) =>
      arabic ? const [sansEn] : const [sansAr];

  static TextStyle display1(Color color) => TextStyle(
        fontFamily: display,
        fontSize: 44,
        height: 1.08,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle display2(Color color) => TextStyle(
        fontFamily: display,
        fontSize: 33,
        height: 1.14,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle display3(Color color) => TextStyle(
        fontFamily: display,
        fontSize: 26,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: color,
      );
}

class AppTheme {
  static ThemeData build(Brightness brightness, {bool arabic = false}) {
    final dark = brightness == Brightness.dark;
    final p = dark ? AppPalette.dark : AppPalette.light;
    final family = AppType.bodyFamily(arabic);
    final fallback = AppType.fallbackFor(arabic);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.plum,
      onPrimary: dark ? p.paper : const Color(0xFFFFF8F0),
      primaryContainer: p.plumSoft,
      onPrimaryContainer: p.ink,
      secondary: p.olive,
      onSecondary: dark ? p.paper : const Color(0xFFFFFDF6),
      secondaryContainer: p.clay,
      onSecondaryContainer: p.ink,
      tertiary: p.apricot,
      onTertiary: dark ? p.paper : const Color(0xFF3A2114),
      tertiaryContainer: p.apricotSoft,
      onTertiaryContainer: p.ink,
      error: const Color(0xFF9B3B34),
      onError: const Color(0xFFFFF7F5),
      surface: p.paper,
      onSurface: p.ink,
      surfaceContainerHighest: p.cardDeep,
      onSurfaceVariant: p.inkSoft,
      outline: p.line,
      outlineVariant: p.line,
      shadow: const Color(0x1A000000),
      scrim: const Color(0x66000000),
      inverseSurface: p.ink,
      onInverseSurface: p.paper,
      inversePrimary: p.plumSoft,
    );

    TextStyle t(TextStyle? base,
            {required double size,
            FontWeight weight = FontWeight.w400,
            double height = 1.55,
            double spacing = 0}) =>
        (base ?? const TextStyle()).copyWith(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: size,
          fontWeight: weight,
          height: height,
          letterSpacing: spacing,
          color: p.ink,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: family,
      scaffoldBackgroundColor: p.paper,
      splashFactory: InkSparkle.splashFactory,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: p.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: p.line, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: p.paper,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: AppType.display,
          fontFamilyFallback: fallback,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: p.ink,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: p.paper,
          systemNavigationBarIconBrightness:
              dark ? Brightness.light : Brightness.dark,
        ),
      ),
      dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 62),
          backgroundColor: p.plum,
          foregroundColor: dark ? p.paper : const Color(0xFFFFF8F0),
          textStyle: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            fontFamily: family,
            fontFamilyFallback: fallback,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.plum,
          textStyle: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            fontFamily: family,
            fontFamilyFallback: fallback,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.card,
        hintStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: 17,
          color: p.inkSoft,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: p.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: p.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: p.plum, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 62,
        elevation: 0,
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.plumSoft,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 23,
            color: states.contains(WidgetState.selected) ? p.plum : p.inkSoft,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12.5,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
            fontFamily: family,
            fontFamilyFallback: fallback,
            color: states.contains(WidgetState.selected) ? p.plum : p.inkSoft,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.ink,
        contentTextStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: 16,
          color: p.paper,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.plum,
        textColor: p.ink,
        titleTextStyle: t(null, size: 19, weight: FontWeight.w700, height: 1.35),
        subtitleTextStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: 15,
          height: 1.45,
          color: p.inkSoft,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.plum,
        linearTrackColor: p.plumSoft,
        linearMinHeight: 8,
      ),
    );

    final text = TextTheme(
      displayLarge: AppType.display1(p.ink),
      displayMedium: AppType.display2(p.ink),
      displaySmall: AppType.display3(p.ink),
      headlineLarge: AppType.display2(p.ink),
      headlineMedium: AppType.display3(p.ink),
      headlineSmall: t(null, size: 23, weight: FontWeight.w800, height: 1.3),
      titleLarge: t(null, size: 21, weight: FontWeight.w800, height: 1.32),
      titleMedium: t(null, size: 18, weight: FontWeight.w700, height: 1.4),
      titleSmall: t(null, size: 15.5, weight: FontWeight.w700, height: 1.4),
      bodyLarge: t(null, size: 17.5, height: 1.62),
      bodyMedium: t(null, size: 15.5, height: 1.55),
      bodySmall: t(null, size: 13.5, height: 1.5),
      labelLarge: t(null, size: 14, weight: FontWeight.w800, height: 1.2),
      labelMedium: t(null, size: 12.5, weight: FontWeight.w700, height: 1.2),
      labelSmall: t(null, size: 11.5, weight: FontWeight.w700, height: 1.3),
    ).apply(fontFamilyFallback: fallback);

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: text.apply(
        bodyColor: dark ? p.paper : const Color(0xFFFFF8F0),
        displayColor: dark ? p.paper : const Color(0xFFFFF8F0),
      ),
    );
  }
}

/// Small extensions so screens can reach the palette and the kicker style
/// without repeating theme lookups.
extension AppThemeContext on BuildContext {
  AppPalette get palette => AppPalette.of(this);

  /// A small label above a heading: letterspaced in English, plain in Arabic
  /// (letter-spacing breaks Arabic joining).
  TextStyle get kickerStyle {
    final p = palette;
    final arabic = Localizations.localeOf(this).languageCode == 'ar';
    return TextStyle(
      fontFamily: arabic ? AppType.sansAr : AppType.sansEn,
      fontSize: arabic ? 14 : 12.5,
      fontWeight: FontWeight.w800,
      letterSpacing: arabic ? 0 : 1.6,
      color: p.plum,
      height: 1.2,
    );
  }
}
