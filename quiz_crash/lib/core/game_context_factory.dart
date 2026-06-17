import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:quiz_crash/core/game_context.dart';
import 'package:quiz_crash/data/repositories/json_quiz_repository.dart';
import 'package:quiz_crash/data/services/audio_service_impl.dart';
import 'package:quiz_crash/data/services/difficulty_service_impl.dart';
import 'package:quiz_crash/data/services/score_service_impl.dart';
import 'package:quiz_crash/data/services/timer_service_impl.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';

/// Fábrica que monta um [GameContext] completo e validado.
///
/// Centraliza toda a lógica de inicialização: carrega config JSON,
/// valida, carrega perguntas do locale, instancia serviços concretos.
/// Se qualquer etapa falhar, lança exceção — o jogo vai para [ErrorState].
class GameContextFactory {
  /// Cria um [GameContext] totalmente inicializado para o [locale] informado.
  ///
  /// Lança [AssertionError] se o JSON de configuração for inválido.
  /// Lança [StateError] se nenhuma pergunta puder ser carregada
  /// (ex: `questions_en.json` está vazio).
  static Future<GameContext> create(Locale locale) async {
    // 1) Carrega e valida a configuração do jogo.
    //    O validate() usa asserts — em release mode falha silenciosamente,
    //    por isso a factory é usada apenas em dev/test controlado.
    final configJson =
        await rootBundle.loadString('lib/data/game_config.json');
    final config =
        GameConfig.fromJson(json.decode(configJson) as Map<String, dynamic>);
    config.validate();

    // 2) Cria repositório e carrega perguntas do locale.
    //    Se o array de perguntas estiver vazio (ex: questions_en.json),
    //    lança StateError para forçar o jogo a ir para ErrorState.
    final quizRepository = JsonQuizRepository();
    final questions = await quizRepository.loadQuestions(locale);
    if (questions.isEmpty) {
      throw StateError(
        'No questions loaded for locale ${locale.languageCode}',
      );
    }

    // 3) Instancia os serviços concretos.
    //    Cada implementação está em data/services/ e implementa
    //    uma interface em domain/contracts/.
    final timerService = TimerServiceImpl();
    final scoreService = ScoreServiceImpl();
    final difficultyService = DifficultyServiceImpl();
    final audioService = AudioServiceImpl();

    return GameContext(
      quizRepository,
      timerService,
      scoreService,
      difficultyService,
      audioService,
      config,
      locale,
      questions,
    );
  }
}
