import 'package:hive/hive.dart';

import 'package:quiz_crash/data/hive/hive_boxes.dart';
import 'package:quiz_crash/data/hive/models/hive_game_result.dart';
import 'package:quiz_crash/domain/entities/game_result.dart';
import 'package:quiz_crash/domain/entities/leaderboard_entry.dart';

/// Repositório local (Hive) para resultados de partidas.
///
/// Fornece persistência offline rápida. Operações de sync (getUnsynced,
/// markAsSynced) são usadas pelo [HybridGameRepository] para integrar
/// com o Supabase quando há conexão.
class HiveGameRepository {
  final Box<HiveGameResult> _box;

  HiveGameRepository() : _box = Hive.box<HiveGameResult>(HiveBoxes.games);

  /// Salva o resultado de uma partida no Hive.
  ///
  /// Converte [GameResult] para [HiveGameResult], adiciona à box e
  /// retorna o [HiveGameResult] criado (com key atribuída pelo Hive).
  Future<void> save(GameResult result) async {
    final hiveResult = HiveGameResult.fromDomain(result);
    await _box.add(hiveResult);
  }

  /// Retorna o histórico de partidas de um jogador, ordenado por
  /// [playedAt] decrescente (mais recentes primeiro).
  Future<List<GameResult>> getHistory(String playerId, {int limit = 50}) async {
    final results = _box.values
        .where((r) => r.playerId == playerId)
        .toList()
      ..sort((a, b) => b.playedAt.compareTo(a.playedAt));

    final limited = results.take(limit);
    return limited.map((r) => r.toDomain()).toList();
  }

  /// Calcula estatísticas agregadas de um jogador a partir de todas
  /// as partidas armazenadas na box.
  Future<PlayerStats> getStats(String playerId) async {
    final games = _box.values.where((r) => r.playerId == playerId).toList();

    if (games.isEmpty) return const PlayerStats();

    final totalGames = games.length;
    final bestScore =
        games.map((g) => g.score).reduce((a, b) => a > b ? a : b);
    final averageScore = games.map((g) => g.score).reduce((a, b) => a + b) /
        totalGames;
    final bestAccuracy =
        games.map((g) => g.accuracy).reduce((a, b) => a > b ? a : b);
    final averageAccuracy =
        games.map((g) => g.accuracy).reduce((a, b) => a + b) / totalGames;
    final bestPhase =
        games.map((g) => g.phaseReached).reduce((a, b) => a > b ? a : b);
    final totalCorrect =
        games.map((g) => g.correctAnswers).reduce((a, b) => a + b);
    final totalWrong =
        games.map((g) => g.wrongAnswers).reduce((a, b) => a + b);
    final totalTimeSeconds =
        games.map((g) => g.durationSeconds).reduce((a, b) => a + b);

    return PlayerStats(
      totalGames: totalGames,
      bestScore: bestScore,
      averageScore: averageScore,
      bestAccuracy: bestAccuracy,
      averageAccuracy: averageAccuracy,
      bestPhase: bestPhase,
      totalCorrect: totalCorrect,
      totalWrong: totalWrong,
      totalTimeSeconds: totalTimeSeconds,
    );
  }

  /// Retorna o ranking global (leaderboard) calculado localmente.
  ///
  /// Agrupa partidas por [playerId], calcula o melhor score de cada
  /// jogador, ordena de forma decrescente e atribui posições (1-based).
  Future<List<LeaderboardEntry>> getLeaderboard({int limit = 100}) async {
    // Agrupa por playerId.
    final Map<String, List<HiveGameResult>> grouped = {};
    for (final r in _box.values) {
      grouped.putIfAbsent(r.playerId, () => []).add(r);
    }

    // Calcula o melhor score e precisão média por jogador.
    final entries = <LeaderboardEntry>[];
    for (final entry in grouped.entries) {
      final games = entry.value;
      final bestScore =
          games.map((g) => g.score).reduce((a, b) => a > b ? a : b);
      final totalGames = games.length;
      final averageAccuracy =
          games.map((g) => g.accuracy).reduce((a, b) => a + b) / totalGames;
      final playerName = games.first.playerName;

      entries.add(LeaderboardEntry(
        rank: 0, // preenchido após ordenação
        playerName: playerName,
        bestScore: bestScore,
        totalGames: totalGames,
        averageAccuracy: averageAccuracy,
      ));
    }

    // Ordena por bestScore decrescente.
    entries.sort((a, b) => b.bestScore.compareTo(a.bestScore));
    final limited = entries.take(limit).toList();

    // Atribui ranks (1-based).
    for (var i = 0; i < limited.length; i++) {
      limited[i] = LeaderboardEntry(
        rank: i + 1,
        playerName: limited[i].playerName,
        bestScore: limited[i].bestScore,
        totalGames: limited[i].totalGames,
        averageAccuracy: limited[i].averageAccuracy,
      );
    }

    return limited;
  }

  /// Retorna todas as partidas ainda não sincronizadas com o servidor remoto.
  Future<List<GameResult>> getUnsynced() async {
    return _box.values
        .where((r) => !r.synced)
        .map((r) => r.toDomain())
        .toList();
  }

  /// Marca as partidas com os [ids] fornecidos como sincronizadas.
  ///
  /// Percorre a box e chama [HiveObject.save] em cada entrada cujo
  /// [HiveGameResult.id] esteja na lista informada.
  Future<void> markAsSynced(List<String> ids) async {
    final idSet = ids.toSet();
    for (final r in _box.values) {
      if (idSet.contains(r.id)) {
        r.synced = true;
        await r.save();
      }
    }
  }
}
