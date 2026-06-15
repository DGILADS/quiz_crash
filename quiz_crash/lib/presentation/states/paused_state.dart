import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Paused state — freezes the game timer and shows the pause overlay.
///
/// On [enter] the timer service is paused and the [PauseOverlay] is shown.
/// On [exit] it is resumed and the overlay hidden,
/// allowing the [PlayingState] to continue from where it stopped.
class PausedState implements IGameState {
  @override
  void enter(QuizCrashGame game) {
    game.context?.timerService.pause();
    game.showOverlay(QuizCrashGame.overlayPause);
  }

  @override
  void exit(QuizCrashGame game) {
    game.context?.timerService.resume();
    game.hideOverlay(QuizCrashGame.overlayPause);
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // Waiting for user input; no per-frame work.
  }

  @override
  bool canTransitionTo(GameEvent event) {
    return event == GameEvent.resume ||
        event == GameEvent.gameOver ||
        event == GameEvent.quit;
  }
}
