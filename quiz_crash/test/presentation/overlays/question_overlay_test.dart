import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/domain/enums/category.dart';
import 'package:quiz_crash/domain/enums/difficulty.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/presentation/overlays/question_overlay.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// A sample question for testing.
const _testQuestion = Question(
  id: 'test_q1',
  text: 'What is the capital of France?',
  answers: ['London', 'Paris', 'Berlin', 'Madrid'],
  correctIndex: 1,
  category: Category.biology,
  difficulty: Difficulty.easy,
  explanation: 'Paris is the capital of France.',
);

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
  // 1. Renders question text
  // =========================================================================
  testWidgets('QuestionOverlay renders question text',
      (WidgetTester tester) async {
    await tester.pumpWidget(_wrap(
      QuestionOverlay(
        question: _testQuestion,
        onAnswer: (_) {},
      ),
    ));

    // Allow the fade-in animation to complete.
    await tester.pumpAndSettle();

    expect(find.text('What is the capital of France?'), findsOneWidget);
  });

  // =========================================================================
  // 2. Renders 4 answer buttons with correct labels (prefixed A), B), C), D))
  // =========================================================================
  testWidgets('QuestionOverlay renders 4 answer buttons with prefixed labels',
      (WidgetTester tester) async {
    await tester.pumpWidget(_wrap(
      QuestionOverlay(
        question: _testQuestion,
        onAnswer: (_) {},
      ),
    ));

    await tester.pumpAndSettle();

    // Each answer button shows the prefix + answer text.
    expect(find.textContaining('A)'), findsOneWidget);
    expect(find.textContaining('B)'), findsOneWidget);
    expect(find.textContaining('C)'), findsOneWidget);
    expect(find.textContaining('D)'), findsOneWidget);

    // Verify the full label text.
    expect(find.text('A) London'), findsOneWidget);
    expect(find.text('B) Paris'), findsOneWidget);
    expect(find.text('C) Berlin'), findsOneWidget);
    expect(find.text('D) Madrid'), findsOneWidget);
  });

  // =========================================================================
  // 3. Tapping a button calls onAnswer with correct index
  // =========================================================================
  testWidgets('Tapping answer button calls onAnswer with correct index',
      (WidgetTester tester) async {
    int? selectedIndex;

    await tester.pumpWidget(_wrap(
      QuestionOverlay(
        question: _testQuestion,
        onAnswer: (index) {
          selectedIndex = index;
        },
      ),
    ));

    await tester.pumpAndSettle();

    // Tap the "B) Paris" button (index 1).
    await tester.tap(find.text('B) Paris'));
    expect(selectedIndex, equals(1));

    // Tap the "D) Madrid" button (index 3).
    await tester.tap(find.text('D) Madrid'));
    expect(selectedIndex, equals(3));

    // Tap the "A) London" button (index 0).
    await tester.tap(find.text('A) London'));
    expect(selectedIndex, equals(0));
  });
}