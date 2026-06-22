import 'package:flame/components.dart'
    show Anchor, SpriteAnimation, SpriteAnimationComponent, SpriteAnimationData;
import 'package:flame/extensions.dart' show Vector2;

import 'package:quiz_crash/core/constants.dart'
    show EarthConstants, GameConstants;

/// Componente visual do objeto central animado — o alvo que os meteoros tentam atingir.
///
/// Usa [Anchor.center] e position no centro da região do earth para que a
/// troca de tamanho entre fases (star = 400×400, demais = 400×200) não altere
/// o alinhamento visual.
///
/// A estrela (fase inicial) usa a spritesheet completa de 50 frames para
/// animar os elementos internos (rotação frame-a-frame do asset original).
/// O centro de massa entre frames varia <1px, mantendo a estrela visualmente
/// fixa enquanto os frames ciclam. As demais fases (earth) usam animação
/// sequencial normal da spritesheet.
class EarthComponent extends SpriteAnimationComponent {
  /// Indica se o asset atual é a star (posição mais alta para caber no viewport).
  bool _isStar = false;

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
    _isStar = assetName == 'star.png';

    // Star e Earth usam a spritesheet completa (50 frames em loop).
    // A star cicla os 50 frames para animar os elementos internos
    // (rotação original do asset, frame a frame). O earth_gas usa
    // stepTime mais lento (0.12) para que a rotação 3D pareça
    // contínua em vez de uma troca brusca de frames.
    animation = await SpriteAnimation.load(
      assetName,
      SpriteAnimationData.sequenced(
        amount: cfg.amount,
        stepTime: cfg.stepTime,
        textureSize: cfg.textureSize,
      ),
    );
    playing = true;
    size = cfg.displaySize;

    // Ajusta a posição vertical conforme o asset — a estrela (400×400) precisa
    // subir 70px em relação à Terra (400×200) para não ficar cortada pelo
    // viewport de 600px de altura (antes ocupava y=220..620, com os 20px
    // inferiores cortados, o que achatava visualmente dando aspecto oval).
    position = Vector2(
      GameConstants.gameWidth / 2,
      _isStar
          ? EarthConstants.earthY + EarthConstants.earthHeight / 2 - 70
          : EarthConstants.earthY + EarthConstants.earthHeight / 2,
    );
  }

  /// Retorna os parâmetros de spritesheet e tamanho de exibição por asset.
  ///
  /// star.png: frame 140×140 (cortado de 200×200, ~51% menos transparência), display 400×400.
  /// earth_gas.png: frame 221×187 (cortado de 300×300, ~54% menos transparência), display 400×200.
  /// demais: frame 100×100, display 400×200.
  static ({int amount, double stepTime, Vector2 textureSize, Vector2 displaySize})
  _configFor(
    String assetName,
  ) {
    return switch (assetName) {
      'star.png' => (
          amount: 50,
          stepTime: 0.08,
          textureSize: Vector2(140, 140),
          displaySize: Vector2(400, 400),
        ),
      'earth_gas.png' => (
          amount: 50,
          stepTime: 0.12,
          textureSize: Vector2(221, 187),
          displaySize: Vector2(400, 200),
        ),
      _ => (
          amount: 50,
          stepTime: 0.05,
          textureSize: Vector2(100, 100),
          displaySize: Vector2(400, 200),
        ),
    };
  }
}
