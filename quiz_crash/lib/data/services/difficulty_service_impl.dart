import 'package:quiz_crash/domain/contracts/i_difficulty_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';

/// Implementação do [IDifficultyService] que consulta [GameConfig.phases].
///
/// Determina a fase atual do jogador com base no [Player.netCorrect] —
/// acertos líquidos (corretas − 0.5 × erradas). As fases no JSON têm
/// [PhaseConfig.minNetCorrect] não-decrecente; o algoritmo percorre a
/// lista até encontrar a última fase cujo requisito é satisfeito.
/// Também fornece mapeamento de número de fase → dificuldade textual.
class DifficultyServiceImpl implements IDifficultyService {
  /// Retorna a [PhaseConfig] da fase atual com base nos acertos líquidos.
  ///
  /// Percorre as fases em ordem (já ordenadas por minNetCorrect crescente)
  /// e retorna a última cujo [minNetCorrect] é ≤ [Player.netCorrect].
  /// Se nenhuma fase for elegível (não deveria acontecer — fase 1 tem
  /// minNetCorrect = 0), retorna a primeira fase como fallback.
  @override
  PhaseConfig currentPhase(Player player, GameConfig config) {
    PhaseConfig? best;
    for (final phase in config.phases) {
      if (player.netCorrect >= phase.minNetCorrect) {
        best = phase;
      } else {
        // Fases estão ordenadas por minNetCorrect crescente —
        // a primeira que falha interrompe a busca.
        break;
      }
    }
    return best ?? config.phases.first;
  }

  /// Verifica se o jogador deve subir de fase.
  ///
  /// Compara o número da fase atual (via [currentPhase]) com a fase em
  /// que o jogador está registrado ([Player.phase]). Retorna true quando
  /// a fase calculada é maior que a registrada — o jogo então dispara
  /// a transição de fase.
  @override
  bool shouldLevelUp(Player player, GameConfig config) {
    final current = currentPhase(player, config);
    return current.number > player.phase;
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
