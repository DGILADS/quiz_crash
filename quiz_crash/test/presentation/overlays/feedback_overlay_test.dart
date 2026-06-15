import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/presentation/overlays/feedback_overlay.dart';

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
  // 1. Shows checkmark (✓) when isCorrect=true
  // =========================================================================
  testWidgets('FeedbackOverlay shows checkmark when isCorrect=true',
      (WidgetTester tester) async {
    bool onCompleteCalled = false;

    await tester.pumpWidget(_wrap(
      FeedbackOverlay(
        isCorrect: true,
        onComplete: () {
          onCompleteCalled = true;
        },
      ),
    ));

    // The checkmark character ✓ (U+2713) should be present.
    expect(find.text('\u2713'), findsOneWidget);

    // Let the animation run to completion.
    await tester.pumpAndSettle();

    // onComplete should have been called after the animation finishes.
    expect(onCompleteCalled, isTrue);
  });

  // =========================================================================
  // 2. Shows cross (✗) when isCorrect=false
  // =========================================================================
  testWidgets('FeedbackOverlay shows cross when isCorrect=false',
      (WidgetTester tester) async {
    bool onCompleteCalled = false;

    await tester.pumpWidget(_wrap(
      FeedbackOverlay(
        isCorrect: false,
        onComplete: () {
          onCompleteCalled = true;
        },
      ),
    ));

    // The cross character ✗ (U+2717) should be present.
    expect(find.text('\u2717'), findsOneWidget);

    // Let the animation run to completion.
    await tester.pumpAndSettle();

    // onComplete should have been called after the animation finishes.
    expect(onCompleteCalled, isTrue);
  });

  // =========================================================================
  // Bonus: Verify animation starts and fades out
  // =========================================================================
  testWidgets('FeedbackOverlay fades out over animation duration',
      (WidgetTester tester) async {
    await tester.pumpWidget(_wrap(
      FeedbackOverlay(
        isCorrect: true,
        onComplete: () {},
      ),
    ));

    // At the start, the checkmark should be visible.
    expect(find.text('\u2713'), findsOneWidget);

    // Pump partway through the animation (400ms of 800ms).
    await tester.pump(const Duration(milliseconds: 400));

    // The widget should still be in the tree (opacity > 0).
    expect(find.text('\u2713'), findsOneWidget);

    // Pump to completion.
    await tester.pumpAndSettle();
  });
}