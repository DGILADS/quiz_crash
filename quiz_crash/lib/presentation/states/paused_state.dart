import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Paused state — freezes the game timer.
///
/// On [enter] the timer service is paused. On [exit] it is resumed,
/// allowing the [PlayingState] to continue from where it stopped.
class PausedState implements IGameState {
  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('PausedState entered');
    game.context?.timerService.pause();
  }

  @override
  void exit(QuizCrashGame game) {
    // ignore: avoid_print
    print('PausedState exited');
    game.context?.timerService.resume();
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
