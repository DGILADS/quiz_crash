import 'package:quiz_crash/domain/contracts/i_difficulty_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';

/// Mock do [IDifficultyService] para testes.
///
/// Hand-written (sem mockito/mocktail). Resolve a fase atual com base no
/// `player.phase` e nos [PhaseConfig]s do [GameConfig]. O test pode customizar
/// as fases injetando um [GameConfig] com `phases` diferentes (ex: menos fases,
/// `minNetCorrect` menor para acelerar progressão).
/// Para stubar `shouldLevelUp` sempre como `true`, sobrescreva em subclasse.
class MockDifficultyService implements IDifficultyService {
  /// Retorna o [PhaseConfig] correspondente à fase atual do [player].
  ///
  /// Faz clamp de `player.phase` no intervalo `[0, config.phases.length - 1]`
  /// para evitar índice fora dos limites.
  @override
  PhaseConfig currentPhase(Player player, GameConfig config) {
    final phaseIndex = (player.phase).clamp(0, config.phases.length - 1);
    return config.phases[phaseIndex];
  }

  /// Verifica se o [player] acumulou acertos suficientes na fase atual (não precisam ser consecutivos).
  ///
  /// Retorna `false` se já estiver na última fase ou se `config.phases` estiver vazio.
  /// Para forçar level-up nos testes, aumente `player.phaseCorrects` até
  /// `phase.correctsToAdvance` no [GameConfig] injetado.
  @override
  bool shouldLevelUp(Player player, GameConfig config) {
    if (config.phases.isEmpty) return false;
    final lastPhaseIndex = config.phases.length - 1;
    final currentPhaseIndex = (player.phase).clamp(0, lastPhaseIndex);
    if (currentPhaseIndex >= lastPhaseIndex) return false;
    final phase = config.phases[currentPhaseIndex];
    return player.phaseCorrects >= phase.correctsToAdvance;
  }

  /// Mapeia número da fase para string de dificuldade.
  ///
  /// Fases 0–2 → 'easy', 3–4 → 'medium', 5+ → 'hard'.
  @override
  String difficultyForPhase(int phase) {
    if (phase <= 2) return 'easy';
    if (phase <= 4) return 'medium';
    return 'hard';
  }
}
