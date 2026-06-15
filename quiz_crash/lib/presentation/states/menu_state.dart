import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Menu state — the main entry-point after a successful load.
///
/// On [enter] it shows the [MenuScreen] overlay.
/// On [exit] it hides that overlay.
class MenuState implements IGameState {
  @override
  void enter(QuizCrashGame game) {
    game.showOverlay(QuizCrashGame.overlayMenu);
  }

  @override
  void exit(QuizCrashGame game) {
    game.hideOverlay(QuizCrashGame.overlayMenu);
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // Waiting for user input; no per-frame work.
  }

  @override
  bool canTransitionTo(GameEvent event) {
    return event == GameEvent.start || event == GameEvent.quit;
  }
}
