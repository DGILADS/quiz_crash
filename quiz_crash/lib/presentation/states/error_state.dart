import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Error state displayed when game initialisation fails.
///
/// Shows an error message and allows the player to retry ([GameEvent.loaded])
/// or return to the menu ([GameEvent.quit]).
class ErrorState implements IGameState {
  final String message;

  ErrorState({required this.message});

  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('ErrorState entered: $message');
    game.showOverlay(QuizCrashGame.overlayError);
  }

  @override
  void exit(QuizCrashGame game) {
    game.hideOverlay(QuizCrashGame.overlayError);
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // Waiting for user input; no per-frame work.
  }

  @override
  bool canTransitionTo(GameEvent event) {
    return event == GameEvent.loaded || event == GameEvent.quit;
  }
}
