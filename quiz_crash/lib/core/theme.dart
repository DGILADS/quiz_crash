import 'package:flutter/material.dart';

/// Custom dark theme for Quiz Crash.
///
/// Font usage:
///   - **Inter** (default): menus, instructions, dialogs, body text.
///   - **Orbitron**: titles, HUD, score, prominent game text.
///   - **JetBrains Mono**: registered for future debug overlay / counters.
class QuizCrashTheme {
  QuizCrashTheme._();

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Inter',
      textTheme: TextTheme(
        // Titles (Orbitron Bold)
        displayLarge: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 48,
          letterSpacing: 4,
          color: Colors.white,
        ),
        displayMedium: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 42,
          letterSpacing: 3,
          color: Colors.white,
        ),
        displaySmall: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 40,
          color: Colors.white,
        ),

        // HUD / score (Orbitron Bold, tabular figures for numbers)
        headlineLarge: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 48,
          fontFeatures: [FontFeature.tabularFigures()],
          color: Colors.amber,
        ),
        headlineMedium: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 28,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        headlineSmall: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 24,
          fontFeatures: [FontFeature.tabularFigures()],
          color: Colors.white,
        ),

        // Button labels (Inter SemiBold)
        labelLarge: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 24,
          color: Colors.white,
        ),
        labelMedium: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 20,
          color: Colors.white,
        ),
        labelSmall: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 18,
          color: Colors.white,
        ),

        // Body / instructions (Inter Regular)
        bodyLarge: const TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: 20,
          color: Colors.white,
        ),
        bodyMedium: const TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: 18,
          color: Colors.white,
        ),
        bodySmall: const TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: 14,
          color: Colors.white70,
        ),

        // Labels / chips (Inter)
        titleMedium: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 20,
          color: Colors.white70,
        ),
        titleSmall: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: Colors.white,
        ),
      ),
    );
  }
}
