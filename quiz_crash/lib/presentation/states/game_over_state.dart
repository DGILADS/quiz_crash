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
/// meteor's last position, shows the [GameOverScreen] overlay with score
/// summary and wrong-answer review, and allows restarting
/// ([GameEvent.restart]) or returning to the menu ([GameEvent.quit]).
class GameOverState implements IGameState {
  final Player finalPlayer;

  GameOverState({required this.finalPlayer});

  @override
  void enter(QuizCrashGame game) {
    // Play explosion at the meteor's last known position.
    final meteorPos = game.lastMeteorPosition;
    if (meteorPos != null) {
      final explosion = ExplosionComponent();
      game.add(explosion);
      explosion.play(meteorPos);
    }

    // Audio: play explosion then game-over sound.
    game.context?.audioService.playExplosion();
    game.context?.audioService.playGameOver();

    // Show the game-over overlay (score, stats, review).
    game.showOverlay(QuizCrashGame.overlayGameOver);
  }

  @override
  void exit(QuizCrashGame game) {
    game.hideOverlay(QuizCrashGame.overlayGameOver);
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
