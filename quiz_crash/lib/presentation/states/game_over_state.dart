import 'dart:async' show Timer;

import 'package:flame/extensions.dart' show Vector2;
import 'package:flutter/scheduler.dart' show SchedulerBinding;

import 'package:quiz_crash/core/motion_constants.dart' show MotionConstants;
import 'package:quiz_crash/domain/contracts/i_meta_progress_service.dart'
    show GameStats;
import 'package:quiz_crash/domain/entities/game_result.dart' show GameResult;
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/components/balao_component.dart'
    show BalaoComponent;
import 'package:quiz_crash/presentation/game/components/explosion_component.dart'
    show ExplosionComponent;
import 'package:quiz_crash/presentation/game/components/persona_animation_component.dart'
    show PersonaAnimationComponent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/states/i_game_state.dart'
    show IGameState;

/// Estado de fim de partida — exibe pontuação final e revisão de erros.
///
/// Alcançado quando o tempo da fase esgota ([PlayingState] emite gameOver)
/// ou quando o jogador encerra pelo menu de pausa ([PausedState] emite
/// gameOver).
///
/// Consome: [GameEvent.restart], [GameEvent.quit].
/// Emite: —
/// Transições: GameOver → Loading (restart — reinicia fluxo completo),
///             GameOver → Menu (quit).
///
/// Side-effects no [enter]:
///   1. Reproduz explosão na última posição conhecida do meteoro (capturada
///      por [PlayingState.exit] em game.lastMeteorPosition).
///   2. Toca som de explosão + game-over.
///   3. Exibe overlay com resumo de pontuação, fase alcançada e perguntas
///      erradas para revisão.
///
/// O [finalPlayer] é um snapshot do [Player] no momento do game-over,
/// extraído por [QuizCrashGame._resolvePlayerForGameOver] (do PlayingState
/// ativo ou do _savedPlayingState se o jogador estava pausado).
class GameOverState implements IGameState {
  final Player finalPlayer;

  /// Timer que atrasa a exibição do overlay de game-over para que o jogador
  /// veja a explosão e animação do personagem. Cancelado em [exit] para evitar
  /// que o overlay apareça após a transição para outro estado.
  Timer? _overlayTimer;

  /// Animação do personagem que emerge detrás da Terra.
  PersonaAnimationComponent? _personaAnimation;

  /// Balão de diálogo acima do personagem.
  BalaoComponent? _balao;

  GameOverState({required this.finalPlayer});

