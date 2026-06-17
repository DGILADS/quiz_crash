import 'dart:ui' show Color, Paint;

import 'package:flame/components.dart' show PositionComponent, SpriteComponent;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/sprite.dart' show Sprite;

import 'package:quiz_crash/core/constants.dart' show GameConstants;

/// Componente de fundo estático do jogo.
///
/// Renderiza duas camadas sobrepostas: estrelas (opaca) e nebulosa
/// (semi-transparente com alpha 0.3). Ambas são carregadas como sprites
/// e adicionadas como [SpriteComponent] filhos — sem override de render.
/// O fundo ocupa a resolução fixa do jogo ([GameConstants]) e não se move.
class BackgroundComponent extends PositionComponent {
  BackgroundComponent() : super() {
    size = Vector2(GameConstants.gameWidth, GameConstants.gameHeight);
  }

  @override
  Future<void> onLoad() async {
    final results = await Future.wait([
      Sprite.load('background_stars.png'),
      Sprite.load('background_nebula.png'),
    ]);

    add(SpriteComponent(
      sprite: results[0],
      size: Vector2(GameConstants.gameWidth, GameConstants.gameHeight),
    ));

    final nebula = SpriteComponent(
      sprite: results[1],
      size: Vector2(GameConstants.gameWidth, GameConstants.gameHeight),
    );
    nebula.paint = Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.3);
    add(nebula);
  }
}
