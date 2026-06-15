import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/components/explosion_component.dart'
    show ExplosionComponent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/states/i_game_state.dart'
    show IGameState;

/// End-of-game state.
///
/// Stores the final [Player] snapshot, plays an explosion animation at the
/// meteor's last position, and allows restarting ([GameEvent.restart]) or
/// returning to the menu ([GameEvent.quit]).
class GameOverState implements IGameState {
  final Player finalPlayer;

  GameOverState({required this.finalPlayer});

  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('GameOverState entered — score: ${finalPlayer.score}');

    // Play explosion at the meteor's last known position.
    final meteorPos = game.lastMeteorPosition;
    if (meteorPos != null) {
      final explosion = ExplosionComponent();
      game.add(explosion);
      explosion.play(meteorPos);
      game.context?.audioService.playExplosion();
    } else {
      game.context?.audioService.playGameOver();
    }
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
