import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';

/// Contrato para cálculo de pontuação e aplicação de efeitos de acerto/erro.
///
/// Aplica a fórmula de pontuação definida em `game_config.json`:
/// `(basePoints + timeBonus + streakBonus) × multiplier`.
///
/// - **Bônus de velocidade**: proporcional ao tempo restante (`remainingRatio`).
/// - **Bônus de sequência**: `streak × 25`, cap em 5 acertos consecutivos.
/// - **Multiplicador**: escala de 1.0 até `maxMultiplier` conforme a streak.
///
/// Respostas erradas penalizam com perda de tempo (−3s) e penalidade
/// no netCorrect (−0.5). A implementação real está em [ScoreServiceImpl].
/// Em testes, [MockScoreService] replica a mesma lógica de forma isolada.
abstract class IScoreService {
  /// Calcula os pontos brutos de uma resposta correta.
  ///
  /// [remainingRatio] é a fração do tempo restante (0.0 a 1.0).
  /// [maxTimeBonus] é o bônus máximo por velocidade (vem do config).
  /// [multiplier] é o multiplicador de streak (vem de [calculateMultiplier]).
  /// Retorna um inteiro (arredondado para baixo com `.floor()`).
  int calculatePoints(
      int basePoints, double remainingRatio, int streak, double multiplier, double maxTimeBonus);

  /// Calcula o multiplicador baseado na sequência de acertos ([streak]).
  ///
  /// Fórmula: `1.0 + (streak / maxStreak) × (maxMultiplier - 1.0)`.
  /// Se [streak] ≥ [maxStreak], retorna o [maxMultiplier] diretamente.
  double calculateMultiplier(
      int streak, int maxStreak, double maxMultiplier);

  /// Aplica o efeito de uma resposta correta no estado do [player].
  ///
  /// Calcula pontos via [calculatePoints], incrementa o score e a streak
  /// do jogador, registra o resultado no histórico e retorna um novo
  /// [Player] imutável (via `copyWith`).
  Player applyCorrect(
      Player player, QuizResult result, double remainingRatio, GameConfig config);

  /// Aplica o efeito de uma resposta errada no estado do [player].
  ///
  /// Reseta a streak, registra o erro no histórico e retorna um novo
  /// [Player] imutável. A penalidade de tempo (−3s) e netCorrect (−0.5)
  /// é aplicada diretamente no [Player] pela camada de game state.
  Player applyWrong(
      Player player, QuizResult result, GameConfig config);
}
