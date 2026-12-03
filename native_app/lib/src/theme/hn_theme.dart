import 'package:flutter/material.dart';

abstract final class HnColors {
  static const background = Color(0xFF050A18);
  static const surface = Color(0xFF0C1426);
  static const surfaceRaised = Color(0xFF131E32);
  static const primary = Color(0xFF20D98B);
  static const gold = Color(0xFFF5B942);
  static const text = Color(0xFFF5F7FB);
  static const muted = Color(0xFF98A3B8);
  static const outline = Color(0xFF243149);
}

abstract final class HnTheme {
  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: HnColors.primary,
      brightness: Brightness.dark,
      surface: HnColors.surface,
    ).copyWith(
      primary: HnColors.primary,
      secondary: HnColors.gold,
      surface: HnColors.surface,
      outline: HnColors.outline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: HnColors.background,
      fontFamily: 'sans-serif',
      appBarTheme: const AppBarTheme(
        backgroundColor: HnColors.background,
        foregroundColor: HnColors.text,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: HnColors.surfaceRaised,
        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide(color: HnColors.outline)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide(color: HnColors.outline)),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: HnColors.surface,
        indicatorColor: HnColors.primary.withValues(alpha: .14),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? HnColors.primary
                : HnColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      cardTheme: const CardThemeData(
        color: HnColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: HnColors.outline),
        ),
      ),
    );
  }
}

