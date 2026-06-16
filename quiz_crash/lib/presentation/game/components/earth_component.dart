import 'package:flame/components.dart' show SpriteComponent;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/sprite.dart' show Sprite;

import 'package:quiz_crash/core/constants.dart'
    show EarthConstants, GameConstants;

class EarthComponent extends SpriteComponent {
  EarthComponent()
      : super(
          position: Vector2(
            (GameConstants.gameWidth - EarthConstants.earthWidth) / 2,
            EarthConstants.earthY,
          ),
          size: Vector2(EarthConstants.earthWidth, EarthConstants.earthHeight),
        );

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('meteor_earth.png');
  }
}
