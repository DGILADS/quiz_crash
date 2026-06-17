import 'package:flutter/cupertino.dart';
import 'package:quiz_crash/domain/contracts/i_quiz_repository.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';
import 'package:quiz_crash/domain/enums/category.dart';
import 'package:quiz_crash/domain/enums/difficulty.dart';

/// Mock do [IQuizRepository] para testes.
///
/// Hand-written (sem mockito/mocktail). Retorna 3 questões fixas em [loadQuestions]
/// — astronomia, biologia e física — sem depender do `rootBundle` real.
/// O test pode instanciar diretamente e chamar [next], [checkAnswer] e
/// [shufflePool] para simular ciclos de pergunta, validação de resposta e
/// embaralhamento de pool.
class MockQuizRepository implements IQuizRepository {
  /// Índice interno para iteração circular do pool de questões.
  int _nextIndex = 0;

  /// Retorna uma lista fixa de 3 questões mock (astronomia, biologia, física).
  ///
  /// Ignora o parâmetro [locale] — sempre retorna as mesmas questões.
  /// Para testar cenários com lista vazia ou questões customizadas,
  /// crie uma subclasse e sobrescreva este método.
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

  /// Retorna a próxima questão não utilizada do [pool], iterando circularmente.
  ///
  /// Pula questões cujo [id] já está em [usedIds]. Se todas já foram usadas,
  /// retorna a primeira do pool para reciclar.
  /// O parâmetro [phase] é ignorado neste mock.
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
    // Todas as questões já foram usadas — recicla a primeira do pool
    return pool[0];
  }

  /// Verifica se [selectedIndex] é a resposta correta da [question].
  ///
  /// Retorna um [QuizResult] com `isCorrect = true` se o índice bater com
  /// `question.correctIndex`. Para simular comportamento customizado (ex: sempre
  /// erro), sobrescreva este método em uma subclasse.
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

  /// Embaralha uma cópia da lista [all] usando `List.shuffle()`.
  ///
  /// Retorna sempre uma nova lista; não modifica o original.
  /// Para desabilitar o shuffle nos testes (ordem fixa), sobrescreva retornando
  /// `List<Question>.from(all)` sem chamar `.shuffle()`.
  @override
  List<Question> shufflePool(List<Question> all) {
    final shuffled = List<Question>.from(all);
    shuffled.shuffle();
    return shuffled;
  }
}
