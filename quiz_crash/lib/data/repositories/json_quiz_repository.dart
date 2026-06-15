import 'dart:convert';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:quiz_crash/domain/contracts/i_quiz_repository.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';

class JsonQuizRepository implements IQuizRepository {
  @override
  Future<List<Question>> loadQuestions(Locale locale) async {
    final assetPath = 'lib/data/questions_${locale.languageCode}.json';
    final jsonString = await rootBundle.loadString(assetPath);
    final data = json.decode(jsonString) as Map<String, dynamic>;
    final questionsJson = data['questions'] as List<dynamic>;

    if (questionsJson.isEmpty) {
      // ignore: avoid_print
      print('Warning: No questions found for locale ${locale.languageCode}');
      return [];
    }

    final questions = <Question>[];
    for (final q in questionsJson) {
      try {
        final map = q as Map<String, dynamic>;
        final answers = List<String>.from(map['answers'] as List);
        if (answers.length != 4) {
          // ignore: avoid_print
          print(
            'Warning: Question ${map['id']} has ${answers.length} answers, expected 4. Skipping.',
          );
          continue;
        }
        final correctIndex = map['correct_index'] as int;
        if (correctIndex < 0 || correctIndex > 3) {
          // ignore: avoid_print
          print(
            'Warning: Question ${map['id']} has correct_index=$correctIndex, expected 0-3. Skipping.',
          );
          continue;
        }
        questions.add(Question.fromJson(map));
      } catch (e) {
        // ignore: avoid_print
        print('Warning: Failed to parse question: $e');
      }
    }

    return questions;
  }

  @override
  Question? next(List<Question> pool, int phase, List<String> usedIds) {
    final difficulty = _difficultyForPhase(phase);

    for (final q in pool) {
      if (!usedIds.contains(q.id) && q.difficulty.name == difficulty) {
        return q;
      }
    }

    // Fallback: any unused question
    for (final q in pool) {
      if (!usedIds.contains(q.id)) return q;
    }

    return null;
  }

  @override
  QuizResult checkAnswer(
    Question question,
    int selectedIndex,
    double timeTakenMs,
  ) {
    return QuizResult(
      question.id,
      selectedIndex,
      selectedIndex == question.correctIndex,
      timeTakenMs,
    );
  }

  @override
  List<Question> shufflePool(List<Question> all) {
    final shuffled = List<Question>.from(all);
    final random = Random();
    for (int i = shuffled.length - 1; i > 0; i--) {
      final j = random.nextInt(i + 1);
      final temp = shuffled[i];
      shuffled[i] = shuffled[j];
      shuffled[j] = temp;
    }
    return shuffled;
  }

  /// Maps phase number to a difficulty string matching [Difficulty.name].
  String _difficultyForPhase(int phase) {
    if (phase <= 2) return 'easy';
    if (phase <= 4) return 'medium';
    return 'hard';
  }
}
