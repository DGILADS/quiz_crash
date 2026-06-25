import 'dart:async' show Timer;

import 'package:quiz_crash/domain/contracts/i_meta_progress_service.dart'
    show GameStats;
import 'package:quiz_crash/domain/entities/game_result.dart' show GameResult;
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/states/i_game_state.dart'
    show IGameState;

/// Estado de vitória — exibe pontuação final e parabéns.
///
/// Alcançado quando o jogador completa a última fase (3 acertos na fase 5)
/// ([PlayingState] emite win).
///
/// Consome: [GameEvent.restart], [GameEvent.quit].
/// Transições: Win → Loading (restart),
///             Win → Menu (quit).
///
/// Side-effects no [enter]:
///   1. Toca som de celebração.
///   2. Exibe overlay com resumo de pontuação e botões de ação.
///
/// O [finalPlayer] é um snapshot do [Player] no momento da vitória.
class WinState implements IGameState {
  final Player finalPlayer;

  /// Timer que atrasa a exibição do overlay de vitória para que o jogador
  /// veja o estado final do jogo com calma. Cancelado em [exit] para evitar
  /// que o overlay apareça após a transição para outro estado.
  Timer? _overlayTimer;

  WinState({required this.finalPlayer});

  @override
  void enter(QuizCrashGame game) {
    // Áudio: som de celebração (phase-up como comemoração).
    game.context?.audioService.playPhaseUp();

    // Persiste o resultado da partida (fire-and-forget).
    _saveGameResult(game);

    // Registra a progressão meta e guarda o resumo para a tela de vitória.
    game.lastMetaSummary = game.context?.metaProgressService.recordGameResult(
      GameStats(
        score: finalPlayer.score,
        phaseReached: finalPlayer.phase + 1,
        correctAnswers: finalPlayer.correctAnswers,
        wrongAnswers: finalPlayer.wrongAnswers,
        maxStreak: game.lastMaxStreak,
      ),
    );

    // Atrasa ~2s para mostrar o jogo limpo antes do overlay de vitória.
    _overlayTimer = Timer(const Duration(milliseconds: 2000), () {
      _overlayTimer = null;
      game.showOverlay(QuizCrashGame.overlayWin);
    });
  }

  @override
  void exit(QuizCrashGame game) {
    _overlayTimer?.cancel();
    _overlayTimer = null;
    game.hideOverlay(QuizCrashGame.overlayWin);
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // Aguardando input do jogador; sem atualização por frame.
  }

  @override
  bool canTransitionTo(GameEvent event) {
    return event == GameEvent.restart || event == GameEvent.quit;
  }

  /// Persiste o resultado da partida no repositório híbrido.
  void _saveGameResult(QuizCrashGame game) {
    final ctx = game.context;
    if (ctx == null) return;

    final player = finalPlayer;

    final nowMs = DateTime.now().millisecondsSinceEpoch.toDouble();
    final startMs = game.gameStartMs > 0 ? game.gameStartMs : nowMs;
    final durationSeconds = ((nowMs - startMs) / 1000).round().clamp(1, 3600);

    final total = player.correctAnswers + player.wrongAnswers;
    final accuracy = total > 0
        ? (player.correctAnswers / total) * 100
        : 0.0;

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
