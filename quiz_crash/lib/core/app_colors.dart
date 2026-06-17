import 'package:flutter/material.dart';

/// Color palette — all colors derive from these. Arcade/sci-fi identity.
class AppColors {
  AppColors._();

  // Brand colors.
  static const Color primary = Color(0xFF4CAF50);
  static const Color danger = Color(0xFFF44336);
  static const Color accent = Colors.cyanAccent;
  static const Color gold = Color(0xFFFFD700);

  // Surfaces.
  static const Color surface = Color(0xCC1A1A1A);
  static const Color surfaceDeep = Color(0xFF1A1A1A);
  static const Color surfaceLight = Color(0x14FFFFFF);
  static const Color timerTrack = Color(0xFF2A2A2A);

  // Text.
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;
  static const Color textMuted = Colors.white60;
  static const Color textDisabled = Colors.white24;

  // Streak.
  static const Color streakBase = Colors.orange;
  static const Color streakHot = Colors.deepOrange;
  static const Color streakMax = Color(0xFFFF1744);

  // Timer.
  static const Color timerSafe = Colors.blue;
  static const Color timerWarning = Colors.amber;
  static const Color timerDanger = Colors.red;

  // Feedback (aliases for clarity at call sites).
  static const Color correct = primary;
  static const Color wrong = danger;

  // Helpers.
  static Color withAlpha(Color c, double opacity) => c.withValues(alpha: opacity);
  static Color surfaceWithOpacity(double opacity) => surface.withValues(alpha: opacity);
}
