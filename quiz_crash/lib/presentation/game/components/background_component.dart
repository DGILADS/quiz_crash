import 'dart:ui' show Canvas, Paint;

import 'package:flame/components.dart'
    show HasGameReference, PositionComponent;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/sprite.dart' show Sprite;

import 'package:quiz_crash/core/constants.dart' show GameConstants;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Componente de fundo do jogo.
///
/// Renderiza a nebulosa na porção superior da tela (altura: [nebulaHeight])
/// para não interferir visualmente com os componentes de pergunta e resposta
/// do quiz na parte inferior. Usa duas cópias lado a lado para cobrir a tela
/// continuamente durante o drift horizontal sutil.
class BackgroundComponent extends PositionComponent
    with HasGameReference<QuizCrashGame> {
  /// Altura da nebulosa no canvas (px). A área abaixo fica escura/lisa
  /// para não competir com o overlay de perguntas e respostas.
  static const double nebulaHeight = 280;

  static const double _driftSpeed = 0.1;

  late final _TiledLayer _layer;

  BackgroundComponent() : super() {
    priority = -10;
    size = Vector2(GameConstants.gameWidth, GameConstants.gameHeight);
  }

  @override
  Future<void> onLoad() async {
    final sprite = await Sprite.load('background_nebula.png');

    final spriteSize = Vector2(
      GameConstants.gameWidth,
      nebulaHeight,
    );

    _layer = _TiledLayer(
      sprite: sprite,
      spriteSize: spriteSize,
      paint: Paint(),
    );
    add(_layer);
  }

  @override
  void update(double dt) {
    if (game.isPaused) return;
    _layer.drift(dt, _driftSpeed);
  }
}

/// Uma camada de fundo com 2 tiles que se alternam para cobrir
/// continuamente a largura da tela durante o drift horizontal.
class _TiledLayer extends PositionComponent {
  _TiledLayer({
    required Sprite sprite,
    required Vector2 spriteSize,
    required Paint paint,
  }) {
    final w = spriteSize.x;
    for (int i = 0; i < 2; i++) {
      add(_Tile(
        sprite: sprite,
        size: Vector2(w, spriteSize.y),
        position: Vector2(i * w - w, 0),
        paint: paint,
      ));
    }
  }

  void drift(double dt, double speed) {
    if (children.length < 2) return;
    final w = (children.elementAt(0) as _Tile).size.x;

    for (int i = 0; i < 2; i++) {
      final tile = children.elementAt(i) as _Tile;
      tile.position.x += speed * dt;

      if (tile.position.x >= w) {
        tile.position.x -= w * 2;
      } else if (tile.position.x <= -w) {
        tile.position.x += w * 2;
      }
    }
  }
}

/// Um tile individual que desenha um [Sprite] no canvas.
class _Tile extends PositionComponent {
  final Sprite sprite;
  final Paint _paint;

  _Tile({
    required this.sprite,
    required super.size,
    required super.position,
    required this._paint,
  });

  @override
  void render(Canvas canvas) {
    sprite.render(
      canvas,
      position: Vector2.zero(),
      size: size,
      overridePaint: _paint,
    );
  }
}
