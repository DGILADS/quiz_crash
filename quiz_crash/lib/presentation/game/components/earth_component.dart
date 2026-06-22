import 'package:flame/components.dart'
    show Anchor, SpriteAnimation, SpriteAnimationComponent, SpriteAnimationData;
import 'package:flame/extensions.dart' show Vector2;

import 'package:quiz_crash/core/constants.dart'
    show EarthConstants, GameConstants;

/// Componente visual do objeto central animado — o alvo que os meteoros tentam atingir.
///
/// Usa [Anchor.center] e position no centro da região do earth para que a
/// troca de tamanho entre fases (star = 200×200, demais = 400×200) não altere
/// o alinhamento visual.
class EarthComponent extends SpriteAnimationComponent {
  EarthComponent()
      : super(
          anchor: Anchor.center,
          position: Vector2(
            GameConstants.gameWidth / 2,
            EarthConstants.earthY + EarthConstants.earthHeight / 2,
          ),
          size: Vector2(EarthConstants.earthWidth, EarthConstants.earthHeight),
        );

  @override
  Future<void> onLoad() async {
    await _loadSprite('star.png');
  }

  /// Troca o sprite animado para o asset indicado por [assetName].
  ///
  /// Chamado pelo [PlayingState] ao iniciar a partida e a cada avanço de fase.
  Future<void> changeToSprite(String assetName) async {
    await _loadSprite(assetName);
  }

  Future<void> _loadSprite(String assetName) async {
    final cfg = _configFor(assetName);
    animation = await SpriteAnimation.load(
      assetName,
      SpriteAnimationData.sequenced(
        amount: cfg.amount,
        stepTime: 0.05,
        textureSize: cfg.textureSize,
      ),
    );
    // Ajusta o tamanho de exibição por asset:
    // star usa 200×200 (quadrado = proporção natural do frame, sem distorção oval)
    // demais usam 400×200 (wide, igual ao comportamento histórico da earth)
    size = cfg.displaySize;
  }

  /// Retorna os parâmetros de spritesheet e tamanho de exibição por asset.
  ///
  /// star.png: frame 200×200, display 200×200 — mantém esfera circular.
  /// earth_gas.png: frame 300×300, display 400×200.
  /// demais: frame 100×100, display 400×200.
  static ({int amount, Vector2 textureSize, Vector2 displaySize}) _configFor(
    String assetName,
  ) {
    return switch (assetName) {
      'star.png' => (
          amount: 50,
          textureSize: Vector2(200, 200),
          displaySize: Vector2(200, 200),
        ),
      'earth_gas.png' => (
          amount: 50,
          textureSize: Vector2(300, 300),
          displaySize: Vector2(400, 200),
        ),
      _ => (
          amount: 50,
          textureSize: Vector2(100, 100),
          displaySize: Vector2(400, 200),
        ),
    };
  }
}
