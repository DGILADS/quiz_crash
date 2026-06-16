import 'package:quiz_crash/domain/contracts/i_score_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';

class MockScoreService implements IScoreService {
  @override
  int calculatePoints(int basePoints, double remainingRatio, int streak,
      double multiplier, double maxTimeBonus) {
    final streakBonus = streak * 25;
    return (basePoints * remainingRatio * multiplier).round() + streakBonus;
  }

  @override
  double calculateMultiplier(
      int streak, int maxStreak, double maxMultiplier) {
    if (streak >= maxStreak) return maxMultiplier;
    return 1.0 + (streak / maxStreak) * (maxMultiplier - 1.0);
  }

  @override
  Player applyCorrect(
      Player player, QuizResult result, double remainingRatio, GameConfig config) {
    final multiplier = calculateMultiplier(
        player.streak, config.score.maxStreak, config.score.maxMultiplier);
    final points = calculatePoints(
      config.score.basePoints,
      remainingRatio,
      player.streak,
      multiplier,
      config.score.maxTimeBonus,
    );
    return player.addCorrect(result).copyWith(score: player.score + points);
  }

  @override
  Player applyWrong(Player player, QuizResult result, GameConfig config) {
    return player.addWrong(result);
  }
}
