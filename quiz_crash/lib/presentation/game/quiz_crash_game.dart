import 'package:flame/camera.dart' show FixedResolutionViewport;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/game.dart' show FlameGame;

import 'package:quiz_crash/core/constants.dart' show GameConstants;
import 'package:quiz_crash/presentation/game/components/background_component.dart'
    show BackgroundComponent;
import 'package:quiz_crash/presentation/game/components/earth_component.dart'
    show EarthComponent;

class QuizCrashGame extends FlameGame {
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    camera.viewport = FixedResolutionViewport(
      resolution: Vector2(GameConstants.gameWidth, GameConstants.gameHeight),
    );

    world.add(BackgroundComponent());
    world.add(EarthComponent());
  }
}
