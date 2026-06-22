import 'package:flame/components.dart'
    show Anchor, SpriteAnimation, SpriteAnimationComponent, SpriteAnimationData;
import 'package:flame/extensions.dart' show Vector2;

import 'package:quiz_crash/core/constants.dart'
    show EarthConstants, GameConstants;

/// Personagem animado que emerge detrás da Terra após o game-over.
///
/// A spritesheet `azedo/persona_spritesheet.png` contém 4 frames de 480×560
/// em sequência horizontal. O componente é renderizado com `priority: 10`
/// para ficar na frente de todos os objetos do jogo (Earth, meteoros, HUD).
///
/// A animação começa com o personagem fora da tela (abaixo) e sobe
/// suavemente com easing cúbico até a posição final, onde a base fica
/// 10% da altura da tela abaixo da borda inferior da Terra.
class PersonaAnimationComponent extends SpriteAnimationComponent {
  /// Duração da animação de subida (emergência).
  static const double _emergeDuration = 1.8; // segundos

  /// Tamanho renderizado do personagem.
  static final Vector2 componentSize = Vector2(250, 320);

  /// Posição Y alvo — base do sprite a 10% da altura da tela abaixo da
  /// borda inferior da Terra.
  static double get targetY =>
      EarthConstants.earthY +
      EarthConstants.earthHeight +
      GameConstants.gameHeight * 0.1;

  /// Altura renderizada do componente.
  static double get componentHeight => componentSize.y;

  /// Posição inicial abaixo da tela.
  static double get _startY =>
      GameConstants.gameHeight + componentSize.y * 0.6;

  bool _hasEmerged = false;
  double _elapsed = 0;
  bool _balaoSignaled = false;

  /// Callback disparado quando o personagem termina de emergir.
  /// Usado pelo GameOverState para exibir o balão.
  void Function()? onEmerged;

  PersonaAnimationComponent({this.onEmerged})
      : super(
          anchor: Anchor.bottomCenter,
          size: componentSize,
          priority: 10, // frente de todos os objetos do jogo
        );

  @override
  Future<void> onLoad() async {
    try {
      animation = await SpriteAnimation.load(
        'azedo/persona_spritesheet.png',
        SpriteAnimationData.sequenced(
          amount: 4,
          stepTime: 0.2,
          textureSize: Vector2(480, 560),
        ),
      );
    } catch (e) {
      // Asset não encontrado ou formato inválido — não trava o jogo.
      // ignore: avoid_print
      print('PersonaAnimationComponent: failed to load sprite ($e)');
    }

    // Começa abaixo da tela — "escondido" atrás da Terra.
    position = Vector2(GameConstants.gameWidth / 2, _startY);
    playing = animation != null;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!_hasEmerged) {
      _elapsed += dt;
      final progress = (_elapsed / _emergeDuration).clamp(0.0, 1.0);

      // Ease-out cúbico: suave no início, desacelera no fim.
      final eased = 1.0 - (1.0 - progress) * (1.0 - progress) * (1.0 - progress);

      final currentY = _startY + (targetY - _startY) * eased;
      position = Vector2(GameConstants.gameWidth / 2, currentY);

      if (progress >= 1.0) {
        _hasEmerged = true;
        position = Vector2(GameConstants.gameWidth / 2, targetY);

        if (!_balaoSignaled) {
          _balaoSignaled = true;
          onEmerged?.call();
        }
      }
    }
  }

  /// Reinicia o componente para uma nova exibição.
  void reset() {
    _hasEmerged = false;
    _elapsed = 0;
    _balaoSignaled = false;
    position = Vector2(GameConstants.gameWidth / 2, _startY);
  }
}
