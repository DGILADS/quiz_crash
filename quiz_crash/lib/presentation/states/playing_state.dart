import 'dart:async' show Timer;
import 'dart:math' show Random;
import 'dart:ui' show Color;

import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:quiz_crash/core/app_colors.dart' show AppColors;
import 'package:quiz_crash/core/constants.dart'
    show EarthConstants, MeteorConstants;
import 'package:quiz_crash/core/motion_constants.dart' show MotionConstants;
import 'package:quiz_crash/domain/entities/meteor.dart' show Meteor;
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/entities/question.dart' show Question;
import 'package:quiz_crash/domain/entities/quiz_result.dart' show QuizResult;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/domain/enums/power_up_type.dart'
    show PowerUpTypeInfo;
import 'package:quiz_crash/presentation/game/components/meteor_component.dart'
    show MeteorComponent;
import 'package:quiz_crash/presentation/game/components/particle_component.dart'
    show ParticleComponent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/states/i_game_state.dart'
    show IGameState;

/// Estado principal de gameplay — gerencia a partida em andamento.
///
/// Controla: jogador, pool de perguntas, temporizador da fase, meteoro
/// caindo, partículas de feedback e fluxo de respostas (certo/errado).
///
/// Consome: [GameEvent.pause], [GameEvent.gameOver] (timer esgotado),
///          [GameEvent.answerSelected] (processado internamente).
/// Emite: [GameEvent.gameOver] (ao esgotar o tempo da fase),
///        [GameEvent.phaseUp] (ao avançar de fase).
/// Transições: Playing → Paused (pause), Playing → GameOver (gameOver).
///
/// Overlays gerenciados:
///   - Hud: pontuação, fase, timer, streak.
///   - Question: pergunta atual com botões de alternativa.
///   - Feedback: indicação visual de acerto/erro (exibido por ~1.2s).
///
/// O estado NÃO é reinstanciado ao sair da pausa — a máquina de estados
/// restaura o [PlayingState] salvo em [_savedPlayingState] sem chamar
/// [enter] novamente, preservando a partida em andamento.
class PlayingState implements IGameState {
  Player player = Player();
  List<Question> questionPool = [];
  List<String> usedQuestionIds = [];
  Question? currentQuestion;

  /// Índice da alternativa selecionada pelo jogador, ou `null` antes da
  /// primeira resposta. Usado pelo overlay de feedback para destacar a
  /// escolha do jogador.
  int? lastSelectedIndex;

  /// Índice da resposta correta da pergunta mais recente.
  /// Usado pelo overlay de feedback para revelar a resposta certa.
  int? lastCorrectIndex;

  /// Se a última resposta foi correta. Usado pelo overlay de feedback
  /// para definir a cor (verde = acerto, vermelho = erro).
  bool? lastWasCorrect;

  MeteorComponent? _meteorComponent;
  ParticleComponent? _particleComponent;

  /// Gerador aleatório para a concessão de power-ups a cada acerto.
  final Random _rng = Random();

  /// Maior streak atingido na partida — capturado pela progressão meta.
  int _maxStreak = 0;

  /// Timestamp (ms) de quando a pergunta atual foi exibida.
  /// Usado para calcular o tempo de resposta no [QuizResult].
  double _questionStartMs = 0;

  /// Se o overlay de feedback está visível no momento.
  bool _feedbackActive = false;

  /// Timer que descarta o overlay de feedback e carrega próxima pergunta
  /// após ~1.2s. Cancelado em [exit] para evitar execução após a saída do
  /// estado, prevenindo conflitos com a árvore de widgets durante transições.
  Timer? _scheduledTimer;

  /// Acumulador para controlar o som de tick a cada 1s na zona de warning.
  /// Inicializado em -5 para garantir que o primeiro tick toque imediatamente
  /// ao entrar na zona de warning (timer < 5s).
  double _lastTickTime = -5;

  /// Contador de erros cometidos na fase atual.
  /// Quando atinge 5, a partida é encerrada com game over.
  /// Resetado a cada avanço de fase.
  int _phaseErrors = 0;

  /// Acesso público ao contador de erros da fase atual.
  /// Usado pelo HudOverlay para exibir a barra de progresso de erros.
  int get phaseErrors => _phaseErrors;

  /// Guard one-shot: garante que gameOver seja emitido no bus no máximo
  /// uma vez por instância de PlayingState.
  ///
  /// Necessário porque update() é chamado a cada frame, e tanto o check
  /// de timer expirado quanto o check de 5 erros podem continuar sendo
  /// verdadeiros em frames subsequentes enquanto a transição de estado
  /// (diferida para addPostFrameCallback) ainda não executou.
  bool _gameOverEmitted = false;

  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('PlayingState entered');

