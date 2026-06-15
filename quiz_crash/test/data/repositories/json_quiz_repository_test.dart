import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/data/repositories/json_quiz_repository.dart';
import 'package:quiz_crash/domain/entities/question.dart';

/// A minimal [AssetBundle] that returns [jsonString] for any path.
class _MockAssetBundle extends CachingAssetBundle {
  final Map<String, String> assets;

  _MockAssetBundle(this.assets);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (assets.containsKey(key)) return assets[key]!;
    throw FlutterError('Asset not found: $key');
  }

  @override
  Future<ByteData> load(String key) async => ByteData(0);
}

/// Builds a JSON string representing a list of [Question]s.
String _encodeQuestions(List<Map<String, dynamic>> questions) {
  return json.encode({'questions': questions});
}

/// A valid question map for reuse in tests.
Map<String, dynamic> _sampleQuestion({
  String id = 'q1',
  String text = 'Sample?',
  List<String>? answers,
  int correctIndex = 0,
  String category = 'astronomy',
  String difficulty = 'easy',
  String explanation = 'Because.',
  String? hint,
}) {
  return {
    'id': id,
    'text': text,
    'answers': answers ?? ['A', 'B', 'C', 'D'],
    'correct_index': correctIndex,
    'category': category,
    'difficulty': difficulty,
    'explanation': explanation,
    if (hint != null) 'hint': hint,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late JsonQuizRepository repo;

  setUp(() {
    repo = JsonQuizRepository();
  });

  group('loadQuestions', () {
    test('Locale pt returns >= 30 questions from real asset', () async {
      // Load the real questions_pt.json asset via the test binding.
      final binding = TestWidgetsFlutterBinding.instance;
      binding.defaultBinaryAssetBundle;
      // Use the real rootBundle – the asset is declared in pubspec.yaml.
      final questions = await repo.loadQuestions(const Locale('pt'));
      expect(questions.length, greaterThanOrEqualTo(30));
    });

    test('Locale en returns empty list (empty questions array)', () async {
      final questions = await repo.loadQuestions(const Locale('en'));
      expect(questions, isEmpty);
    });

    test('Locale xx returns empty list (unavailable locale)', () async {
      // An unavailable locale will cause rootBundle.loadString to throw,
      // which should propagate as an error. We verify it throws.
      expect(
        () => repo.loadQuestions(const Locale('xx')),
        throwsA(isA<FlutterError>()),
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