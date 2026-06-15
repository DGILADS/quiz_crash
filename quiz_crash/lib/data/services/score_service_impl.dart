import 'dart:math';

import 'package:quiz_crash/domain/contracts/i_score_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';

class ScoreServiceImpl implements IScoreService {
  static const int _streakBonus = 25;
  static const int _maxStreak = 5;

  @override
  int calculatePoints(
    int basePoints,
    double remainingRatio,
    int streak,
    double multiplier,
  ) {
    final bonusVelocidade = (remainingRatio * 100).floor();
    final bonusStreak = min(streak, _maxStreak) * _streakBonus;
    return ((basePoints + bonusVelocidade + bonusStreak) * multiplier).floor();
  }

  @override
  double calculateMultiplier(
    int streak,
    int maxStreak,
    double maxMultiplier,
  ) {
    final effectiveStreak = streak < maxStreak ? streak : maxStreak;
    return 1.0 + (effectiveStreak / maxStreak) * (maxMultiplier - 1.0);
  }

  @override
  Player applyCorrect(Player player, QuizResult result, GameConfig config) {
    final multiplier = calculateMultiplier(
      player.streak,
      config.score.maxStreak,
      config.score.maxMultiplier,
    );
    final points = calculatePoints(
      config.score.basePoints,
      1.0,
      player.streak,
      multiplier,
    );
    return player.addCorrect(result).copyWith(score: player.score + points);
  }

  @override
  Player applyWrong(Player player, QuizResult result, GameConfig config) {
    return player.addWrong(result);
  }
}
