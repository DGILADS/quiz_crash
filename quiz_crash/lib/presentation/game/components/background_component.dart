import 'dart:ui' show Canvas, Color, Paint, Rect;

import 'package:flame/components.dart' show PositionComponent;
import 'package:flame/extensions.dart' show Vector2;

import 'package:quiz_crash/core/constants.dart' show GameConstants;

class BackgroundComponent extends PositionComponent {
  final Paint _paint = Paint()..color = const Color(0xFF0A0A2E);

  BackgroundComponent() : super() {
    size = Vector2(GameConstants.gameWidth, GameConstants.gameHeight);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), _paint);
  }
}
