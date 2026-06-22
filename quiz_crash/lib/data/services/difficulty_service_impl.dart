import 'package:quiz_crash/domain/contracts/i_difficulty_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';

/// Implementação do [IDifficultyService] baseada em acertos acumulados por fase.
///
/// A fase atual é determinada diretamente por [Player.phase] (índice 0-based
/// em [GameConfig.phases]). O avanço de fase ocorre quando o jogador acumula
/// [PhaseConfig.correctsToAdvance] acertos na fase atual —
/// erros NÃO reiniciam o contador ([Player.phaseCorrects] é preservado em [Player.addWrong]).
class DifficultyServiceImpl implements IDifficultyService {
  /// Retorna a [PhaseConfig] da fase atual usando [Player.phase] como índice.
  ///
  /// [player.phase] é 0-based: 0 = fase 1, 4 = fase 5. Clamped ao intervalo
  /// válido de [config.phases] para evitar acesso fora dos limites.
  @override
  PhaseConfig currentPhase(Player player, GameConfig config) {
    final index = player.phase.clamp(0, config.phases.length - 1);
    return config.phases[index];
  }

  /// Verifica se o jogador deve subir de fase.
  ///
  /// Retorna true quando [player.phaseCorrects] atinge o limiar da fase atual
  /// ([PhaseConfig.correctsToAdvance]) e o jogador ainda não está na última fase.
  /// Os acertos não precisam ser consecutivos — erros não resetam o contador.
  @override
  bool shouldLevelUp(Player player, GameConfig config) {
    if (player.phase >= config.phases.length - 1) return false;
    final phase = currentPhase(player, config);
    return player.phaseCorrects >= phase.correctsToAdvance;
  }

  /// Mapeia número da fase para string de dificuldade.
  ///
  /// Fases 1-2 → easy, 3-4 → medium, 5+ → hard.
  /// Usado pelo repositório para filtrar questões por dificuldade.
  @override
  String difficultyForPhase(int phase) {
    if (phase <= 2) return 'easy';
    if (phase <= 4) return 'medium';
    return 'hard';
  }
}
