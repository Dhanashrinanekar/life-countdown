import 'package:flutter/material.dart';

/// Central place for building the app's ThemeData. Named accent colors
/// (Feature 13: Themes) are exposed as [accentPresets] so Settings can let
/// the user pick one, and custom colors can be layered on top via
/// [buildTheme]'s seedColor parameter.
class AppTheme {
  AppTheme._();

  static const Map<String, Color> accentPresets = {
    'Indigo': Color(0xFF6C63FF),
    'Blue': Color(0xFF2F80ED),
    'Green': Color(0xFF27AE60),
    'Purple': Color(0xFF9B51E0),
    'Orange': Color(0xFFF2994A),
    'Black': Color(0xFF1A1A1A),
  };

  static ThemeData buildTheme({
    required Brightness brightness,
    required Color seedColor,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    final baseTextTheme = brightness == Brightness.dark
        ? Typography.whiteMountainView
        : Typography.blackMountainView;

    final textTheme = baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge?.copyWith(fontFamily: 'Roboto'),
      displayMedium: baseTextTheme.displayMedium?.copyWith(fontFamily: 'Roboto'),
      displaySmall: baseTextTheme.displaySmall?.copyWith(fontFamily: 'Roboto'),
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(fontFamily: 'Roboto'),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(fontFamily: 'Roboto'),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(fontFamily: 'Roboto'),
      titleLarge: baseTextTheme.titleLarge?.copyWith(fontFamily: 'Roboto'),
      titleMedium: baseTextTheme.titleMedium?.copyWith(fontFamily: 'Roboto'),
      titleSmall: baseTextTheme.titleSmall?.copyWith(fontFamily: 'Roboto'),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(fontFamily: 'Roboto'),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(fontFamily: 'Roboto'),
      bodySmall: baseTextTheme.bodySmall?.copyWith(fontFamily: 'Roboto'),
      labelLarge: baseTextTheme.labelLarge?.copyWith(fontFamily: 'Roboto'),
      labelMedium: baseTextTheme.labelMedium?.copyWith(fontFamily: 'Roboto'),
      labelSmall: baseTextTheme.labelSmall?.copyWith(fontFamily: 'Roboto'),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: const StadiumBorder(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        circularTrackColor: colorScheme.surfaceContainerHighest,
        linearTrackColor: colorScheme.surfaceContainerHighest,
      ),
    );
  }

  /// Smart progress color per Feature 19: color shifts based on how close
  /// to completion a percentage is. Callers can override via custom maps
  /// if the user has set their own thresholds in Settings.
  static Color smartColorForPercentage(double percentage) {
    if (percentage >= 90) return const Color(0xFF27AE60); // Green
    if (percentage >= 70) return const Color(0xFF6FCF97); // Light Green
    if (percentage >= 50) return const Color(0xFFF2C94C); // Yellow
    if (percentage >= 30) return const Color(0xFFF2994A); // Orange
    return const Color(0xFFEB5757); // Red
  }
}
