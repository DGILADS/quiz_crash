import 'dart:math' show Random, pi, cos, sin;
import 'dart:ui' show Canvas, Color, ColorFilter, Paint, BlendMode;

import 'package:flame/components.dart'
    show Anchor, PositionComponent;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/sprite.dart' show Sprite;

/// Componente container que dispara rajadas de partículas de curta duração.
///
/// Cada partícula ([_Particle]) voa para fora com velocidade e ângulo
/// aleatórios e desaparece em ~600ms (fade-out via alpha). Não há pool
/// explícito — partículas são criadas sob demanda e se auto-removem
/// quando `_life <= 0`.
///
/// **Render:** cada [_Particle] carrega o sprite `meteor_small.png` e o
/// renderiza no [Canvas] com [ColorFilter] (alpha decrescente + cor da fase).
///
/// Use [burst] para emitir um conjunto de partículas em [origin].
class ParticleComponent extends PositionComponent {
  final Random _rng = Random();

  /// Cria [count] partículas em [origin] com a [color] especificada.
  ///
  /// Cada partícula recebe ângulo aleatório (0 a 2π) e velocidade entre
  /// 60 e 180 px/s, resultando em dispersão radial.
  void burst(Vector2 origin, int count, Color color) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * 2 * pi;
      final speed = 60 + _rng.nextDouble() * 120;
      final velocity = Vector2(cos(angle) * speed, sin(angle) * speed);
      add(_Particle(origin, velocity, color));
    }
  }
}

/// Partícula individual — voa para fora e desaparece com fade-out.
///
/// **Ciclo de vida:** nasce em [origin] com [velocity] radial → move-se
/// a cada frame (`position += velocity * dt`) → alpha diminui linearmente
/// (`_life` de 0.6s até 0) → auto-remove do parent quando `_life <= 0`.
///
/// **Render:** sprite `meteor_small.png` desenhado no [Canvas] com
/// [ColorFilter.mode] usando alpha proporcional à vida restante.
class _Particle extends PositionComponent {
  final Vector2 velocity;
  final Color color;
  double _life = 0.6; // vida em segundos — fade-out linear até 0.
  Sprite? _sprite;

  _Particle(Vector2 origin, this.velocity, this.color) {
    position = origin.clone();
    size = Vector2(8, 8);
    anchor = Anchor.center;
  }

  @override
  Future<void> onLoad() async {
    _sprite = await Sprite.load('meteor_small.png');
  }

  @override
  void update(double dt) {
    // Movimento linear: posição += velocidade × delta time.
    position.add(velocity * dt);
    // Reduz vida restante; auto-remove quando expira.
    _life -= dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }

  /// Renderiza o sprite com alpha proporcional à vida restante.
  ///
  /// O alpha é calculado como `_life / 0.6` (vai de 1.0 a 0.0) e aplicado
  /// via [ColorFilter.mode] com [BlendMode.srcIn].
  @override
  void render(Canvas canvas) {
    final sprite = _sprite;
    if (sprite == null) return;

    final alpha = (_life / 0.6).clamp(0.0, 1.0);
    final paint = Paint()
      ..colorFilter = ColorFilter.mode(
        color.withValues(alpha: alpha),
        BlendMode.srcIn,
      );
    sprite.render(canvas, size: size, overridePaint: paint);
  }
}
