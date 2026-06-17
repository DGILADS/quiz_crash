import 'package:flame/components.dart'
    show Anchor, SpriteAnimation, SpriteAnimationComponent, SpriteAnimationData;
import 'package:flame/extensions.dart' show Vector2;

/// Animação de explosão baseada em spritesheet — toca uma vez e se auto-remove.
///
/// **Ciclo de vida:** spawn → [play] (posiciona e inicia) → animação de 4
/// frames (125ms cada, sem loop) → `removeOnFinish: true` (auto-remove do
/// parent ao terminar). A spritesheet `explosion_spritesheet.png` contém 4
/// frames de 128×128px em sequência. Usado pelo [GameOverState] para exibir
/// a explosão no local da colisão do meteoro com a Terra.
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

  /// Inicia a animação de explosão em [position].
  ///
  /// Reseta o ticker da animação para garantir que comece do frame 0,
  /// posiciona o componente e dispara a reprodução.
  void play(Vector2 position) {
    this.position = position;
    animationTicker?.reset();
    playing = true;
  }
}
