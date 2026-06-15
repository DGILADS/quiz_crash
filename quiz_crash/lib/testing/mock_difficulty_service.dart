import 'package:quiz_crash/domain/contracts/i_difficulty_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';

class MockDifficultyService implements IDifficultyService {
  @override
  PhaseConfig currentPhase(Player player, GameConfig config) {
    final phaseIndex = (player.phase).clamp(0, config.phases.length - 1);
    return config.phases[phaseIndex];
  }

  @override
  bool shouldLevelUp(Player player, GameConfig config) {
    if (config.phases.isEmpty) return false;
    final lastPhaseIndex = config.phases.length - 1;
    final currentPhaseIndex = (player.phase).clamp(0, lastPhaseIndex);
    if (currentPhaseIndex >= lastPhaseIndex) return false;
    final phase = config.phases[currentPhaseIndex];
    return player.netCorrect >= phase.minNetCorrect;
  }

  @override
  String difficultyForPhase(int phase) {
    if (phase <= 2) return 'easy';
    if (phase <= 4) return 'medium';
    return 'hard';
  }
}
