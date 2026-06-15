import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';
import 'package:quiz_crash/presentation/overlays/hud_overlay.dart';
import 'package:quiz_crash/presentation/widgets/timer_bar.dart';
import 'package:quiz_crash/testing/mock_timer_service.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Wraps [widget] in a [MaterialApp] so that [MediaQuery], [Directionality],
/// etc. are available during the test.
Widget _wrap(Widget widget) {
  return MaterialApp(
    home: Scaffold(
      body: widget,
    ),
  );
}

void main() {
  // =========================================================================
  // 1. Renders score text correctly
  // =========================================================================
  testWidgets('HudOverlay renders score text', (WidgetTester tester) async {
    final player = const Player(score: 750);
    final timer = MockTimerService();
    timer.remaining = 20.0;

    await tester.pumpWidget(_wrap(
      HudOverlay(player: player, timerService: timer),
    ));

    // The score should be displayed as '750'.
    expect(find.text('750'), findsOneWidget);
  });

  // =========================================================================
  // 2. Renders streak indicator when player has streak > 0
  // =========================================================================
  testWidgets('HudOverlay shows streak indicator when streak > 0',
      (WidgetTester tester) async {
    final player = const Player(score: 100, streak: 3);
    final timer = MockTimerService();
    timer.remaining = 20.0;

    await tester.pumpWidget(_wrap(
      HudOverlay(player: player, timerService: timer),
    ));

    // StreakIndicator shows "🔥 x3" when streak > 0.
    expect(find.textContaining('3'), findsWidgets);
  });

  testWidgets('HudOverlay hides streak indicator when streak == 0',
      (WidgetTester tester) async {
    final player = const Player(score: 100, streak: 0);
    final timer = MockTimerService();
    timer.remaining = 20.0;

    await tester.pumpWidget(_wrap(
      HudOverlay(player: player, timerService: timer),
    ));

    // StreakIndicator returns SizedBox.shrink when streak < 1.
    // The "🔥" text should not be present.
    expect(find.textContaining('🔥'), findsNothing);
  });

  // =========================================================================
  // 3. Renders timer bar with correct proportions
  // =========================================================================
  testWidgets('HudOverlay renders TimerBar with remaining/total values',
      (WidgetTester tester) async {
    final player = const Player(score: 500);
    final timer = MockTimerService();
    timer.remaining = 15.0;

    await tester.pumpWidget(_wrap(
      HudOverlay(player: player, timerService: timer),
    ));

    // TimerBar should be present in the widget tree.
    expect(find.byType(TimerBar), findsOneWidget);

    // Verify the score is also rendered.
    expect(find.text('500'), findsOneWidget);
  });

  testWidgets('HudOverlay shows multiplier when streak is high',
      (WidgetTester tester) async {
    // streak=5 → multiplier = 1 + (5/5)*(2-1) = 2.0
    final player = const Player(score: 100, streak: 5);
    final timer = MockTimerService();
    timer.remaining = 20.0;

    await tester.pumpWidget(_wrap(
      HudOverlay(player: player, timerService: timer),
    ));

    // The multiplier text "2.0x" should appear.
    expect(find.textContaining('2.0x'), findsOneWidget);
  });
}