    // Limpa overlays não-essenciais que podem ter sobrado de navegação
    // anterior (ex: perfil/login abertos no menu e não fechados antes
    // de iniciar a partida). hideOverlay é seguro se o overlay não
    // existir (Set.remove no-op).
    game.hideOverlay(QuizCrashGame.overlayMenu);
    game.hideOverlay(QuizCrashGame.overlayProfile);
    game.hideOverlay(QuizCrashGame.overlayLogin);
    game.hideOverlay(QuizCrashGame.overlayInstructions);

    final ctx = game.context!;

    // Reinicia o estado do jogador para uma nova partida.
    player = Player();
    questionPool = ctx.quizRepository.shufflePool(ctx.questions);
    usedQuestionIds = [];

    // Limpa inventário e efeitos de power-up da partida anterior.
    ctx.powerupService.reset();

    // Registra o timestamp de início da partida.
    game.gameStartMs = DateTime.now().millisecondsSinceEpoch.toDouble();

    // Configura o temporizador com o tempo padrão da fase inicial.
    final phase = ctx.difficultyService.currentPhase(player, ctx.config);
    ctx.timerService.reset(_defaultPhaseTimeSeconds(phase.number));
    game.earthComponent?.changeToSprite(phase.sprite);

    // Adiciona o sistema de partículas (persiste durante toda a partida).
    _particleComponent = ParticleComponent();
    game.add(_particleComponent!);

    // Troca para a trilha de gameplay (em loop).
    ctx.audioService.playGameplayMusic();

    // Exibe os overlays de HUD e pergunta.
    game.showOverlay(QuizCrashGame.overlayHud);
    game.showOverlay(QuizCrashGame.overlayQuestion);

