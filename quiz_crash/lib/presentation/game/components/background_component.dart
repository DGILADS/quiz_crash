import 'dart:ui' show Color, Paint;

import 'package:flame/components.dart' show PositionComponent, SpriteComponent;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/sprite.dart' show Sprite;

import 'package:quiz_crash/core/constants.dart' show GameConstants;

class BackgroundComponent extends PositionComponent {
  BackgroundComponent() : super() {
    size = Vector2(GameConstants.gameWidth, GameConstants.gameHeight);
  }

  @override
  Future<void> onLoad() async {
    final stars = SpriteComponent(
      sprite: await Sprite.load('background_stars.png'),
      size: Vector2(GameConstants.gameWidth, GameConstants.gameHeight),
    );
    add(stars);

    final nebula = SpriteComponent(
      sprite: await Sprite.load('background_nebula.png'),
      size: Vector2(GameConstants.gameWidth, GameConstants.gameHeight),
    );
    nebula.paint = Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.3);
    add(nebula);
  }
}
