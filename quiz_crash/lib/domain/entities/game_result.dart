/// Resultado completo de uma partida — usado para histórico, estatísticas
/// e sincronização com Supabase/Hive.
///
/// Entidade imutável de domínio puro (sem dependências Flutter/Hive/Supabase).
/// Criada ao final de cada partida em [GameOverState] e persistida via
/// [IGameResultRepository].
class GameResult {
  /// Identificador único (UUID). Null até a primeira persistência.
  final String? id;

  /// ID do jogador. 'local' para jogadores sem conta.
  final String playerId;

  /// Nome do jogador no momento da partida (snapshot).
  final String playerName;

  /// Timestamp do início da partida.
  final DateTime playedAt;

  /// Duração total da partida em segundos.
  final int durationSeconds;

  /// Fase máxima alcançada (1–5).
  final int phaseReached;

  /// Total de respostas corretas.
  final int correctAnswers;

  /// Total de respostas incorretas.
  final int wrongAnswers;

  /// Pontuação final.
  final int score;

  /// Precisão percentual (0–100). Calculada como
  /// (correctAnswers / totalAnswers) * 100.
  final double accuracy;

  const GameResult({
    this.id,
    required this.playerId,
    required this.playerName,
    required this.playedAt,
    required this.durationSeconds,
    required this.phaseReached,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.score,
    required this.accuracy,
  });

  /// Cria uma cópia com [id] definido (após persistência remota).
  GameResult copyWithId(String newId) {
    return GameResult(
      id: newId,
      playerId: playerId,
      playerName: playerName,
      playedAt: playedAt,
      durationSeconds: durationSeconds,
      phaseReached: phaseReached,
      correctAnswers: correctAnswers,
      wrongAnswers: wrongAnswers,
      score: score,
      accuracy: accuracy,
    );
  }

  /// Número total de perguntas respondidas.
  int get totalAnswers => correctAnswers + wrongAnswers;
}

/// Estatísticas agregadas do jogador.
class PlayerStats {
  final int totalGames;
  final int bestScore;
  final double averageScore;
  final double bestAccuracy;
  final double averageAccuracy;
  final int bestPhase;
  final int totalCorrect;
  final int totalWrong;
  final int totalTimeSeconds;

  const PlayerStats({
    this.totalGames = 0,
    this.bestScore = 0,
    this.averageScore = 0,
    this.bestAccuracy = 0,
    this.averageAccuracy = 0,
    this.bestPhase = 0,
    this.totalCorrect = 0,
    this.totalWrong = 0,
    this.totalTimeSeconds = 0,
  });

  double get accuracy =>
      (totalCorrect + totalWrong) > 0
          ? (totalCorrect / (totalCorrect + totalWrong)) * 100
          : 0.0;
}
