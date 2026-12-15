import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Calm identity: deep teal, pale aqua, and warm paper. Nothing in the palette
/// is red or high-contrast, because the app is opened when the body is already
/// at its loudest.
class AppColors {
  static const Color teal = Color(0xFF0F3D3E);
  static const Color tealDeep = Color(0xFF0A2B2C);
  static const Color tealSoft = Color(0xFF2C6E6B);
  static const Color aqua = Color(0xFF5FBFB0);
  static const Color sand = Color(0xFFF2EDE3);
  static const Color paper = Color(0xFFFAF7F0);
  static const Color ink = Color(0xFF12292A);
  static const Color mist = Color(0xFFCFE6E1);
}

class AppTheme {
  /// Both faces are bundled with the app, each under SIL OFL 1.1: Almarai in
  /// assets/fonts/almarai for Arabic, Noto Sans in assets/fonts/noto for
  /// English. The theme picks the face for the language on screen and keeps the
  /// other as the fallback, so a stray word in the other script still draws.
  static ThemeData build(Brightness brightness, {bool arabic = false}) {
    final dark = brightness == Brightness.dark;
    final family = arabic ? 'Almarai' : 'Noto Sans';
    final fallback = arabic ? const ['Noto Sans'] : const ['Almarai'];
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      brightness: brightness,
    ).copyWith(
      surface: dark ? AppColors.tealDeep : AppColors.paper,
      primary: dark ? AppColors.aqua : AppColors.teal,
      secondary: AppColors.tealSoft,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: family,
      scaffoldBackgroundColor: dark ? AppColors.tealDeep : AppColors.paper,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: dark
            ? const Color(0xFF14403F)
            : AppColors.sand.withValues(alpha: 0.55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: dark ? AppColors.mist : AppColors.ink,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness:
              dark ? Brightness.light : Brightness.dark,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(64),
          backgroundColor: dark ? AppColors.aqua : AppColors.teal,
          foregroundColor: dark ? AppColors.tealDeep : Colors.white,
          textStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            fontFamily: family,
            fontFamilyFallback: fallback,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 66,
        backgroundColor: dark ? const Color(0xFF103634) : AppColors.sand,
        indicatorColor: AppColors.aqua.withValues(alpha: 0.30),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          fontFamily: family,
          fontFamilyFallback: fallback,
        )),
      ),
    );
    // Large, bold, easy to read: one step per page (owner rule 2026-12-15).
    final bigText = base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium
          ?.copyWith(fontSize: 32, fontWeight: FontWeight.w800, height: 1.25),
      headlineSmall: base.textTheme.headlineSmall
          ?.copyWith(fontSize: 27, fontWeight: FontWeight.w800, height: 1.3),
      titleLarge: base.textTheme.titleLarge
          ?.copyWith(fontSize: 23, fontWeight: FontWeight.w800, height: 1.35),
      titleMedium: base.textTheme.titleMedium
          ?.copyWith(fontSize: 19, fontWeight: FontWeight.w700, height: 1.4),
      bodyLarge: base.textTheme.bodyLarge
          ?.copyWith(fontSize: 18, height: 1.55),
      bodyMedium: base.textTheme.bodyMedium
          ?.copyWith(fontSize: 16, height: 1.5),
      labelLarge: base.textTheme.labelLarge
          ?.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
    );
    return base.copyWith(
      textTheme: bigText.apply(fontFamilyFallback: fallback),
      primaryTextTheme:
          base.primaryTextTheme.apply(fontFamilyFallback: fallback),
    );
  }
}
