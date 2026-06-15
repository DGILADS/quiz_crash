import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';

abstract class IDifficultyService {
  PhaseConfig currentPhase(Player player, GameConfig config);
  bool shouldLevelUp(Player player, GameConfig config);
  String difficultyForPhase(int phase);
}
