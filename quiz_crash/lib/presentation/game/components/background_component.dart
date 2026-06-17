import 'dart:ui' show Color, Paint;

import 'package:flame/components.dart' show HasGameReference, PositionComponent, SpriteComponent;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/sprite.dart' show Sprite;

import 'package:quiz_crash/core/constants.dart' show GameConstants;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart' show QuizCrashGame;

/// Componente de fundo do jogo com parallax horizontal sutil.
///
/// Renderiza duas camadas sobrepostas: estrelas (opaca) e nebulosa
/// (semi-transparente com alpha 0.3). Ambas são carregadas como sprites
/// e adicionadas como [SpriteComponent] filhos — sem override de render.
/// O fundo ocupa a resolução fixa do jogo ([GameConstants]).
///
/// As duas camadas derivam lentamente para a direita em velocidades
/// diferentes (estrelas mais lentas que nebulosa) para sugerir
/// profundidade sem distrair o jogador. O drift pausa junto com o jogo
/// e faz wrap-around em [GameConstants.gameWidth] + 50px como rede
/// de segurança — nas velocidades atuais isso nunca é visível numa
/// partida normal.
class BackgroundComponent extends PositionComponent
    with HasGameReference<QuizCrashGame> {
  // Velocidades de drift horizontal (px/s) — devem permanecer sutis.
  static const double _starsDriftSpeed = 0.05;
  static const double _nebulaDriftSpeed = 0.2;
  // Margem além da largura da tela antes de fazer wrap-around.
  static const double _wrapMargin = 50.0;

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

  @override
  void update(double dt) {
    // Pausado: não atualiza posição nem física.
    if (game.isPaused) return;
    if (children.length < 2) return;

    final stars = children.elementAt(0) as PositionComponent;
    final nebula = children.elementAt(1) as PositionComponent;

    stars.position.x += _starsDriftSpeed * dt;
    nebula.position.x += _nebulaDriftSpeed * dt;

    final wrapLimit = GameConstants.gameWidth + _wrapMargin;
    if (stars.position.x > wrapLimit) {
      stars.position.x = 0;
    }
    if (nebula.position.x > wrapLimit) {
      nebula.position.x = 0;
    }
  }
}
