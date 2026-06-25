import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/data/services/score_service_impl.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';

/// A minimal [GameConfig] for testing score calculations.
GameConfig _testConfig({
  int basePoints = 100,
  int streakBonus = 25,
  int maxStreak = 5,
  double maxMultiplier = 3.0,
}) {
  return GameConfig(
    screen: const ScreenConfig(width: 800, height: 600),
    phases: [
      const PhaseConfig(
        number: 1,
        timeSeconds: 30,
        meteorSpeed: 1.0,
        scoreMultiplier: 1.0,
        minNetCorrect: 0,
        difficulty: 'easy',
      ),
    ],
    score: ScoreConfig(
      basePoints: basePoints,
      streakBonus: streakBonus,
      maxStreak: maxStreak,
      maxMultiplier: maxMultiplier,
    ),
    penalty: const PenaltyConfig(
      wrongAnswerTimeLoss: 3,
      wrongAnswerNetLoss: 0.5,
    ),
    debounce: const DebounceConfig(answerTapMs: 300, pauseButtonMs: 500),
  );
}

const _result = QuizResult('q1', 0, true, 1000.0);

void main() {
  late ScoreServiceImpl service;

  setUp(() {
    service = ScoreServiceImpl();
  });

  group('calculateMultiplier', () {
    test('streak 0 returns multiplier 1.0', () {
      expect(service.calculateMultiplier(0, 5, 3.0), 1.0);
    });

    test('streak 5 (at maxStreak) returns maxMultiplier', () {
      // effectiveStreak = min(5, 5) = 5
      // 1.0 + (5/5) * (3.0 - 1.0) = 1.0 + 2.0 = 3.0
      expect(service.calculateMultiplier(5, 5, 3.0), 3.0);
    });

    test('streak 10 (above maxStreak) caps at maxMultiplier', () {
      // effectiveStreak = min(10, 5) = 5
      // 1.0 + (5/5) * (3.0 - 1.0) = 3.0
      expect(service.calculateMultiplier(10, 5, 3.0), 3.0);
    });

    test('streak 3 returns multiplier between 1.0 and maxMultiplier', () {
      final result = service.calculateMultiplier(3, 5, 3.0);
      // 1.0 + (3/5) * 2.0 = 1.0 + 1.2 = 2.2
      expect(result, greaterThan(1.0));
      expect(result, lessThan(3.0));
      expect(result, closeTo(2.2, 0.001));
    });
  });

  group('applyCorrect', () {
    test('increments score, streak, and correctAnswers', () {
      final player = Player(score: 0, streak: 2, correctAnswers: 5);
      final config = _testConfig();

      final updated = service.applyCorrect(player, _result, 1.0, config);

      expect(updated.streak, 3);
      expect(updated.correctAnswers, 6);
      expect(updated.score, greaterThan(0));
    });

    test('applies phase scoreMultiplier on top of streak multiplier', () {
      // Config com 2 fases: fase 1 (×1.0) e fase 2 (×2.0).
      final config = GameConfig(
        screen: const ScreenConfig(width: 800, height: 600),
        phases: [
          const PhaseConfig(
            number: 1,
            timeSeconds: 30,
            meteorSpeed: 1.0,
            scoreMultiplier: 1.0,
            minNetCorrect: 0,
            difficulty: 'easy',
          ),
          const PhaseConfig(
            number: 2,
            timeSeconds: 30,
            meteorSpeed: 1.0,
            scoreMultiplier: 2.0,
            minNetCorrect: 0,
            difficulty: 'easy',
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

      // Mesmo jogador (streak 0), mas em fases diferentes.
      final phase1 = const Player(phase: 0, streak: 0);
      final phase2 = const Player(phase: 1, streak: 0);

      final score1 = service.applyCorrect(phase1, _result, 1.0, config).score;
      final score2 = service.applyCorrect(phase2, _result, 1.0, config).score;

      // Fase 2 (×2.0) deve pontuar exatamente o dobro da fase 1 (×1.0).
      expect(score2, score1 * 2);
    });
  });

  group('applyWrong', () {
    test('resets streak to 0 and increments wrongAnswers', () {
      final player = Player(score: 500, streak: 4, wrongAnswers: 2);
      final config = _testConfig();

      final updated = service.applyWrong(player, _result, config);

      expect(updated.streak, 0);
      expect(updated.wrongAnswers, 3);
      // Score unchanged
      expect(updated.score, 500);
    });
  });

  group('calculatePoints', () {
    test('ratio=1.0 gives full time bonus (capped at maxTimeBonus)', () {
      // basePoints=100, bonusVelocidade = (1.0 * 60).floor() = 60 (capped)
      // bonusStreak = min(3, 5) * 25 = 75
      // multiplier = 1.0 + (3/5)*(3.0-1.0) = 2.2
      // total = (100 + 60 + 75) * 2.2 = 235 * 2.2 = 517.0 → 517
      final points = service.calculatePoints(100, 1.0, 3, 2.2, 60);
      expect(points, 517);
    });

    test('ratio=0.0 gives no time bonus, just base+streak', () {
      // basePoints=100, bonusVelocidade = (0.0 * 60).floor() = 0
      // bonusStreak = min(3, 5) * 25 = 75
      // total = (100 + 0 + 75) * 2.2 = 175 * 2.2 = 385.0 → 385
      final points = service.calculatePoints(100, 0.0, 3, 2.2, 60);
      expect(points, 385);
    });
  });
}