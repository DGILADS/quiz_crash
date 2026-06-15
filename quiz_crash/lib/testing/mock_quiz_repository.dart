import 'package:flutter/cupertino.dart';
import 'package:quiz_crash/domain/contracts/i_quiz_repository.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';
import 'package:quiz_crash/domain/enums/category.dart';
import 'package:quiz_crash/domain/enums/difficulty.dart';

class MockQuizRepository implements IQuizRepository {
  int _nextIndex = 0;

  @override
  Future<List<Question>> loadQuestions(Locale locale) async {
    return [
      Question(
        id: 'mock_1',
        text: 'Qual é o maior planeta do sistema solar?',
        answers: ['Terra', 'Júpiter', 'Saturno', 'Netuno'],
        correctIndex: 1,
        category: Category.astronomy,
        difficulty: Difficulty.easy,
        explanation: 'Júpiter é o maior planeta do sistema solar.',
      ),
      Question(
        id: 'mock_2',
        text: 'Qual é o símbolo químico da água?',
        answers: ['H2O', 'CO2', 'NaCl', 'O2'],
        correctIndex: 0,
        category: Category.biology,
        difficulty: Difficulty.easy,
        explanation: 'H2O é a fórmula química da água.',
      ),
      Question(
        id: 'mock_3',
        text: 'Qual é a velocidade da luz no vácuo?',
        answers: [
          '300.000 km/s',
          '150.000 km/s',
          '500.000 km/s',
          '100.000 km/s',
        ],
        correctIndex: 0,
        category: Category.physics,
        difficulty: Difficulty.medium,
        explanation: 'A luz viaja a aproximadamente 300.000 km/s no vácuo.',
      ),
    ];
  }

  @override
  Question? next(List<Question> pool, int phase, List<String> usedIds) {
    if (pool.isEmpty) return null;

    for (int i = 0; i < pool.length; i++) {
      final q = pool[(_nextIndex + i) % pool.length];
      if (!usedIds.contains(q.id)) {
        _nextIndex = (_nextIndex + i + 1) % pool.length;
        return q;
      }
    }
    // All questions used — return first one to cycle
    return pool[0];
  }

  @override
  QuizResult checkAnswer(
      Question question, int selectedIndex, double timeTakenMs) {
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
    shuffled.shuffle();
    return shuffled;
  }
}
