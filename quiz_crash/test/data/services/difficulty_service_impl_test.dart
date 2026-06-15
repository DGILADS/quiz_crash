import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/data/services/difficulty_service_impl.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';

/// The real game_config.json phases for testing.
/// Phases: minNetCorrect = 0, 3, 4, 4, 5
final _testConfig = GameConfig(
  screen: const ScreenConfig(width: 800, height: 600),
  phases: const [
    PhaseConfig(
      number: 1,
      timeSeconds: 30,
      meteorSpeed: 1.0,
      scoreMultiplier: 1.0,
      minNetCorrect: 0,
      difficulty: 'easy',
    ),
    PhaseConfig(
      number: 2,
      timeSeconds: 28,
      meteorSpeed: 1.2,
      scoreMultiplier: 1.2,
      minNetCorrect: 3,
      difficulty: 'easy',
    ),
    PhaseConfig(
      number: 3,
      timeSeconds: 25,
      meteorSpeed: 1.5,
      scoreMultiplier: 1.5,
      minNetCorrect: 4,
      difficulty: 'medium',
    ),
    PhaseConfig(
      number: 4,
      timeSeconds: 22,
      meteorSpeed: 1.8,
      scoreMultiplier: 2.0,
      minNetCorrect: 4,
      difficulty: 'medium',
    ),
    PhaseConfig(
      number: 5,
      timeSeconds: 18,
      meteorSpeed: 2.2,
      scoreMultiplier: 3.0,
      minNetCorrect: 5,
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
    wrongAnswerTimeLoss: 3,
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
    test('netCorrect=0 returns phase 1', () {
      final player = Player(netCorrect: 0.0, phase: 0);
      final phase = service.currentPhase(player, _testConfig);
      expect(phase.number, 1);
    });

    test('netCorrect=3 returns phase 2', () {
      final player = Player(netCorrect: 3.0, phase: 0);
      final phase = service.currentPhase(player, _testConfig);
      expect(phase.number, 2);
    });

    test('netCorrect=4 returns phase 4 (skips phase 3 since 4 >= 4)', () {
      // Phase 3 minNetCorrect=4, Phase 4 minNetCorrect=4
      // The loop keeps going as long as netCorrect >= minNetCorrect,
      // so netCorrect=4 matches phases 1,2,3,4 and stops at phase 5 (minNetCorrect=5)
      // since 4 < 5. So best = phase 4.
      final player = Player(netCorrect: 4.0, phase: 0);
      final phase = service.currentPhase(player, _testConfig);
      expect(phase.number, 4);
    });

    test('netCorrect=10 returns phase 5', () {
      final player = Player(netCorrect: 10.0, phase: 0);
      final phase = service.currentPhase(player, _testConfig);
      expect(phase.number, 5);
    });

    test('netCorrect=15 returns phase 5 (capped at last phase)', () {
      final player = Player(netCorrect: 15.0, phase: 0);
      final phase = service.currentPhase(player, _testConfig);
      expect(phase.number, 5);
    });
  });

  group('shouldLevelUp', () {
    test('returns true when netCorrect crosses threshold to next phase', () {
      // Player at phase 1, netCorrect=3 → currentPhase would be phase 2
      // current.number (2) > player.phase (1) → shouldLevelUp = true
      final player = Player(netCorrect: 3.0, phase: 1);
      expect(service.shouldLevelUp(player, _testConfig), isTrue);
    });

    test('returns false when staying in same phase', () {
      // Player at phase 1, netCorrect=1 → currentPhase is still phase 1
      // current.number (1) > player.phase (1) is false
      final player = Player(netCorrect: 1.0, phase: 1);
      expect(service.shouldLevelUp(player, _testConfig), isFalse);
    });
  });

  group('difficultyForPhase', () {
    test('phase 1 returns easy', () {
      expect(service.difficultyForPhase(1), 'easy');
    });

    test('phase 3 returns medium', () {
      expect(service.difficultyForPhase(3), 'medium');
    });

    test('phase 5 returns hard', () {
      expect(service.difficultyForPhase(5), 'hard');
    });
  });
}