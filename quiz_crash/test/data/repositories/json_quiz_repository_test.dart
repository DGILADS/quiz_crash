import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/data/repositories/json_quiz_repository.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/enums/category.dart';
import 'package:quiz_crash/domain/enums/difficulty.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late JsonQuizRepository repo;

  setUp(() {
    repo = JsonQuizRepository();
  });

  group('loadQuestions', () {
    test('Locale pt returns >= 30 questions from real asset', () async {
      // The asset is declared in pubspec.yaml and available via rootBundle
      // in the test environment after TestWidgetsFlutterBinding.ensureInitialized().
      final questions = await repo.loadQuestions(const Locale('pt'));
      expect(questions.length, greaterThanOrEqualTo(30));
    });

    test('Locale en returns >= 30 questions from real asset (now populated)',
        () async {
      final questions = await repo.loadQuestions(const Locale('en'));
      expect(questions.length, greaterThanOrEqualTo(30));
    });

    test('Locale xx throws for unavailable locale', () async {
      // An unavailable locale will cause rootBundle.loadString to throw.
      expect(
        () => repo.loadQuestions(const Locale('xx')),
        throwsA(anything),
      );
    });
  });

  group('checkAnswer', () {
    test('returns isCorrect true for correct index', () {
      final question = Question(
        id: 'q1',
        text: 'What?',
        answers: ['A', 'B', 'C', 'D'],
        correctIndex: 2,
        category: Category.astronomy,
        difficulty: Difficulty.easy,
        explanation: 'Because',
      );

      final result = repo.checkAnswer(question, 2, 1500.0);

      expect(result.isCorrect, isTrue);
      expect(result.selectedIndex, 2);
      expect(result.questionId, 'q1');
    });

    test('returns isCorrect false for wrong index', () {
      final question = Question(
        id: 'q2',
        text: 'Where?',
        answers: ['A', 'B', 'C', 'D'],
        correctIndex: 0,
        category: Category.biology,
        difficulty: Difficulty.medium,
        explanation: 'Nope',
      );

      final result = repo.checkAnswer(question, 3, 800.0);

      expect(result.isCorrect, isFalse);
      expect(result.selectedIndex, 3);
    });
  });

  group('next', () {
    test('does not return a question already in usedIds', () {
      final pool = List.generate(
        5,
        (i) => Question(
          id: 'q$i',
          text: 'Q$i?',
          answers: ['A', 'B', 'C', 'D'],
          correctIndex: 0,
          category: Category.astronomy,
          difficulty: Difficulty.easy,
          explanation: 'Exp $i',
        ),
      );

      final usedIds = ['q0', 'q1', 'q2', 'q3'];
      final result = repo.next(pool, 1, usedIds);

      expect(result, isNotNull);
      expect(result!.id, 'q4');
      expect(usedIds, isNot(contains(result.id)));
    });
  });

  group('shufflePool', () {
    test('returns all questions in a different order (or at least all present)',
        () {
      final pool = List.generate(
        30,
        (i) => Question(
          id: 'q$i',
          text: 'Q$i?',
          answers: ['A', 'B', 'C', 'D'],
          correctIndex: 0,
          category: Category.astronomy,
          difficulty: Difficulty.easy,
          explanation: 'Exp $i',
        ),
      );

      final shuffled = repo.shufflePool(pool);

      // All items present
      expect(shuffled.length, pool.length);
      for (final q in pool) {
        expect(shuffled.any((s) => s.id == q.id), isTrue);
      }
    });
  });
}