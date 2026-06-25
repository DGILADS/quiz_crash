import 'dart:math' show Random;

import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/data/services/powerup_service_impl.dart';
import 'package:quiz_crash/domain/entities/game_config.dart' show PowerUpConfig;
import 'package:quiz_crash/domain/enums/power_up_type.dart';

void main() {
  const config = PowerUpConfig(
    spawnChance: 1.0,
    slowMoSeconds: 6.0,
    slowMoFactor: 0.5,
    doublePointsAnswers: 3,
  );

  late PowerUpServiceImpl service;

  setUp(() => service = PowerUpServiceImpl(config));

  group('inventory', () {
    test('grant increases count; activate consumes one', () {
      expect(service.countOf(PowerUpType.shield), 0);
      service.grant(PowerUpType.shield);
      service.grant(PowerUpType.shield);
      expect(service.countOf(PowerUpType.shield), 2);

      expect(service.activate(PowerUpType.shield), isTrue);
      expect(service.countOf(PowerUpType.shield), 1);
    });

    test('activate with empty inventory returns false', () {
      expect(service.activate(PowerUpType.slowMo), isFalse);
    });

    test('reset clears inventory and effects', () {
      service.grant(PowerUpType.doublePoints);
      service.activate(PowerUpType.doublePoints);
      service.reset();
      expect(service.countOf(PowerUpType.doublePoints), 0);
      expect(service.pointsMultiplier, 1);
      expect(service.shieldActive, isFalse);
    });
  });

  group('shield', () {
    test('consumeShield only succeeds while active', () {
      service.grant(PowerUpType.shield);
      service.activate(PowerUpType.shield);
      expect(service.shieldActive, isTrue);
      expect(service.consumeShield(), isTrue);
      expect(service.shieldActive, isFalse);
      expect(service.consumeShield(), isFalse);
    });
  });

  group('slow-mo', () {
    test('activate sets timeScale below 1.0 and decays with tick', () {
      service.grant(PowerUpType.slowMo);
      service.activate(PowerUpType.slowMo);
      expect(service.timeScale, 0.5);
      expect(service.slowMoRemaining, 6.0);

      service.tick(6.0); // esgota a duração
      expect(service.slowMoRemaining, 0.0);
      expect(service.timeScale, 1.0);
    });
  });

  group('double points', () {
    test('pointsMultiplier is 2 until the window is consumed', () {
      service.grant(PowerUpType.doublePoints);
      service.activate(PowerUpType.doublePoints);
      expect(service.pointsMultiplier, 2);

      // Consome os 3 acertos da janela.
      service.onCorrectAnswer();
      service.onCorrectAnswer();
      expect(service.pointsMultiplier, 2);
      service.onCorrectAnswer();
      expect(service.pointsMultiplier, 1);
      expect(service.doublePointsRemaining, 0);
    });
  });

  group('maybeGrant', () {
    test('spawnChance 1.0 always grants a power-up', () {
      final type = service.maybeGrant(Random(42));
      expect(type, isNotNull);
      expect(service.countOf(type!), 1);
    });

    test('spawnChance 0.0 never grants', () {
      final none = PowerUpServiceImpl(const PowerUpConfig(spawnChance: 0.0));
      expect(none.maybeGrant(Random(1)), isNull);
    });
  });
}
