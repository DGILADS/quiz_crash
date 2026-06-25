import 'package:quiz_crash/domain/enums/achievement.dart';

/// Nível do jogador derivado do XP acumulado.
///
/// A curva é progressiva: cada nível exige um pouco mais de XP que o anterior
/// (ver `MetaProgressServiceImpl.levelFor`). [xpIntoLevel] e [xpForNext]
/// permitem desenhar a barra de progresso até o próximo nível.
class LevelInfo {
  /// Nível atual (1-based).
  final int level;

  /// XP acumulado dentro do nível atual.
  final int xpIntoLevel;

  /// XP necessário para avançar do nível atual para o próximo.
  final int xpForNext;

  /// XP total acumulado (todas as partidas).
  final int totalXp;

  const LevelInfo({
    required this.level,
    required this.xpIntoLevel,
    required this.xpForNext,
    required this.totalXp,
  });

  /// Progresso (0.0–1.0) dentro do nível atual.
  double get progress =>
      xpForNext <= 0 ? 1.0 : (xpIntoLevel / xpForNext).clamp(0.0, 1.0);
}

/// Estado da missão diária (reseta a cada dia).
class DailyMissionState {
  /// Descrição legível (ex: "Acerte 20 perguntas hoje").
  final String description;

  /// Progresso acumulado no dia.
  final int progress;

  /// Meta a atingir.
  final int target;

  /// Se a recompensa já foi concedida (evita XP duplicado).
  final bool claimed;

  const DailyMissionState({
    required this.description,
    required this.progress,
    required this.target,
    required this.claimed,
  });

  /// Se a meta foi atingida.
  bool get isComplete => progress >= target;
}

/// Resumo de progressão produzido ao registrar o fim de uma partida.
///
/// Consumido pelas telas de fim de partida (`GameOverScreen`/`WinScreen`)
/// para exibir XP ganho, nível, missão diária e novas conquistas.
class MetaSummary {
  /// XP ganho nesta partida (inclui bônus de missão, se concluída agora).
  final int xpGained;

  /// Nível resultante após aplicar o XP.
  final LevelInfo level;

  /// Nível antes desta partida.
  final int previousLevel;

  /// Se o jogador subiu de nível nesta partida.
  bool get leveledUp => level.level > previousLevel;

  /// Estado da missão diária após esta partida.
  final DailyMissionState mission;

  /// Se a missão diária foi concluída exatamente nesta partida.
  final bool missionJustCompleted;

  /// Conquistas desbloqueadas exatamente nesta partida.
  final List<Achievement> newAchievements;

  const MetaSummary({
    required this.xpGained,
    required this.level,
    required this.previousLevel,
    required this.mission,
    required this.missionJustCompleted,
    required this.newAchievements,
  });
}
