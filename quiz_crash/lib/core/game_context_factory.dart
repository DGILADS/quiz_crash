import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:quiz_crash/core/game_context.dart';
import 'package:quiz_crash/data/hive/repositories/hive_game_repository.dart';
import 'package:quiz_crash/data/hive/repositories/hive_player_repository.dart';
import 'package:quiz_crash/data/repositories/hybrid/hybrid_game_repository.dart';
import 'package:quiz_crash/data/repositories/json_quiz_repository.dart';
import 'package:quiz_crash/data/services/audio_service_impl.dart';
import 'package:hive/hive.dart' show Hive;

import 'package:quiz_crash/data/hive/hive_boxes.dart';
import 'package:quiz_crash/data/services/difficulty_service_impl.dart';
import 'package:quiz_crash/data/services/meta_progress_service_impl.dart';
import 'package:quiz_crash/data/services/powerup_service_impl.dart';
import 'package:quiz_crash/data/services/score_service_impl.dart';
import 'package:quiz_crash/data/services/timer_service_impl.dart';
import 'package:quiz_crash/data/supabase/supabase_auth_service.dart';
import 'package:quiz_crash/data/supabase/supabase_game_repository.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';

/// Fábrica que monta um [GameContext] completo e validado.
///
/// Centraliza toda a lógica de inicialização: carrega config JSON,
/// valida, carrega perguntas do locale, instancia serviços concretos,
/// repositório de persistência híbrido e serviço de autenticação.
/// Se qualquer etapa falhar, lança exceção — o jogo vai para [ErrorState].
class GameContextFactory {
  /// Cria um [GameContext] totalmente inicializado para o [locale] informado.
  ///
  /// Lança [AssertionError] se o JSON de configuração for inválido.
  /// Lança [StateError] se nenhuma pergunta puder ser carregada
  /// (ex: `questions_en.json` está vazio).
  static Future<GameContext> create(Locale locale) async {
    // 1) Carrega e valida a configuração do jogo.
    final configJson =
        await rootBundle.loadString('lib/data/game_config.json');
    final config =
        GameConfig.fromJson(json.decode(configJson) as Map<String, dynamic>);
    config.validate();

    // 2) Cria repositório e carrega perguntas do locale.
    final quizRepository = JsonQuizRepository();
    final questions = await quizRepository.loadQuestions(locale);
    if (questions.isEmpty) {
      throw StateError(
        'No questions loaded for locale ${locale.languageCode}',
      );
    }

    // 3) Instancia os serviços concretos do jogo.
    final timerService = TimerServiceImpl();
    final scoreService = ScoreServiceImpl();
    final difficultyService = DifficultyServiceImpl();
    final audioService = AudioServiceImpl();
    final powerupService = PowerUpServiceImpl(config.powerups);
    final metaProgressService = MetaProgressServiceImpl(
      HiveMetaStore(Hive.box(HiveBoxes.preferences)),
    );

    // 4) Instancia serviços de persistência e autenticação (Hive + Supabase).
    final hiveGameRepo = HiveGameRepository();
    final supabaseGameRepo = SupabaseGameRepository();
    final hivePlayerRepo = HivePlayerRepository();
    final authService = SupabaseAuthService();

    final gameResultRepository = HybridGameRepository(
      local: hiveGameRepo,
      remote: supabaseGameRepo,
      playerRepo: hivePlayerRepo,
      isAuthenticated: () async => authService.isAuthenticated,
    );

    return GameContext(
      quizRepository,
      timerService,
      scoreService,
      difficultyService,
      audioService,
      config,
      locale,
      questions,
      gameResultRepository,
      authService,
      powerupService,
      metaProgressService,
    );
  }
}