    // Carrega a primeira pergunta do pool embaralhado.
    _loadNextQuestion(game);
  }

  @override
  void exit(QuizCrashGame game) {
    // Cancela o timer de feedback pendente — evita que o callback dispare
    // após a transição, o que poderia corromper a árvore de overlays durante
    // a desativação dos widgets do estado anterior.
    _scheduledTimer?.cancel();
    _scheduledTimer = null;

    // Salva a posição do meteoro para a explosão no GameOverState.
    // Antes de capturar, força o snap Y para o ponto de colisão com a
    // Terra, garantindo que a explosão apareça na posição visual correta
    // mesmo que o game over tenha sido disparado antes do meteoro alcançar
    // o alvo (ex: 5º erro acionado enquanto o meteoro estava no meio da tela).
    if (_meteorComponent != null) {
      final collisionY =
          EarthConstants.earthVisualTop - MeteorConstants.halfHeight;
      if (_meteorComponent!.position.y < collisionY) {
        _meteorComponent!.position.y = collisionY;
      }
      game.lastMeteorPosition = _meteorComponent!.position;
    }
    // Captura o maior streak para a progressão meta (conquistas de combo).
    game.lastMaxStreak = _maxStreak;
    _removeMeteor(game);
    if (_particleComponent != null && _particleComponent!.isMounted) {
      _particleComponent!.removeFromParent();
    }
    _particleComponent = null;

    // Remove todos os overlays gerenciados por este estado.
    // A remoção é feita diretamente aqui porque _processEvent
    // (em QuizCrashGame) já envolve toda a transição em
    // addPostFrameCallback — garantindo que estas chamadas nunca
    // ocorram durante o ciclo de build/layout do Flutter.
    game.hideOverlay(QuizCrashGame.overlayHud);
    game.hideOverlay(QuizCrashGame.overlayQuestion);
    if (_feedbackActive) {
      game.hideOverlay(QuizCrashGame.overlayFeedback);
      _feedbackActive = false;
    }
    game.hideOverlay('floatingText');
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // Limita dt a 1/30s (~33ms) para evitar spikes de física quando o
    // jogo volta de background ou sofre lag extremo.
    final cappedDt = dt.clamp(0.0, 1.0 / 30.0);

    // Power-ups: avança os temporizadores de efeito com dt real, depois
    // aplica o fator de tempo (câmera-lenta) ao cronômetro. O meteoro lê o
    // mesmo fator em seu update, mantendo trajetória e timer sincronizados.
    final powerup = game.context!.powerupService;
    powerup.tick(cappedDt);
    game.context!.timerService.tick(cappedDt * powerup.timeScale);

    // Som de tick a cada 1s quando o timer está abaixo de 5s (zona de warning).
    // _lastTickTime = -5 garante que o primeiro tick toca imediatamente ao
    // entrar na zona, criando urgência perceptível.
    final remaining = game.context!.timerService.remaining;
    if (remaining > 0 && remaining <= 5) {
      _lastTickTime += cappedDt;
      if (_lastTickTime >= 1.0) {
        _lastTickTime = 0.0;
        game.context!.audioService.playTick();
      }
    } else {
      _lastTickTime = -5; // reset ao sair da zona de warning
    }

    // Timer expirado → fim de jogo (one-shot: evita emissão repetida em
    // frames seguintes enquanto o addPostFrameCallback ainda não executou).
    if (game.context!.timerService.isExpired) {
      if (!_gameOverEmitted) {
        _gameOverEmitted = true;
        game.eventBus.emit(GameEvent.gameOver);
      }
      return;
    }

    // Processa resposta pendente do InputHandler.
    // O InputHandler armazena o índice tocado; o update o consome no próximo
    // frame, garantindo que a lógica de resposta rode de forma síncrona
    // dentro do game loop.
    final answerIndex = game.inputHandler.pendingAnswerIndex;
    if (answerIndex != null && currentQuestion != null) {
      game.inputHandler.pendingAnswerIndex = null;
      _handleAnswer(answerIndex, game);
    }
  }

  // ---------------------------------------------------------------------------
  // Fluxo de resposta
  // ---------------------------------------------------------------------------

  /// Processa a resposta do jogador: avalia correção, aplica score/penalidade,
  /// exibe feedback visual e agenda a próxima pergunta.
  void _handleAnswer(int selectedIndex, QuizCrashGame game) {
    final ctx = game.context!;
    // Tempo decorrido desde que a pergunta foi exibida (em ms).
    final timeTaken =
        DateTime.now().millisecondsSinceEpoch.toDouble() - _questionStartMs;

    final result = ctx.quizRepository.checkAnswer(
      currentQuestion!,
      selectedIndex,
      timeTaken,
    );

    // Armazena estado da resposta para o overlay de feedback.
    lastSelectedIndex = selectedIndex;
    lastCorrectIndex = currentQuestion!.correctIndex;
    lastWasCorrect = result.isCorrect;

    // Exibe overlay de feedback (verde/vermelho) sobre os botões.
    // Diferido para addPostFrameCallback porque _handleAnswer é chamado de
    // update(), que corre durante o ciclo de render do Flutter. Chamar
    // showOverlay (setState) diretamente aqui dispararia a asserção
    // '_lifecycleState == active' no InheritedElement.
    _feedbackActive = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_feedbackActive) game.showOverlay(QuizCrashGame.overlayFeedback);
    });

    if (result.isCorrect) {
      _handleCorrect(game, result);
    } else {
      _handleWrong(game, result);
    }

    // Agenda remoção do feedback e carregamento da próxima pergunta,
    // a menos que o limite de 5 erros tenha sido atingido.
    if (_phaseErrors < 5) {
      _scheduleNextQuestion(game);
    }
  }

  /// Aplica pontuação de acerto, partículas verdes e verifica avanço de fase.
  void _handleCorrect(QuizCrashGame game, QuizResult result) {
    final ctx = game.context!;
    usedQuestionIds.add(currentQuestion!.id);

    // Calcula a proporção de tempo restante para bônus de pontuação.
    // Quanto mais rápido o jogador responder, maior o bônus.
    // Usa o estado real do timer (não 1.0 fixo) para refletir fielmente
    // o momento da resposta.
    final limit = ctx.timerService.limit;
    final remainingRatio =
        limit > 0 ? (ctx.timerService.remaining / limit).clamp(0.0, 1.0) : 0.0;

    // Streak e score antes de aplicar o acerto — usados para detectar subida
    // de nível e para aplicar o multiplicador de "Pontos 2×".
    final previousStreak = player.streak;
    final scoreBefore = player.score;

    // Aplica pontuação com bônus de tempo e streak.
    player =
        ctx.scoreService.applyCorrect(player, result, remainingRatio, ctx.config);

    // Power-up "Pontos 2×": se ativo, soma novamente o ganho deste acerto,
    // depois consome um acerto da janela.
    final pointsMult = ctx.powerupService.pointsMultiplier;
    if (pointsMult > 1) {
      final gained = player.score - scoreBefore;
      player = player.copyWith(score: player.score + gained * (pointsMult - 1));
    }
    ctx.powerupService.onCorrectAnswer();

    // Chance de conceder um power-up aleatório ao inventário (feedback
    // diferido por ser chamado de update()).
    final granted = ctx.powerupService.maybeGrant(_rng);
    if (granted != null) {
      ctx.audioService.playPowerUp();
      SchedulerBinding.instance.addPostFrameCallback((_) {
        game.showFloatingText('+${granted.label}', AppColors.accent, fromY: 0.3);
      });
    }

    // Som de reforço quando a sequência de acertos sobe de nível (≥2).
    // Reforça a sensação de "esquentando" sem poluir cada acerto isolado.
    if (player.streak > previousStreak && player.streak >= 2) {
      ctx.audioService.playStreakUp();
    }

    // Rastreia o maior streak da partida para conquistas de combo.
    if (player.streak > _maxStreak) _maxStreak = player.streak;

    // Quantidade de partículas escala com o streak atual (após este acerto).
    // streak 0 → 8 partículas, streak 5 → 18. Reforça visualmente a
    // "esquentar" do jogador conforme a sequência de acertos cresce.
    final burstCount =
        8 + player.streak.clamp(0, 5) * 2;

    // Partículas verdes na posição do meteoro — feedback visual de acerto.
    _emitParticles(const Color(0xFF4CAF50), burstCount);

    // Som de acerto.
    ctx.audioService.playCorrect();

    // Flash verde de impacto — diferido (chamado de update(), fora do ciclo
    // de build seguro). Reforça a recompensa do acerto.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      game.flashScreen(AppColors.correct);
    });

    // Camera shake curto — acerto dá um "tap" visual de recompensa.
    game.shakeCamera(
      MotionConstants.cameraShakeCorrect,
      MotionConstants.cameraShakeCorrectMs,
    );

    // Congela o meteoro durante o feedback de acerto.
    // _loadNextQuestion (agendado em _handleAnswer) remove e respawna
    // após o intervalo de feedback — mantendo apenas 1 meteoro ativo.
    _meteorComponent?.freeze();

    // Verifica se o jogador acumulou acertos suficientes para avançar de fase
    // (fases 1-4). O phase-up: incrementa player.phase, reinicia phaseCorrects,
    // reseta o timer e troca o sprite do objeto central.
    if (ctx.difficultyService.shouldLevelUp(player, ctx.config)) {
      player = player.copyWith(
        phase: player.phase + 1,
        phaseCorrects: 0,
      );
      // Reseta o contador de erros da fase — nova fase, novas chances.
      _phaseErrors = 0;
      final newPhase = ctx.difficultyService.currentPhase(player, ctx.config);
      ctx.timerService.reset(_defaultPhaseTimeSeconds(newPhase.number));
      ctx.audioService.playPhaseUp();
      game.eventBus.emit(GameEvent.phaseUp);
      // Banner "FASE N" — diferido pelo mesmo motivo que overlayFeedback.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        game.showOverlay(QuizCrashGame.overlayPhaseUp);
      });
      // Troca o sprite do objeto central para o da nova fase.
      game.earthComponent?.changeToSprite(newPhase.sprite);
      return;
    }

    // Win condition: última fase (fase 5) completada com acertos suficientes.
    // shouldLevelUp retorna false para a última fase; verificamos manualmente.
    final isLastPhase = player.phase >= ctx.config.phases.length - 1;
    if (isLastPhase) {
      final phaseConfig = ctx.difficultyService.currentPhase(player, ctx.config);
      if (player.phaseCorrects >= phaseConfig.correctsToAdvance) {
        game.eventBus.emit(GameEvent.win);
        return;
      }
    }
  }

  /// Aplica penalidade de erro: dedução de score, shake do meteoro,
  /// partículas vermelhas, perda de tempo e verifica limite de erros.
  ///
  /// Se o jogador atingir 5 erros na fase atual, emite [GameEvent.gameOver]
  /// para encerrar a partida. O contador é resetado ao avançar de fase.
  void _handleWrong(QuizCrashGame game, QuizResult result) {
    final ctx = game.context!;
    usedQuestionIds.add(currentQuestion!.id);

    // Penalidade de score (inclui reset de streak).
    player = ctx.scoreService.applyWrong(player, result, ctx.config);

    // Efeito de tremor no meteoro — feedback visual de erro.
    _meteorComponent?.shake();

    // Partículas vermelhas — quantidade menor que acerto (4 vs 8+).
    _emitParticles(const Color(0xFFF44336), 4);

    // Som de erro.
    ctx.audioService.playWrong();

    // Camera shake mais intenso — erro "sacode" a tela.
    game.shakeCamera(
      MotionConstants.cameraShakeWrong,
      MotionConstants.cameraShakeWrongMs,
    );

    // Texto flutuante "−Ns" — diferido pelo mesmo motivo que overlayFeedback.
    final penaltyText = '−${ctx.config.penalty.wrongAnswerTimeLoss.toInt()}s';
    SchedulerBinding.instance.addPostFrameCallback((_) {
      game.showFloatingText(penaltyText, AppColors.wrong);
      // Flash vermelho de impacto — reforça a penalidade do erro.
      game.flashScreen(AppColors.wrong);
    });

    // Penalidade de tempo: reduz o timer em X segundos (configurável).
    // tick com valor negativo = reduz o tempo restante.
    ctx.timerService.tick(ctx.config.penalty.wrongAnswerTimeLoss.toDouble());

    // Incrementa contador de erros da fase e verifica limite (one-shot).
    _phaseErrors++;
    if (_phaseErrors >= 5 && !_gameOverEmitted) {
      _gameOverEmitted = true;
      game.eventBus.emit(GameEvent.gameOver);
    }
  }

  /// Aguarda ~1.2s para o jogador ver o feedback, depois remove o overlay
  /// de feedback, reseta o estado de resposta e carrega a próxima pergunta.
  ///
  /// Usa [Timer] em vez de [Future.delayed] para que o callback pendente
  /// possa ser cancelado em [exit], evitando execução após a saída do estado.
  /// O delay de 1.2s é fixo para dar tempo suficiente de leitura do
  /// feedback sem interromper o fluxo do jogo.
  ///
  /// O guarda [_feedbackActive] e a verificação de estado [_isActive] são
  /// feitas DENTRO do [addPostFrameCallback] — e não no Timer — para
  /// eliminar a race condition em que [exit] é chamado entre o disparo do
  /// Timer (event loop) e a execução do post-frame callback. Sem isso, o
  /// callback executa hideOverlay fora do ciclo seguro, violando o
  /// debugNeedsLayout e causando a exceção de tela vermelha.
  void _scheduleNextQuestion(QuizCrashGame game) {
    _scheduledTimer?.cancel();
    _scheduledTimer = Timer(const Duration(milliseconds: 1200), () {
      _scheduledTimer = null;

      SchedulerBinding.instance.addPostFrameCallback((_) {
        // Verifica novamente dentro do frame seguro — o estado pode ter
        // mudado desde o disparo do Timer (ex: game over, exit).
        if (!_feedbackActive) return;
        _feedbackActive = false;

        game.hideOverlay(QuizCrashGame.overlayFeedback);

        // Reseta estado de resposta para que os botões voltem ao neutro.
        // O overlay será reconstruído com a nova pergunta no próximo frame.
        lastSelectedIndex = null;
        lastCorrectIndex = null;
        lastWasCorrect = null;

        _loadNextQuestion(game);
      });
    });
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Cria e adiciona um meteoro ao mundo do Flame.
  ///
  /// A posição X é aleatória dentro dos limites da viewport (game.size.x)
  /// em vez de usar constantes fixas, garantindo responsividade. A
  /// velocidade é calculada dinamicamente pela fórmula:
  ///   V = Distância Total de Queda / Tempo da Fase
  /// Isso sincroniza a queda visual do meteoro com o timer regressivo da
  /// pergunta: o meteoro atinge a Terra exatamente quando o tempo acaba.
  void _spawnMeteor(QuizCrashGame game) {
    final ctx = game.context!;
    final phase = ctx.difficultyService.currentPhase(player, ctx.config);
    final gameWidth = game.size.x;

    // Restringe o spawn ao terço central da viewport para garantir que
    // o meteoro e sua explosão sejam sempre completamente visíveis,
    // especialmente em layouts Web responsivos com aspect ratios variados.
    final larguraTerco = gameWidth / 3;
    final randomX = larguraTerco + Random().nextDouble() * larguraTerco;

    // Distância total que o meteoro percorre até colidir com a Terra.
    // O centro do meteoro começa em spawnY e colide quando sua borda
    // inferior atinge earthVisualTop → centro = earthVisualTop - halfHeight.
    const double totalFallDistance =
        (EarthConstants.earthVisualTop - MeteorConstants.meteorHeight / 2) -
            MeteorConstants.spawnY;

    // Velocidade sincronizada: o meteoro leva exatamente o tempo da fase
    // para cruzar a distância total de queda. Usa o mapeamento fixo para
    // garantir que não haja inversão (fases avançadas = maior velocidade).
    final phaseTime = _defaultPhaseTimeSeconds(phase.number);
    final speed = totalFallDistance / phaseTime;

    final meteor = Meteor(
      x: randomX,
      speed: speed,
      phase: phase.number,
    );

    _meteorComponent = MeteorComponent(meteor: meteor);
    game.add(_meteorComponent!);
  }

  /// Remove o meteoro do mundo Flame se estiver montado.
  void _removeMeteor(QuizCrashGame game) {
    if (_meteorComponent != null && _meteorComponent!.isMounted) {
      _meteorComponent!.removeFromParent();
    }
    _meteorComponent = null;
  }

  /// Dispara uma rajada de partículas na posição atual do meteoro.
  ///
  /// Verde (8 partículas) para acerto, vermelho (4 partículas) para erro.
  /// Silenciosamente ignorado se os componentes ainda não estão prontos
  /// (fase de enter).
  void _emitParticles(Color color, int count) {
    if (_meteorComponent != null && _particleComponent != null) {
      _particleComponent!.burst(_meteorComponent!.position, count, color);
    }
  }

  /// Restaura os componentes visuais e overlays após retornar de [PausedState].
  ///
  /// Quando o jogador pausa, [exit] remove o meteoro, partículas e overlays
  /// do HUD/pergunta. Como o resume restaura o [PlayingState] salvo sem
  /// chamar [enter] novamente (para preservar a partida em andamento), este
  /// método re-adiciona o que foi removido, sem reinicializar o estado do
  /// jogo (player, perguntas, pontuação).
  void restore(QuizCrashGame game) {
    _spawnMeteor(game);
    _particleComponent = ParticleComponent();
    game.add(_particleComponent!);
    // Reaplica o sprite correto para a fase atual (pode ter avançado antes da pausa).
    final phase = game.context!.difficultyService.currentPhase(
      player,
      game.context!.config,
    );
    game.earthComponent?.changeToSprite(phase.sprite);
    game.showOverlay(QuizCrashGame.overlayHud);
    game.showOverlay(QuizCrashGame.overlayQuestion);
  }

  /// Seleciona a próxima pergunta do pool, respeitando a fase atual e
  /// excluindo perguntas já usadas.
  ///
  /// Reinicia o timer e ressincroniza o meteoro com o novo ciclo — garante
  /// que o meteoro sempre leve exatamente o tempo da fase para chegar à Terra,
  /// independentemente de erros anteriores (que avançariam o meteoro sem
  /// reinicializar o timer).
  void _loadNextQuestion(QuizCrashGame game) {
    final ctx = game.context!;
    final phase = ctx.difficultyService.currentPhase(player, ctx.config);
    currentQuestion =
        ctx.quizRepository.next(questionPool, phase.number, usedQuestionIds);
    _questionStartMs = DateTime.now().millisecondsSinceEpoch.toDouble();

    ctx.timerService.reset(_defaultPhaseTimeSeconds(phase.number));

    // Ressincroniza o meteoro com o timer recém-reiniciado.
    // Após um erro, o meteoro estaria em posição intermediária enquanto
    // o timer voltaria do início — isso causaria colisão antecipada.
    // O respawn garante que timer e trajetória sempre correspondem.
    _removeMeteor(game);
    _spawnMeteor(game);
  }

  /// Retorna o tempo padrão (em segundos) para uma fase, usando
  /// mapeamento estrito switch/case. Isso elimina qualquer chance de
  /// inversão cumulativa — em fases mais avançadas:
  ///   - O TEMPO diminui (divisor menor)
  ///   - A VELOCIDADE aumenta (V = D / T)
  static double _defaultPhaseTimeSeconds(int phase) {
    switch (phase) {
      case 1: return 60.0;
      case 2: return 55.0;
      case 3: return 50.0;
      case 4: return 40.0;
      case 5: return 30.0;
      default: return 30.0;
    }
  }

  @override
  bool canTransitionTo(GameEvent event) {
    // answerSelected é processado internamente no update(),
    // a máquina de estados apenas ignora (break no switch).
    // win é emitido por _handleCorrect quando a última fase é completada.
    return event == GameEvent.pause ||
        event == GameEvent.gameOver ||
        event == GameEvent.answerSelected ||
        event == GameEvent.win;
  }
}
