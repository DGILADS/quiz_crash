import 'dart:ui' show Canvas, Color, Offset, Paint;

import 'package:flame/components.dart' show Anchor, PositionComponent;
import 'package:flame/extensions.dart' show Vector2;

/// An expanding circle that fades out over 500ms, then self-removes.
class ExplosionComponent extends PositionComponent {
  double _elapsed = 0;
  bool _playing = false;

  static const double _duration = 0.5;

  ExplosionComponent() : super() {
    size = Vector2(128, 128);
    anchor = Anchor.center;
  }

  /// Starts the explosion animation at [position].
  void play(Vector2 position) {
    this.position = position;
    _playing = true;
    _elapsed = 0;
    scale = Vector2.zero();
  }

  @override
  void update(double dt) {
    if (!_playing) return;

    _elapsed += dt;

    final progress = (_elapsed / _duration).clamp(0.0, 1.0);
    // Scale from 0 → 2 over the animation
    final s = progress * 2.0;
    scale.setValues(s, s);

    if (progress >= 1.0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    if (!_playing) return;

    final progress = (_elapsed / _duration).clamp(0.0, 1.0);
    final opacity = 1.0 - progress;

    // Outer ring (orange → red gradient effect)
    final outerPaint = Paint()
      ..color = const Color(0xFFFF6B35).withValues(alpha: opacity);
    canvas.drawCircle(Offset.zero, size.x / 2, outerPaint);

    // Inner core (brighter)
    final innerPaint = Paint()
      ..color = const Color(0xFFFFAB40).withValues(alpha: opacity * 0.8);
    canvas.drawCircle(Offset.zero, size.x / 4, innerPaint);
  }
}
