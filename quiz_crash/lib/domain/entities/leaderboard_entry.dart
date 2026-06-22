/// Entrada do leaderboard — posição de um jogador no ranking global.
///
/// Entidade imutável de domínio puro. Populada por queries no Supabase
/// (view `leaderboard` no PostgreSQL) ou localmente via Hive para o
/// ranking offline.
class LeaderboardEntry {
  /// Posição no ranking (1-based).
  final int rank;

  /// Nome do jogador.
  final String playerName;

  /// Melhor pontuação do jogador.
  final int bestScore;

  /// Total de partidas jogadas.
  final int totalGames;

  /// Precisão média do jogador (0–100).
  final double averageAccuracy;

  const LeaderboardEntry({
    required this.rank,
    required this.playerName,
    required this.bestScore,
    required this.totalGames,
    required this.averageAccuracy,
  });
}
