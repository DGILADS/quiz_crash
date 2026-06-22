import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/data/services/difficulty_service_impl.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';

/// Configuração de teste com 5 fases e correctsToAdvance=3 para todas.
final _testConfig = GameConfig(
  screen: const ScreenConfig(width: 800, height: 600),
  phases: const [
    PhaseConfig(
      number: 1,
      timeSeconds: 120,
      meteorSpeed: 1.0,
      scoreMultiplier: 1.0,
      minNetCorrect: 0,
      correctsToAdvance: 3,
      sprite: 'star.png',
      difficulty: 'easy',
    ),
    PhaseConfig(
      number: 2,
      timeSeconds: 100,
      meteorSpeed: 1.15,
      scoreMultiplier: 1.2,
      minNetCorrect: 6,
      correctsToAdvance: 3,
      sprite: 'galaxy.png',
      difficulty: 'easy',
    ),
    PhaseConfig(
      number: 3,
      timeSeconds: 80,
      meteorSpeed: 1.30,
      scoreMultiplier: 1.5,
      minNetCorrect: 8,
      correctsToAdvance: 3,
      sprite: 'earth_gas.png',
      difficulty: 'medium',
    ),
    PhaseConfig(
      number: 4,
      timeSeconds: 60,
      meteorSpeed: 1.45,
      scoreMultiplier: 2.0,
      minNetCorrect: 8,
      correctsToAdvance: 3,
      sprite: 'earth_islands.png',
      difficulty: 'medium',
    ),
    PhaseConfig(
      number: 5,
      timeSeconds: 40,
      meteorSpeed: 1.60,
      scoreMultiplier: 3.0,
      minNetCorrect: 10,
      correctsToAdvance: 3,
      sprite: 'earth.png',
      difficulty: 'hard',
    ),
  ],
  score: const ScoreConfig(
    basePoints: 100,
    streakBonus: 25,
    maxStreak: 5,
    maxMultiplier: 3.0,
  ),
  penalty: const PenaltyConfig(
    wrongAnswerTimeLoss: 5,
    wrongAnswerNetLoss: 0.5,
  ),
  debounce: const DebounceConfig(answerTapMs: 300, pauseButtonMs: 500),
);

