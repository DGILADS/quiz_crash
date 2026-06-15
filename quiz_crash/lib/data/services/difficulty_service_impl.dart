import 'package:quiz_crash/domain/contracts/i_difficulty_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';

class DifficultyServiceImpl implements IDifficultyService {
  @override
  PhaseConfig currentPhase(Player player, GameConfig config) {
    PhaseConfig? best;
    for (final phase in config.phases) {
      if (player.netCorrect >= phase.minNetCorrect) {
        best = phase;
      } else {
        break;
      }
    }
    return best ?? config.phases.first;
  }

  @override
  bool shouldLevelUp(Player player, GameConfig config) {
    final current = currentPhase(player, config);
    return current.number > player.phase;
  }

  @override
  String difficultyForPhase(int phase) {
    if (phase <= 2) return 'easy';
    if (phase <= 4) return 'medium';
    return 'hard';
  }
}
