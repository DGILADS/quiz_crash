import 'dart:math' show Random;
import 'dart:ui' show Canvas, Color, ColorFilter, Paint, BlendMode;

import 'package:flame/components.dart'
    show Anchor, HasGameReference, PositionComponent;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/sprite.dart' show Sprite;

import 'package:quiz_crash/core/constants.dart'
    show EarthConstants, MeteorConstants;
import 'package:quiz_crash/domain/entities/meteor.dart' show Meteor;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

class MeteorComponent extends PositionComponent
    with HasGameReference<QuizCrashGame> {
  final Meteor meteor;
  final Paint _paint = Paint()
    ..color = const Color(0xFF808080)
    ..isAntiAlias = true;

  Sprite? _sprite;
  Sprite? _spriteSmall;
  Sprite? _spriteLarge;

  bool _shaking = false;
  double _shakeTimer = 0;
  final Vector2 _shakeOffset = Vector2.zero();

  MeteorComponent({required this.meteor}) : super();

  @override
  Future<void> onLoad() async {
    size = Vector2(MeteorConstants.meteorWidth, MeteorConstants.meteorHeight);
    anchor = Anchor.center;
    position = Vector2(meteor.x, meteor.y);
    final results = await Future.wait([
      Sprite.load('meteor_small.png'),
      Sprite.load('meteor_large.png'),
    ]);
    _spriteSmall = results[0];
    _spriteLarge = results[1];
    _applyPhaseColor(meteor.phase);
  }

  @override
  void update(double dt) {
    if (game.isPaused) return;

    // Shake mechanic
    if (_shaking) {
      _shakeTimer -= dt;
      if (_shakeTimer <= 0) {
        _shaking = false;
        _shakeOffset.setValues(0, 0);
      } else {
        _shakeOffset.setValues(
          (Random().nextDouble() - 0.5) * 10,
          (Random().nextDouble() - 0.5) * 10,
        );
      }
    }

    // Move meteor downward
    meteor.y += meteor.speed * dt;
    position
      ..x = meteor.x + _shakeOffset.x
      ..y = meteor.y + _shakeOffset.y;

    // Collision with earth
    if (meteor.y >= EarthConstants.earthY - 30) {
      meteor.hasCollided = true;
      game.eventBus.emit(GameEvent.gameOver);
    }
  }

  void reset(double x, double speed, int phase) {
    meteor.x = x;
    meteor.y = MeteorConstants.spawnY;
    meteor.speed = speed;
    meteor.phase = phase;
    meteor.hasCollided = false;
    position.setValues(x, MeteorConstants.spawnY);
    _applyPhaseColor(phase);
  }

  void shake() {
    _shaking = true;
    _shakeTimer = 0.3;
  }

  void _applyPhaseColor(int phase) {
    final color = switch (phase) {
      1 => const Color(0xFF9E9E9E), // gray
      2 => const Color(0xFFFF9800), // orange
      3 => const Color(0xFFF44336), // red
      4 => const Color(0xFFFF5722), // deepOrange
      _ => const Color(0xFFFFFFFF), // white (phase 5+)
    };
    _paint.colorFilter = ColorFilter.mode(color, BlendMode.srcATop);
    _sprite = phase <= 3 ? _spriteSmall : _spriteLarge;
  }

  @override
  void render(Canvas canvas) {
    _sprite?.render(canvas, size: size, overridePaint: _paint);
  }
}
