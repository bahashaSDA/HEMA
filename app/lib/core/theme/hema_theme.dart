import 'package:flutter/material.dart';

import 'hema_colors.dart';

/// Builds the app theme from the Hema palette. Inter for reading (as in the
/// Bahasha fruit screens), Quicksand for the large friendly headings.
class HemaTheme {
  HemaTheme._();

  static const String body = 'Inter';
  static const String display = 'Quicksand';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: HemaColors.indigo,
      primary: HemaColors.indigo,
      secondary: HemaColors.teal,
      tertiary: HemaColors.gold,
      surface: HemaColors.surface,
      error: HemaColors.danger,
      brightness: Brightness.light,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: body,
      scaffoldBackgroundColor: HemaColors.canvas,
      splashFactory: InkSparkle.splashFactory,
    );

    final text = base.textTheme.apply(bodyColor: HemaColors.ink, displayColor: HemaColors.ink);

    return base.copyWith(
      textTheme: text.copyWith(
        headlineLarge: text.headlineLarge?.copyWith(fontFamily: display, fontWeight: FontWeight.w600),
        headlineMedium: text.headlineMedium?.copyWith(fontFamily: display, fontWeight: FontWeight.w600),
        headlineSmall: text.headlineSmall?.copyWith(fontFamily: display, fontWeight: FontWeight.w600),
        titleLarge: text.titleLarge?.copyWith(fontFamily: display, fontWeight: FontWeight.w600),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w500),
        bodyLarge: text.bodyLarge?.copyWith(fontSize: 17, height: 1.4),
        bodyMedium: text.bodyMedium?.copyWith(fontSize: 15, height: 1.4),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: HemaColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: display, fontSize: 24, fontWeight: FontWeight.w600, color: HemaColors.ink),
      ),
      cardTheme: CardThemeData(
        color: HemaColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: HemaColors.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: HemaColors.indigo,
          foregroundColor: Colors.white,
          // Large tap targets for low-end phones and older hands.
          minimumSize: const Size.fromHeight(56),
          textStyle: const TextStyle(fontFamily: body, fontSize: 17, fontWeight: FontWeight.w500),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: HemaColors.indigo,
          minimumSize: const Size.fromHeight(56),
          side: const BorderSide(color: HemaColors.indigo, width: 1.4),
          textStyle: const TextStyle(fontFamily: body, fontSize: 17, fontWeight: FontWeight.w500),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: HemaColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: HemaColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: HemaColors.indigo, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: HemaColors.panelGreen,
        height: 72,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontFamily: body, fontSize: 12, fontWeight: FontWeight.w500, color: HemaColors.ink),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: HemaColors.panelGreen,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        labelStyle: const TextStyle(fontFamily: body, color: HemaColors.ink, fontSize: 13),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
