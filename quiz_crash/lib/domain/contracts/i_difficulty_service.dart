import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';

/// Contrato para progressão de dificuldade e configuração de fases.
///
/// O jogo tem 5 fases com dificuldade crescente (definidas em
/// `game_config.json`). Este contrato abstrai a lógica de: consultar a
/// fase atual do jogador, decidir se ele deve avançar de fase e mapear
/// número de fase → string de dificuldade (`easy`/`medium`/`hard`).
///
/// Permite trocar a fórmula de progressão sem alterar a camada de
/// presentation. Em testes, [MockDifficultyService] simula a lógica real.
abstract class IDifficultyService {
  /// Retorna a [PhaseConfig] da fase atual do [player].
  ///
  /// O índice da fase é obtido de `player.phase` e limitado ao intervalo
  /// válido de `config.phases`. Se o jogador estiver além da última fase,
  /// retorna a configuração da última fase disponível.
  PhaseConfig currentPhase(Player player, GameConfig config);

  /// Verifica se o [player] atingiu os critérios para avançar de fase.
  ///
  /// O critério principal é `player.netCorrect >= phase.minNetCorrect`.
  /// Retorna `false` se o jogador já estiver na última fase ou se a lista
  /// de fases estiver vazia.
  bool shouldLevelUp(Player player, GameConfig config);

  /// Mapeia o número da [phase] para uma string de dificuldade.
  ///
  /// Fases 0–2 → `easy`, 3–4 → `medium`, 5+ → `hard`.
  /// Usado para filtrar questões por dificuldade ao carregar do repositório.
  String difficultyForPhase(int phase);
}
