import 'dart:ui' show Canvas, Color, Paint, Rect;

import 'package:flame/components.dart' show PositionComponent;
import 'package:flame/extensions.dart' show Vector2;

import 'package:quiz_crash/core/constants.dart'
    show EarthConstants, GameConstants;

class EarthComponent extends PositionComponent {
  final Paint _paint = Paint()..color = const Color(0xFF2E7D32);

  EarthComponent()
      : super(
          position: Vector2(
            (GameConstants.gameWidth - EarthConstants.earthWidth) / 2,
            EarthConstants.earthY,
          ),
        ) {
    size = Vector2(EarthConstants.earthWidth, EarthConstants.earthHeight);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), _paint);
  }
}
