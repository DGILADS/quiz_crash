import 'package:flame/components.dart'
    show Anchor, Sprite, SpriteComponent;
import 'package:flame/extensions.dart' show Vector2;

/// Balão de diálogo posicionado logo acima do personagem ([PersonaAnimationComponent]),
/// ligeiramente à direita.
///
/// O sprite `balao.png` (580×280) é escalado para o tamanho [size].
/// Usa `anchor: Anchor.bottomCenter` para que a ponta do balão aponte
/// para o personagem abaixo.
class BalaoComponent extends SpriteComponent {
  BalaoComponent()
      : super(
          anchor: Anchor.bottomCenter,
          size: Vector2(440, 212), // ~580×280 escalado ao dobro
          priority: 11, // acima da persona (10)
        );

  @override
  Future<void> onLoad() async {
    try {
      sprite = await Sprite.load('azedo/balao.png');
    } catch (e) {
      // Asset não encontrado — não trava o jogo.
      // ignore: avoid_print
      print('BalaoComponent: failed to load sprite ($e)');
    }
  }
}
