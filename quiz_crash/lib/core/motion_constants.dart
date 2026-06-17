import 'package:flutter/animation.dart';

/// Motion tokens — all animation durations, intensities, curves derive from these.
class MotionConstants {
  MotionConstants._();

  // === Animation durations (milliseconds) ===
  static const int feedbackDurationMs = 800;
  static const int feedbackPopMs = 300;
  static const int feedbackFadeMs = 500;
  static const int streakScaleMs = 250;
  static const int timerBarTransitionMs = 150;
  static const int timerPulseMs = 600;
  static const int questionAppearMs = 350;
  static const int pauseFadeMs = 300;
  static const int menuFadeMs = 800;
  static const int scoreCountUpMs = 300;
  static const int gameOverCountUpMs = 1000;
  static const int phaseUpBannerMs = 1500;
  static const int resumeCountdownMs = 300;
  static const int floatingTextMs = 600;
  static const int gameOverEntranceMs = 350;
  static const int gameOverStaggerMs = 200;
  static const int loadingPulseMs = 1200;

  // Camera shake.
  static const int cameraShakeCorrectMs = 150;
  static const int cameraShakeWrongMs = 300;
  static const int cameraShakeExplosionMs = 500;
  static const int cameraShakePhaseMs = 250;

  // === Camera shake intensities (logical pixels) ===
  static const double cameraShakeCorrect = 4.0;
  static const double cameraShakeWrong = 8.0;
  static const double cameraShakeExplosion = 12.0;
  static const double cameraShakePhase = 6.0;

  // === Physics (particle + meteor) ===
  static const double particleLifetimeSeconds = 0.6;
  static const double particleMinSpeed = 60.0;
  static const double particleMaxSpeed = 180.0;
  static const double particleSize = 8.0;
  static const double meteorShakeIntensity = 10.0;
  static const int meteorShakeDurationMs = 300;

  // === Streak escalation thresholds ===
  static const int streakColorTier1 = 1;
  static const int streakColorTier2 = 2;
  static const int streakColorTier3 = 3;
  static const int streakColorTier4 = 4;
  static const int streakColorTier5 = 5;

  // === Curves ===
  // For elements appearing: easeOut (fast start, slow end) feels natural.
  // For elements disappearing: easeIn (slow start, fast end) feels natural.
  static const Curve appearCurve = Curves.easeOut;
  static const Curve disappearCurve = Curves.easeIn;
  static const Curve emphasisCurve = Curves.easeOutCubic;
  static const Curve elasticCurve = Curves.elasticOut;
  static const Curve shakeCurve = Curves.easeOut;
}
