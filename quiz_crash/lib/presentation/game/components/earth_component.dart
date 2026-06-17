import 'package:flame/components.dart' show SpriteComponent;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/sprite.dart' show Sprite;

import 'package:quiz_crash/core/constants.dart'
    show EarthConstants, GameConstants;

/// Componente visual da Terra — o alvo que os meteoros tentam atingir.
///
/// Posicionado no centro inferior do canvas, conforme [EarthConstants].
/// Extende [SpriteComponent] e carrega a textura `meteor_earth.png` via
/// `onLoad`. Quando um [MeteorComponent] atinge a coordenada Y da Terra,
/// o jogo emite [GameEvent.gameOver].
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
