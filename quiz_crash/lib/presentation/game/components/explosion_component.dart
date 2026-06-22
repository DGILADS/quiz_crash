import 'package:flame/components.dart'
    show Anchor, SpriteAnimation, SpriteAnimationComponent, SpriteAnimationData;
import 'package:flame/extensions.dart' show Vector2;

/// Animação de explosão baseada em spritesheet — toca uma vez e se auto-remove.
///
/// **Ciclo de vida:** spawn → [onLoad] (carrega spritesheet, posiciona e
/// inicia) → animação de 4 frames (125ms cada, sem loop) → `removeOnFinish:
/// true` (auto-remove do parent ao terminar). A spritesheet
/// `explosion_spritesheet.png` contém 4 frames de 128×128px em sequência.
/// Usado pelo [GameOverState] para exibir a explosão no local da colisão
/// do meteoro com a Terra.
///
/// A posição é passada no construtor para garantir que seja aplicada APÓS
/// o carregamento do spritesheet, evitando race condition entre [onLoad] e
/// chamadas externas.
class ExplosionComponent extends SpriteAnimationComponent {
  final Vector2 _targetPosition;

  ExplosionComponent(Vector2 position)
      : _targetPosition = position.clone(),
        super(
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
    position = _targetPosition;
    playing = true;
  }
}
