import 'package:flutter/material.dart' show EdgeInsets;

/// Spacing tokens — all paddings/margins/gaps in the app derive from these.
class AppSpacing {
  AppSpacing._();

  // Base scale (logical pixels).
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 48;

  // Common EdgeInsets.
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: xl, vertical: lg);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(horizontal: xl, vertical: md);
  static const EdgeInsets smallButtonPadding = EdgeInsets.symmetric(horizontal: xxl, vertical: md);
  static const EdgeInsets largeButtonPadding = EdgeInsets.symmetric(horizontal: huge, vertical: 18);
  static const EdgeInsets badgePadding = EdgeInsets.symmetric(horizontal: sm, vertical: xs);
}
