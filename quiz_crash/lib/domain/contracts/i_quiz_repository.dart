import 'package:flutter/cupertino.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';

/// Contrato para persistência e carregamento de questões do quiz.
///
/// Permite trocar a fonte de dados (JSON local, API remota, banco) sem
/// alterar a camada de presentation. Em testes, é stubado por
/// [MockQuizRepository] em `lib/testing/`.
///
/// A implementação real ([JsonQuizRepository]) carrega questões do
/// diretório `lib/data/` via `rootBundle.loadString()`.
abstract class IQuizRepository {
  /// Carrega todas as questões para o [locale] informado.
  ///
  /// Lança [QuizLoadException] se o arquivo não existir ou o JSON for
  /// inválido. Retorna lista vazia se o array de questões estiver vazio
  /// (caso de `questions_en.json` hoje).
  Future<List<Question>> loadQuestions(Locale locale);

  /// Retorna a próxima questão disponível do [pool], pulando as já usadas
  /// (cujos IDs estão em [usedIds]).
  ///
  /// O parâmetro [phase] permite filtrar por dificuldade da fase atual.
  /// Retorna `null` se o [pool] estiver vazio. Se todas as questões já
  /// foram usadas, cicla retornando a primeira do pool.
  Question? next(List<Question> pool, int phase, List<String> usedIds);

  /// Avalia se a resposta [selectedIndex] está correta para a [question].
  ///
  /// [timeTakenMs] é o tempo que o jogador levou para responder (em ms).
  /// Retorna um [QuizResult] com o veredito (`isCorrect`) e o timestamp.
  QuizResult checkAnswer(
      Question question, int selectedIndex, double timeTakenMs);

  /// Embaralha a lista de questões para garantir ordem aleatória a cada
  /// partida. Retorna uma nova lista — não modifica a original.
  List<Question> shufflePool(List<Question> all);
}