void main() {
  late DifficultyServiceImpl service;

  setUp(() {
    service = DifficultyServiceImpl();
  });

  group('currentPhase', () {
    test('player.phase=0 returns phase 1 (star)', () {
      final player = const Player(phase: 0);
      final phase = service.currentPhase(player, _testConfig);
      expect(phase.number, 1);
      expect(phase.sprite, 'star.png');
      expect(phase.timeSeconds, 120);
    });

    test('player.phase=1 returns phase 2 (galaxy)', () {
      final player = const Player(phase: 1);
      final phase = service.currentPhase(player, _testConfig);
      expect(phase.number, 2);
      expect(phase.sprite, 'galaxy.png');
      expect(phase.timeSeconds, 100);
    });

    test('player.phase=2 returns phase 3 (earth_gas)', () {
      final player = const Player(phase: 2);
      final phase = service.currentPhase(player, _testConfig);
      expect(phase.number, 3);
      expect(phase.sprite, 'earth_gas.png');
    });

    test('player.phase=3 returns phase 4 (earth_islands)', () {
      final player = const Player(phase: 3);
      final phase = service.currentPhase(player, _testConfig);
      expect(phase.number, 4);
      expect(phase.sprite, 'earth_islands.png');
    });

    test('player.phase=4 returns phase 5 (earth)', () {
      final player = const Player(phase: 4);
      final phase = service.currentPhase(player, _testConfig);
      expect(phase.number, 5);
      expect(phase.sprite, 'earth.png');
      expect(phase.timeSeconds, 40);
    });

    test('player.phase beyond max is clamped to last phase', () {
      final player = const Player(phase: 99);
      final phase = service.currentPhase(player, _testConfig);
      expect(phase.number, 5);
    });
  });

  group('shouldLevelUp', () {
    test('returns true when phaseCorrects reaches correctsToAdvance', () {
      // 3 corrects total in phase 1 → should advance
      final player = const Player(phase: 0, phaseCorrects: 3);
      expect(service.shouldLevelUp(player, _testConfig), isTrue);
    });

    test('returns false when phaseCorrects is below threshold', () {
      final player = const Player(phase: 0, phaseCorrects: 2);
      expect(service.shouldLevelUp(player, _testConfig), isFalse);
    });

    test('returns false when phaseCorrects is 0', () {
      final player = const Player(phase: 0, phaseCorrects: 0);
      expect(service.shouldLevelUp(player, _testConfig), isFalse);
    });

    test('returns false when already at last phase (phase 4 = index of phase 5)', () {
      final player = const Player(phase: 4, phaseCorrects: 99);
      expect(service.shouldLevelUp(player, _testConfig), isFalse);
    });

    test('returns true for phase 3 with 3 corrects', () {
      final player = const Player(phase: 3, phaseCorrects: 3);
      expect(service.shouldLevelUp(player, _testConfig), isTrue);
    });

    test('wrong answer does NOT reset phaseCorrects', () {
      // Simulate: 2 corrects then 1 wrong — phaseCorrects preserved
      var player = const Player(phase: 0, phaseCorrects: 2);
      expect(service.shouldLevelUp(player, _testConfig), isFalse);
      // Wrong answer does NOT reset phaseCorrects (nova regra: não precisa ser consecutivo)
      player = player.copyWith(phaseCorrects: 2);
      expect(service.shouldLevelUp(player, _testConfig), isFalse);
    });
  });

  group('difficultyForPhase', () {
    test('phase 1 returns easy', () {
      expect(service.difficultyForPhase(1), 'easy');
    });

    test('phase 2 returns easy', () {
      expect(service.difficultyForPhase(2), 'easy');
    });

    test('phase 3 returns medium', () {
      expect(service.difficultyForPhase(3), 'medium');
    });

    test('phase 4 returns medium', () {
      expect(service.difficultyForPhase(4), 'medium');
    });

    test('phase 5 returns hard', () {
      expect(service.difficultyForPhase(5), 'hard');
    });
  });

  group('phase progression flow', () {
    test('3 corrects in phase 1 triggers level-up', () {
      var player = const Player(phase: 0, phaseCorrects: 0);

      // 1st correct
      player = player.copyWith(phaseCorrects: player.phaseCorrects + 1);
      expect(service.shouldLevelUp(player, _testConfig), isFalse);

      // 2nd correct
      player = player.copyWith(phaseCorrects: player.phaseCorrects + 1);
      expect(service.shouldLevelUp(player, _testConfig), isFalse);

      // 3rd correct → level up
      player = player.copyWith(phaseCorrects: player.phaseCorrects + 1);
      expect(service.shouldLevelUp(player, _testConfig), isTrue);

      // Advance phase and reset phaseCorrects
      player = player.copyWith(phase: player.phase + 1, phaseCorrects: 0);
      expect(player.phase, 1);
      expect(service.currentPhase(player, _testConfig).sprite, 'galaxy.png');
    });

    test('wrong answer does not reset progress toward level-up', () {
      var player = const Player(phase: 0, phaseCorrects: 2);
      expect(service.shouldLevelUp(player, _testConfig), isFalse);

      // Wrong answer → phaseCorrects preserved (não precisa ser consecutivo)
      player = player.copyWith(phaseCorrects: 2);
      expect(service.shouldLevelUp(player, _testConfig), isFalse);

      // Only 1 more correct needed (not 3 from scratch)
      player = player.copyWith(phaseCorrects: 3);
      expect(service.shouldLevelUp(player, _testConfig), isTrue);
    });

    test('complete 5-phase progression requires 15 total corrects (no errors)', () {
      var player = const Player(phase: 0, phaseCorrects: 0);

      for (int expectedPhase = 0; expectedPhase < 4; expectedPhase++) {
        expect(player.phase, expectedPhase);
        // Earn 3 corrects
        for (int i = 0; i < 3; i++) {
          player = player.copyWith(phaseCorrects: player.phaseCorrects + 1);
        }
        expect(service.shouldLevelUp(player, _testConfig), isTrue);
        player = player.copyWith(
          phase: player.phase + 1,
          phaseCorrects: 0,
        );
      }

      // Now in phase 5 (index 4)
      expect(player.phase, 4);
      expect(service.currentPhase(player, _testConfig).sprite, 'earth.png');
      // 3 more corrects complete the game
      player = player.copyWith(phaseCorrects: 3);
      // Last phase — shouldLevelUp always false
      expect(service.shouldLevelUp(player, _testConfig), isFalse);
    });
  });
}
