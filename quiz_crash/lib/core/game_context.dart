import 'package:flutter/cupertino.dart';
import 'package:quiz_crash/domain/contracts/i_audio_service.dart';
import 'package:quiz_crash/domain/contracts/i_auth_service.dart';
import 'package:quiz_crash/domain/contracts/i_difficulty_service.dart';
import 'package:quiz_crash/domain/contracts/i_game_result_repository.dart';
import 'package:quiz_crash/domain/contracts/i_meta_progress_service.dart';
import 'package:quiz_crash/domain/contracts/i_powerup_service.dart';
import 'package:quiz_crash/domain/contracts/i_quiz_repository.dart';
import 'package:quiz_crash/domain/contracts/i_score_service.dart';
import 'package:quiz_crash/domain/contracts/i_timer_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/question.dart';

/// Container de dependências do jogo (Service Locator manual).
///
/// Centraliza todas as dependências que os estados do jogo precisam:
/// repositório de perguntas, serviços (timer, score, difficulty, audio),
/// configuração, locale e a lista de perguntas carregadas.
///
/// Criado exclusivamente por [GameContextFactory.create] — nunca
/// instanciado diretamente. Isso garante que o contexto sempre
/// nasce com todas as dependências validadas.
class GameContext {
  // Repositório que carrega perguntas do JSON embutido no bundle.
  final IQuizRepository quizRepository;
  // Serviço de timer — controla o tempo por pergunta e por fase.
  final ITimerService timerService;
  // Serviço de pontuação — aplica fórmula com bônus e streak.
  final IScoreService scoreService;
  // Serviço de dificuldade — ajusta velocidade e tempo por fase.
  final IDifficultyService difficultyService;
  // Serviço de áudio — opcional, embrulhado em try/catch.
  final IAudioService audioService;
  // Serviço de power-ups — inventário e efeitos ativos da partida.
  final IPowerUpService powerupService;
  // Serviço de progressão meta — XP/nível, missão diária e conquistas.
  final IMetaProgressService metaProgressService;
  // Configuração do jogo carregada de game_config.json.
  final GameConfig config;
  // Locale usado para selecionar o arquivo de perguntas (pt/en).
  final Locale locale;
  // Lista de perguntas carregadas — se vazia, o jogo vai para ErrorState.
  final List<Question> questions;
  // Repositório de resultados de partidas (Hive + Supabase).
  final IGameResultRepository gameResultRepository;
  // Serviço de autenticação (Supabase Auth + Hive local).
  final IAuthService authService;

  /// Injeta todas as dependências necessárias para o jogo.
  ///
  /// Chamado apenas por [GameContextFactory.create] após validação
  /// de config e carga de perguntas.
  GameContext(
    this.quizRepository,
    this.timerService,
    this.scoreService,
    this.difficultyService,
    this.audioService,
    this.config,
    this.locale,
    this.questions,
    this.gameResultRepository,
    this.authService,
    this.powerupService,
    this.metaProgressService,
  );
}
