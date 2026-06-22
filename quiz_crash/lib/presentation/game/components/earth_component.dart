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
/// A estrela (fase inicial) usa um frame único da spritesheet com rotação
/// via [angle], evitando o jitter dos 50 frames (bbox varia ~7px entre frames).
/// As demais fases (earth) usam animação sequencial normal da spritesheet.
class EarthComponent extends SpriteAnimationComponent {
  /// Velocidade de rotação da estrela em radianos/segundo.
  /// 2 rad/s ≈ 3.14s por volta completa.
  static const double _starRotationSpeed = 2.0;

  /// Indica se o asset atual é a star (rotação via angle) ou earth (spritesheet).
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

  @override
  void update(double dt) {
    super.update(dt);
    if (_isStar) {
      // Rotação contínua no próprio eixo — suave, sem jitter de frames.
      angle += dt * _starRotationSpeed;
    }
  }

  Future<void> _loadSprite(String assetName) async {
    final cfg = _configFor(assetName);
    _isStar = assetName == 'star.png';

    if (_isStar) {
      // Star: carrega apenas o primeiro frame da spritesheet (evita o
      // jitter de posicionamento entre os 50 frames) e usa rotação
      // via angle para um giro suave e contínuo no próprio eixo.
      animation = await SpriteAnimation.load(
        assetName,
        SpriteAnimationData.sequenced(
          amount: 1,
          stepTime: 1.0,
          textureSize: cfg.textureSize,
        ),
      );
      playing = false; // sem avanço de frames — rotação é via angle
    } else {
      // Earth: spritesheet animada normalmente (50 frames em loop).
      animation = await SpriteAnimation.load(
        assetName,
        SpriteAnimationData.sequenced(
          amount: cfg.amount,
          stepTime: 0.05,
          textureSize: cfg.textureSize,
        ),
      );
      playing = true;
    }
    angle = 0; // reset angle para evitar rotação residual do asset anterior
    size = cfg.displaySize;
  }

  /// Retorna os parâmetros de spritesheet e tamanho de exibição por asset.
  ///
  /// star.png: frame 200×200, display 400×400 — estrela 2× maior, quadrado sem distorção.
  /// earth_gas.png: frame 300×300, display 400×200.
  /// demais: frame 100×100, display 400×200.
  static ({int amount, Vector2 textureSize, Vector2 displaySize}) _configFor(
    String assetName,
  ) {
    return switch (assetName) {
      'star.png' => (
          amount: 50,
          textureSize: Vector2(200, 200),
          displaySize: Vector2(400, 400),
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
