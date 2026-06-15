import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';

/// Base interface for all game states in the state machine.
///
/// Each state encapsulates the behaviour of the game during a specific
/// phase (loading, menu, playing, paused, game-over, error). The game
/// loop delegates to the current state via [update], and transitions
/// occur through [GameEvent]s validated by [canTransitionTo].
///
/// Rendering is deliberately omitted — Flame's component system handles
/// all visual output.
abstract class IGameState {
  /// Called once when this state becomes active.
  void enter(QuizCrashGame game);

  /// Called once when leaving this state.
  void exit(QuizCrashGame game);

  /// Per-frame update. [dt] is the delta time in seconds.
  void update(double dt, QuizCrashGame game);

  /// Whether this state allows transitioning on [event].
  /// Returning `false` causes the state machine to log a warning and
  /// ignore the event.
  bool canTransitionTo(GameEvent event);
}
