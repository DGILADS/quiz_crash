import 'dart:math';

import 'package:quiz_crash/domain/contracts/i_score_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';

/// Implementação do [IScoreService] com a fórmula de pontuação do jogo.
///
/// Fórmula: `(basePoints + timeBonus + streakBonus) × multiplier`
/// - **timeBonus**: proporcional ao tempo restante (quanto mais rápido, maior)
/// - **streakBonus**: bônus por acertos consecutivos, capado em [_maxStreak]
/// - **multiplier**: cresce com a streak, 1.0 a [maxMultiplier]
/// - **penalidade**: resposta errada zera streak e reduz netCorrect em 0.5
///   (o [Player.addWrong] já aplica isso; aqui apenas delegamos)
class ScoreServiceImpl implements IScoreService {
  /// Bônus por acerto consecutivo (pontos por nível de streak).
  static const int _streakBonus = 25;
  /// Streak máxima que contribui para o bônus (evita crescimento infinito).
  static const int _maxStreak = 5;

  /// Calcula a pontuação de uma resposta correta usando a fórmula completa.
  ///
  /// `(basePoints + timeBonus + streakBonus) × multiplier`, onde:
  /// - [remainingRatio]: fração do tempo restante (0.0–1.0), usada no bônus
  /// - [streak]: streak atual, capada implicitamente em [_maxStreak]
  /// - [multiplier]: já calculado por [calculateMultiplier]
  /// - [maxTimeBonus]: teto do bônus de velocidade
  @override
  int calculatePoints(
    int basePoints,
    double remainingRatio,
    int streak,
    double multiplier,
    double maxTimeBonus,
  ) {
    // Garante que remainingRatio fique em [0.0, 1.0] — defesa contra dt inválido.
    final cappedRatio = remainingRatio.clamp(0.0, 1.0);
    // Bônus proporcional ao tempo restante, capado em maxTimeBonus.
    final bonusVelocidade =
        (cappedRatio * maxTimeBonus).clamp(0.0, maxTimeBonus).floor();
    // Bônus de streak: streak (capada) × pontos por nível.
    final bonusStreak = min(streak, _maxStreak) * _streakBonus;
    // Soma base + bônus e aplica multiplicador da fase.
    return ((basePoints + bonusVelocidade + bonusStreak) * multiplier).floor();
  }

  /// Calcula o multiplicador de pontuação baseado na streak atual.
  ///
  /// Interpola linearmente de 1.0 até [maxMultiplier] conforme a streak
  /// se aproxima de [maxStreak]. Ex: maxStreak=5, maxMultiplier=3.0 →
  /// streak 0 = 1.0, streak 5 = 3.0.
  @override
  double calculateMultiplier(
    int streak,
    int maxStreak,
    double maxMultiplier,
  ) {
    final effectiveStreak = streak < maxStreak ? streak : maxStreak;
    return 1.0 + (effectiveStreak / maxStreak) * (maxMultiplier - 1.0);
  }

  /// Aplica os efeitos de uma resposta correta no jogador.
  ///
  /// Calcula multiplicador e pontos, depois atualiza o [Player] com
  /// [Player.addCorrect] (incrementa streak, netCorrect, etc.) e
  /// adiciona os pontos ao score.
  @override
  Player applyCorrect(
      Player player, QuizResult result, double remainingRatio, GameConfig config) {
    final streakMultiplier = calculateMultiplier(
      player.streak,
      config.score.maxStreak,
      config.score.maxMultiplier,
    );

    // Multiplicador da fase atual (cresce de 1.0 na fase 1 até 3.0 na fase 5).
    // Antes era ignorado no score: fases avançadas pontuavam quase igual à
    // fase 1. Agora é combinado com o multiplicador de streak para que o
    // progresso de fase tenha payoff real na pontuação.
    final phaseIndex = player.phase.clamp(0, config.phases.length - 1);
    final phaseMultiplier = config.phases[phaseIndex].scoreMultiplier;

    final points = calculatePoints(
      config.score.basePoints,
      remainingRatio,
      player.streak,
      streakMultiplier * phaseMultiplier,
      config.score.maxTimeBonus,
    );
    return player.addCorrect(result).copyWith(score: player.score + points);
  }

  /// Aplica os efeitos de uma resposta errada no jogador.
  ///
  /// A penalidade real (zerar streak, −0.5 netCorrect) é aplicada pelo
  /// próprio [Player.addWrong]. O [ScoreServiceImpl] apenas delega —
  /// a pontuação numérica não é reduzida diretamente aqui.
  @override
  Player applyWrong(Player player, QuizResult result, GameConfig config) {
    return player.addWrong(result);
  }
}
