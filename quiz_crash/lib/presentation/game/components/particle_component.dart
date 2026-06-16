import 'dart:math' show Random, pi, cos, sin;
import 'dart:ui' show Canvas, Color, ColorFilter, Paint, BlendMode;

import 'package:flame/components.dart'
    show Anchor, PositionComponent;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/sprite.dart' show Sprite;

/// Container component that spawns short-lived particle bursts.
///
/// Call [burst] to emit a set of small sprites that fly outward
/// with random velocity and fade out over 600ms.
class ParticleComponent extends PositionComponent {
  /// Creates [count] particles at [origin] with the given [color].
  void burst(Vector2 origin, int count, Color color) {
    final rng = Random();
    for (int i = 0; i < count; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final speed = 60 + rng.nextDouble() * 120;
      final velocity = Vector2(cos(angle) * speed, sin(angle) * speed);
      add(_Particle(origin, velocity, color));
    }
  }
}

/// A single particle — flies outward and fades.
class _Particle extends PositionComponent {
  final Vector2 velocity;
  final Color color;
  double _life = 0.6;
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
    position.add(velocity * dt);
    _life -= dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }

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
