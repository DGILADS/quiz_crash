import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Estado de pausa — congela o temporizador e exibe o overlay de pausa.
///
/// Consome: [GameEvent.resume], [GameEvent.gameOver], [GameEvent.quit].
/// Emite: —
/// Transições: Paused → Playing (resume), Paused → GameOver (gameOver),
///             Paused → Menu (quit).
///
/// No [enter], o timer é pausado e o [PlayingState] ativo é salvo em
/// [QuizCrashGame._savedPlayingState] pela máquina de estados.
/// No [exit], o timer é retomado, independentemente do destino.
///
/// A restauração do [PlayingState] no resume é especial: a máquina de
/// estados NÃO chama _changeState (que faria exit+enter e reinicializaria
/// a partida), mas sim restaura o estado salvo diretamente. Isso preserva
/// perguntas, pontuação e posição do meteoro.
///
/// Também é alcançado automaticamente quando o app vai para background
/// (via AppLifecycleListener.onHide/onInactive).
class PausedState implements IGameState {
  @override
  void enter(QuizCrashGame game) {
    // Congela o contador regressivo da fase atual.
    game.context?.timerService.pause();
    // Silencia a trilha de gameplay enquanto pausado.
    game.context?.audioService.pauseMusic();
    game.showOverlay(QuizCrashGame.overlayPause);
  }

  @override
  void exit(QuizCrashGame game) {
    // Mostra a contagem regressiva "3, 2, 1, GO!" sobre o jogo assim
    // que o jogador retoma. O overlay é auto-descartado pelo widget
    // após 4 estágios (ver ResumeCountdownOverlay).
    game.showOverlay(QuizCrashGame.overlayResumeCountdown);
    // Retoma o contador, mesmo se o destino for GameOver ou Menu.
    game.context?.timerService.resume();
    // Retoma a trilha de gameplay. Necessário porque o resume restaura o
    // PlayingState salvo SEM chamar enter() de novo (que reiniciaria a
    // música). Se o destino for Menu/GameOver, o enter desses estados
    // troca a faixa logo em seguida.
    game.context?.audioService.resumeMusic();
    game.hideOverlay(QuizCrashGame.overlayPause);
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // Aguardando input do jogador; sem atualização por frame.
  }

  @override
  bool canTransitionTo(GameEvent event) {
    // Permite continuar, encerrar partida ou voltar ao menu.
    return event == GameEvent.resume ||
        event == GameEvent.gameOver ||
        event == GameEvent.quit;
  }
}
