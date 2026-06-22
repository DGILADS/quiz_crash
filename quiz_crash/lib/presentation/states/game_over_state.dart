import 'dart:async' show Timer;

import 'package:flame/extensions.dart' show Vector2;

import 'package:quiz_crash/core/constants.dart' show GameConstants;
import 'package:quiz_crash/core/motion_constants.dart' show MotionConstants;
import 'package:quiz_crash/domain/entities/game_result.dart' show GameResult;
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/components/explosion_component.dart'
    show ExplosionComponent;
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
  /// veja a explosão do asteroide com calma. Cancelado em [exit] para evitar
  /// que o overlay apareça após a transição para outro estado.
  Timer? _overlayTimer;

  GameOverState({required this.finalPlayer});

  @override
  void enter(QuizCrashGame game) {
    // Explosão na última posição conhecida do meteoro, com posição
    // clampada para garantir que a explosão (128×128, anchor.center)
    // fique sempre dentro da área visível da tela.
    final meteorPos = game.lastMeteorPosition;
    if (meteorPos != null) {
      const double halfExplosion = 64; // 128 / 2
      final clampedPos = Vector2(
        meteorPos.x.clamp(
          halfExplosion,
          GameConstants.gameWidth - halfExplosion,
        ),
        meteorPos.y.clamp(
          halfExplosion,
          GameConstants.gameHeight - halfExplosion,
        ),
      );
      final explosion = ExplosionComponent();
      game.add(explosion);
      explosion.play(clampedPos);
      // Camera shake forte — explosão é o evento de maior impacto visual.
      game.shakeCamera(
        MotionConstants.cameraShakeExplosion,
        MotionConstants.cameraShakeExplosionMs,
      );
    }

    // Áudio: explosão seguida de som de game-over.
    game.context?.audioService.playExplosion();
    game.context?.audioService.playGameOver();

    // Persiste o resultado da partida (fire-and-forget — não bloqueia a tela).
    _saveGameResult(game);

    // Atrasa ~1.5s para o jogador ver a explosão antes do overlay cobrir a tela.
    _overlayTimer = Timer(const Duration(milliseconds: 1500), () {
      _overlayTimer = null;
      game.showOverlay(QuizCrashGame.overlayGameOver);
    });
  }

  @override
  void exit(QuizCrashGame game) {
    _overlayTimer?.cancel();
    _overlayTimer = null;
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
