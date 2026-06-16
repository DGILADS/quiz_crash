import 'package:flame/components.dart'
    show Anchor, SpriteAnimation, SpriteAnimationComponent, SpriteAnimationData;
import 'package:flame/extensions.dart' show Vector2;

/// A spritesheet-based explosion animation that plays once then self-removes.
class ExplosionComponent extends SpriteAnimationComponent {
  ExplosionComponent()
      : super(
          size: Vector2(128, 128),
          anchor: Anchor.center,
          playing: false,
          removeOnFinish: true,
        );

  @override
  Future<void> onLoad() async {
    animation = await SpriteAnimation.load(
      'explosion_spritesheet.png',
      SpriteAnimationData.sequenced(
        amount: 4,
        stepTime: 0.125,
        textureSize: Vector2(128, 128),
        loop: false,
      ),
    );
  }

  /// Starts the explosion animation at [position].
  void play(Vector2 position) {
    this.position = position;
    animationTicker?.reset();
    playing = true;
  }
}
