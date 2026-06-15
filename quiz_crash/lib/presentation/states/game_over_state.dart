import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// End-of-game state.
///
/// Stores the final [Player] snapshot and allows restarting
/// ([GameEvent.restart]) or returning to the menu ([GameEvent.quit]).
class GameOverState implements IGameState {
  final Player finalPlayer;

  GameOverState({required this.finalPlayer});

  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('GameOverState entered — score: ${finalPlayer.score}');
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
    return event == GameEvent.restart || event == GameEvent.quit;
  }
}