  @override
  void enter(QuizCrashGame game) {
    // Explosão na última posição conhecida do meteoro, com posição
    // clampada usando game.size (viewport real) para garantir que a
    // explosão (128×128, anchor.center) fique sempre dentro da área
    // visível da tela, independentemente da resolução lógica fixa.
    final meteorPos = game.lastMeteorPosition;
    if (meteorPos != null) {
      const double halfExplosion = 64; // 128 / 2
      final clampedPos = Vector2(
        meteorPos.x.clamp(
          halfExplosion,
          game.size.x - halfExplosion,
        ),
        meteorPos.y.clamp(
          halfExplosion,
          game.size.y - halfExplosion,
        ),
      );
      game.add(ExplosionComponent(clampedPos));
      // Camera shake forte — explosão é o evento de maior impacto visual.
      game.shakeCamera(
        MotionConstants.cameraShakeExplosion,
        MotionConstants.cameraShakeExplosionMs,
      );
    }

    // Áudio: explosão seguida de som de game-over, e troca para a trilha
    // de game-over (em loop) sob o overlay de resumo.
    game.context?.audioService.playExplosion();
    game.context?.audioService.playGameOver();
    game.context?.audioService.playGameOverMusic();

    // Persiste o resultado da partida (fire-and-forget — não bloqueia a tela).
    _saveGameResult(game);

    // Registra a progressão meta (XP, nível, missão diária, conquistas) e
    // guarda o resumo para a tela de Game Over exibir.
    game.lastMetaSummary = game.context?.metaProgressService.recordGameResult(
      GameStats(
        score: finalPlayer.score,
        phaseReached: finalPlayer.phase + 1,
        correctAnswers: finalPlayer.correctAnswers,
        wrongAnswers: finalPlayer.wrongAnswers,
        maxStreak: game.lastMaxStreak,
      ),
    );

    // Personagem animado emerge detrás da Terra (renderizado atrás do
    // overlay de Game Over, que é semi-transparente).
    _personaAnimation = PersonaAnimationComponent(
      onEmerged: () => _onPersonaEmerged(game),
    );
    game.world.add(_personaAnimation!);

    // Aguarda 5s para exibir o overlay de Game Over, permitindo que a
    // explosão e a animação do personagem sejam vistas. Usa postFrameCallback
    // dentro do Timer para garantir que a manipulação do overlay ocorra
    // no início do próximo frame, fora do ciclo de build/layout do Flutter.
    _overlayTimer = Timer(const Duration(seconds: 5), () {
      _overlayTimer = null;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        game.showOverlay(QuizCrashGame.overlayGameOver);
      });
    });
  }

  /// Callback acionado quando o personagem termina de emergir.
  /// Posiciona o balão de diálogo acima e à direita do personagem.
  void _onPersonaEmerged(QuizCrashGame game) {
    // O balão já foi criado? Se sim, ignora.
    if (_balao != null) return;

    // Posição: logo acima da persona, ligeiramente à direita.
    // Persona final center = gameWidth/2, top = targetY - personaHeight.
    final personaTop = PersonaAnimationComponent.targetY -
        PersonaAnimationComponent.componentHeight;
    _balao = BalaoComponent();
    _balao!.position = Vector2(
      game.size.x / 2 + 50, // ligeiramente à direita
      personaTop - 10, // colado acima
    );
    // Usa o jogo como parent (não a persona, pois têm prioridades
    // diferentes e a persona é removida separadamente).
    game.world.add(_balao!);
  }

  @override
  void exit(QuizCrashGame game) {
    _overlayTimer?.cancel();
    _overlayTimer = null;
    _personaAnimation?.removeFromParent();
    _personaAnimation = null;
    _balao?.removeFromParent();
    _balao = null;
    game.hideOverlay(QuizCrashGame.overlayGameOver);
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // Aguardando input do jogador; sem atualização por frame.
  }

  @override
  bool canTransitionTo(GameEvent event) {
    // Reiniciar (volta ao Loading para recarregar perguntas frescas)
    // ou voltar ao menu principal.
    return event == GameEvent.restart || event == GameEvent.quit;
  }

  /// Persiste o resultado da partida no repositório híbrido.
  ///
  /// Fire-and-forget: não bloqueia a UI. Em caso de erro é logado
  /// mas não afeta o jogador.
  void _saveGameResult(QuizCrashGame game) {
    final ctx = game.context;
    if (ctx == null) return;

    final player = finalPlayer;

    // Duração total em segundos.
    final nowMs = DateTime.now().millisecondsSinceEpoch.toDouble();
    final startMs = game.gameStartMs > 0 ? game.gameStartMs : nowMs;
    final durationSeconds = ((nowMs - startMs) / 1000).round().clamp(1, 3600);

    // Precisão.
    final total = player.correctAnswers + player.wrongAnswers;
    final accuracy = total > 0
        ? (player.correctAnswers / total) * 100
        : 0.0;

    // ID do jogador: usa conta autenticada ou fallback local.
    final auth = ctx.authService;
    final result = GameResult(
      playerId: auth.currentUser?.id ?? 'local',
      playerName: auth.currentUser?.name ?? 'Jogador',
      playedAt: DateTime.now(),
      durationSeconds: durationSeconds,
      phaseReached: player.phase + 1,
      correctAnswers: player.correctAnswers,
      wrongAnswers: player.wrongAnswers,
      score: player.score,
      accuracy: accuracy,
    );

    // ignore: discarded_futures
    ctx.gameResultRepository.save(result);
  }
}
