import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';

abstract class IScoreService {
  int calculatePoints(
      int basePoints, double remainingRatio, int streak, double multiplier, double maxTimeBonus);
  double calculateMultiplier(
      int streak, int maxStreak, double maxMultiplier);
  Player applyCorrect(
      Player player, QuizResult result, double remainingRatio, GameConfig config);
  Player applyWrong(
      Player player, QuizResult result, GameConfig config);
}
