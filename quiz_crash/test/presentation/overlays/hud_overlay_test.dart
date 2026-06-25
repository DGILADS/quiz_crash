import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/presentation/overlays/hud_overlay.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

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

    await tester.pumpWidget(_wrap(
      HudOverlay(player: player),
    ));

    expect(find.text('750'), findsOneWidget);
  });

  // =========================================================================
  // 2. Renders streak indicator when player has streak > 0
  // =========================================================================
  testWidgets('HudOverlay shows streak indicator when streak > 0',
      (WidgetTester tester) async {
    final player = const Player(score: 100, streak: 3);

    await tester.pumpWidget(_wrap(
      HudOverlay(player: player),
    ));

    expect(find.textContaining('3'), findsWidgets);
  });

  testWidgets('HudOverlay hides streak indicator when streak == 0',
      (WidgetTester tester) async {
    final player = const Player(score: 100, streak: 0);

    await tester.pumpWidget(_wrap(
      HudOverlay(player: player),
    ));

    expect(find.textContaining('🔥'), findsNothing);
  });

  // =========================================================================
  // 3. Renders 5 heart slots (Opacity widgets) for lives display
  // =========================================================================
  testWidgets('HudOverlay renders 5 heart slots', (WidgetTester tester) async {
    final player = const Player(score: 500);

    await tester.pumpWidget(_wrap(
      HudOverlay(player: player, phaseErrors: 0),
    ));

    // Each heart is wrapped in an Opacity widget (5 hearts total).
    final opacities = tester.widgetList<Opacity>(find.byType(Opacity)).toList();
    expect(opacities.length, 5);

    // All hearts should be fully visible at 0 errors.
    expect(opacities.every((o) => o.opacity == 1.0), isTrue);
  });

  testWidgets('HudOverlay dims hearts for each error',
      (WidgetTester tester) async {
    final player = const Player(score: 500);

    await tester.pumpWidget(_wrap(
      HudOverlay(player: player, phaseErrors: 2),
    ));

    final opacities = tester.widgetList<Opacity>(find.byType(Opacity)).toList();
    expect(opacities.length, 5);

    final alive = opacities.where((o) => o.opacity == 1.0).length;
    final dead = opacities.where((o) => o.opacity < 0.5).length;
    expect(alive, 3);
    expect(dead, 2);
  });

  testWidgets('HudOverlay shows multiplier when streak is high',
      (WidgetTester tester) async {
    // O multiplicador efetivo (streak × fase) é calculado pelos serviços
    // reais e passado como prop. Aqui simulamos streak 5 na fase 1 → 3.0×.
    final player = const Player(score: 100, streak: 5);

    await tester.pumpWidget(_wrap(
      HudOverlay(player: player, multiplier: 3.0),
    ));

    expect(find.textContaining('3.0x'), findsOneWidget);
  });
}
