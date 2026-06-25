import 'package:quiz_crash/domain/contracts/i_score_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';

/// Mock do [IScoreService] para testes.
///
/// Hand-written (sem mockito/mocktail). Calcula pontuação, multiplicador de
/// streak e aplica acertos/erros no [Player] usando a mesma lógica do serviço
/// real. O test pode customizar a [GameConfig] passada como parâmetro para
/// alterar `basePoints`, `maxStreak` e `maxMultiplier`.
/// Para stubar retornos fixos, sobrescreva [calculatePoints] ou [applyCorrect]
/// em uma subclasse.
class MockScoreService implements IScoreService {
  /// Calcula pontos de uma resposta correta.
  ///
  /// Fórmula: `(basePoints × remainingRatio × multiplier).arredondado + streakBonus`.
  /// `streakBonus` = 25 pontos por streak acumulado.
  @override
  int calculatePoints(int basePoints, double remainingRatio, int streak,
      double multiplier, double maxTimeBonus) {
    final streakBonus = streak * 25;
    return (basePoints * remainingRatio * multiplier).round() + streakBonus;
  }

  /// Calcula o multiplicador baseado no streak atual.
  ///
  /// Interpola linearmente entre 1.0 e [maxMultiplier] conforme o streak
  /// se aproxima de [maxStreak]. Se streak ≥ maxStreak, retorna [maxMultiplier].
  @override
  double calculateMultiplier(
      int streak, int maxStreak, double maxMultiplier) {
    if (streak >= maxStreak) return maxMultiplier;
    return 1.0 + (streak / maxStreak) * (maxMultiplier - 1.0);
  }

  /// Aplica uma resposta correta ao [player]: incrementa streak, adiciona pontos.
  ///
  /// Usa [config.score] para `basePoints`, `maxStreak`, `maxMultiplier` e
  /// `maxTimeBonus`. Retorna novo [Player] com score atualizado.
  @override
  Player applyCorrect(
      Player player, QuizResult result, double remainingRatio, GameConfig config) {
    final multiplier = calculateMultiplier(
        player.streak, config.score.maxStreak, config.score.maxMultiplier);
    // Inclui o multiplicador da fase atual — paridade com ScoreServiceImpl.
    final phaseIndex = player.phase.clamp(0, config.phases.length - 1);
    final phaseMultiplier = config.phases[phaseIndex].scoreMultiplier;
    final points = calculatePoints(
      config.score.basePoints,
      remainingRatio,
      player.streak,
      multiplier * phaseMultiplier,
      config.score.maxTimeBonus,
    );
    return player.addCorrect(result).copyWith(score: player.score + points);
  }

  /// Aplica uma resposta errada ao [player]: reseta streak, registra erro.
  ///
  /// Não subtrai pontos — apenas chama [player.addWrong].
  @override
  Player applyWrong(Player player, QuizResult result, GameConfig config) {
    return player.addWrong(result);
  }
}
