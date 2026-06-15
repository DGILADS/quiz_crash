import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Menu state — the main entry-point after a successful load.
///
/// Rendering is delegated to Flame overlay components (Sprint 7).
/// For now it only logs entry and validates transitions.
class MenuState implements IGameState {
  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('MenuState entered');
  }

  @override
  void exit(QuizCrashGame game) {
    // No cleanup needed.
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
