import 'package:quiz_crash/domain/entities/meta_progress.dart';
import 'package:quiz_crash/domain/enums/achievement.dart';

/// Armazenamento chave-valor mínimo para a progressão meta.
///
/// Abstrai o backend de persistência (Hive em produção, in-memory em testes)
/// para que `MetaProgressServiceImpl` seja testável sem dependências de
/// plataforma.
abstract class MetaStore {
  Object? get(String key);
  void put(String key, Object value);
}

/// Estatísticas finais de uma partida, usadas para calcular XP e avaliar
/// conquistas/missão.
class GameStats {
  final int score;
  final int phaseReached; // 1-based
  final int correctAnswers;
  final int wrongAnswers;
  final int maxStreak;

  const GameStats({
    required this.score,
    required this.phaseReached,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.maxStreak,
  });
}

/// Serviço de progressão meta: XP/nível persistente, missão diária e
/// conquistas. Tudo é persistido entre sessões via [MetaStore].
abstract class IMetaProgressService {
  /// Nível atual derivado do XP acumulado.
  LevelInfo currentLevel();

  /// Estado atual da missão diária (resetada por data).
  DailyMissionState currentMission();

  /// Conquistas já desbloqueadas.
  Set<Achievement> unlockedAchievements();

  /// Registra o fim de uma partida: aplica XP, atualiza missão diária,
  /// avalia conquistas e retorna o resumo para a tela de fim de partida.
  MetaSummary recordGameResult(GameStats stats);
}
