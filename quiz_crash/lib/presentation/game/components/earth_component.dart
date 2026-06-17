import 'package:flame/components.dart'
    show SpriteAnimation, SpriteAnimationComponent, SpriteAnimationData;
import 'package:flame/extensions.dart' show Vector2;

import 'package:quiz_crash/core/constants.dart'
    show EarthConstants, GameConstants;

/// Componente visual da Terra animada — o alvo que os meteoros tentam atingir.
///
/// Posicionado no centro inferior do canvas, conforme [EarthConstants].
/// Extende [SpriteAnimationComponent] e carrega a spritesheet `earth.png`
/// com 50 frames de 100×100 para animação contínua em loop.
/// Quando um [MeteorComponent] atinge a coordenada Y da Terra,
/// o jogo emite [GameEvent.gameOver].
class EarthComponent extends SpriteAnimationComponent {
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
    animation = await SpriteAnimation.load(
      'earth.png',
      SpriteAnimationData.sequenced(
        amount: 50,
        stepTime: 0.05,
        textureSize: Vector2(100, 100),
      ),
    );
  }
}
