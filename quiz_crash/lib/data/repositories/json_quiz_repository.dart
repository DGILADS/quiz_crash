import 'dart:convert';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:quiz_crash/domain/contracts/i_quiz_repository.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';

/// Implementação JSON do [IQuizRepository].
///
/// Carrega questões de `lib/data/questions_{locale}.json` via
/// [rootBundle.loadString]. O path incomum (lib/data em vez de assets/)
/// é intencional — segue convenção do projeto. Se o array de questões
/// vier vazio (ex: locale "en"), retorna lista vazia e o jogo cai em
/// ErrorState. Valida cada questão: 4 alternativas e correctIndex 0-3.
class JsonQuizRepository implements IQuizRepository {
  /// Carrega e valida questões do JSON para o [locale] informado.
  ///
  /// O path usa `lib/data/` (não `assets/`). Questões com formato inválido
  /// (≠ 4 alternativas ou correctIndex fora de 0-3) são ignoradas com
  /// warning via print. Array vazio → lista vazia → ErrorState no jogo.
  @override
  Future<List<Question>> loadQuestions(Locale locale) async {
    // Path usa lib/data/ em vez de assets/ — convenção do projeto.
    final assetPath = 'lib/data/questions_${locale.languageCode}.json';
    final jsonString = await rootBundle.loadString(assetPath);
    final data = json.decode(jsonString) as Map<String, dynamic>;
    final questionsJson = data['questions'] as List<dynamic>;

    // Array vazio (ex: questions_en.json) faz o jogo cair em ErrorState.
    if (questionsJson.isEmpty) {
      // ignore: avoid_print
      print('Aviso: Nenhuma questão encontrada para o locale ${locale.languageCode}');
      return [];
    }

    final questions = <Question>[];
    for (final q in questionsJson) {
      try {
        final map = q as Map<String, dynamic>;
        final answers = List<String>.from(map['answers'] as List);
        // Valida que a questão tem exatamente 4 alternativas.
        if (answers.length != 4) {
          // ignore: avoid_print
          print(
            'Aviso: Questão ${map['id']} tem ${answers.length} alternativas, esperado 4. Ignorando.',
          );
          continue;
        }
        final correctIndex = map['correct_index'] as int;
        // Valida que correct_index está no intervalo 0-3.
        if (correctIndex < 0 || correctIndex > 3) {
          // ignore: avoid_print
          print(
            'Aviso: Questão ${map['id']} tem correct_index=$correctIndex, esperado 0-3. Ignorando.',
          );
          continue;
        }
        questions.add(Question.fromJson(map));
      } catch (e) {
        // ignore: avoid_print
        print('Aviso: Falha ao interpretar questão: $e');
      }
    }

    return questions;
  }

  /// Seleciona a próxima questão não-usada com dificuldade compatível com a fase.
  ///
  /// Primeiro busca por dificuldade exata (easy/medium/hard conforme fase).
  /// Se não houver, fallback para qualquer questão não-usada independente
  /// da dificuldade. Retorna null se o pool inteiro já foi usado.
  @override
  Question? next(List<Question> pool, int phase, List<String> usedIds) {
    final difficulty = _difficultyForPhase(phase);

    // Primeira tentativa: questão não-usada da dificuldade correta.
    for (final q in pool) {
      if (!usedIds.contains(q.id) && q.difficulty.name == difficulty) {
        return q;
      }
    }

    // Fallback: qualquer questão não-usada, independente de dificuldade.
    for (final q in pool) {
      if (!usedIds.contains(q.id)) return q;
    }

    return null;
  }

  /// Verifica se a resposta está correta e produz um [QuizResult].
  ///
  /// A lógica é direta: compara [selectedIndex] com [Question.correctIndex].
  /// Retorna o resultado com timestamp para cálculo de time bonus.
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

  /// Embaralha o pool de questões usando Fisher-Yates.
  ///
  /// Cria uma cópia da lista original (não modifica o input) e aplica
  /// o algoritmo Fisher-Yates para permutação aleatória uniforme.
  @override
  List<Question> shufflePool(List<Question> all) {
    final shuffled = List<Question>.from(all);
    final random = Random();
    // Fisher-Yates: percorre do fim ao início trocando com posição aleatória.
    for (int i = shuffled.length - 1; i > 0; i--) {
      final j = random.nextInt(i + 1);
      final temp = shuffled[i];
      shuffled[i] = shuffled[j];
      shuffled[j] = temp;
    }
    return shuffled;
  }

  /// Mapeia número da fase para string de dificuldade ([Difficulty.name]).
  ///
  /// Fases 1-2 → easy, 3-4 → medium, 5+ → hard.
  String _difficultyForPhase(int phase) {
    if (phase <= 2) return 'easy';
    if (phase <= 4) return 'medium';
    return 'hard';
  }
}
