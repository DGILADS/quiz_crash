import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:quiz_crash/domain/contracts/i_game_result_repository.dart';
import 'package:quiz_crash/domain/entities/game_result.dart';
import 'package:quiz_crash/domain/entities/leaderboard_entry.dart';
import 'package:quiz_crash/domain/entities/player_profile.dart';

/// Implementação remota do [IGameResultRepository] via Supabase.
///
/// Fornece persistência de partidas no PostgreSQL do Supabase e consulta
/// ao leaderboard global. Métodos de leitura local ([getHistory],
/// [getStats], [saveProfile], [loadProfile]) não são implementados aqui
/// — são delegados à camada Hive pelo [HybridGameRepository].
///
/// [sync] é no-op: a sincronização é orquestrada pelo repositório híbrido.
class SupabaseGameRepository implements IGameResultRepository {
  final SupabaseClient _client;
  final Uuid _uuid;

  SupabaseGameRepository({
    SupabaseClient? client,
    Uuid? uuid,
  })  : _client = client ?? Supabase.instance.client,
        _uuid = uuid ?? const Uuid();

  // ---------------------------------------------------------------------------
  // Implementados (remoto)
  // ---------------------------------------------------------------------------

  /// Insere o resultado da partida na tabela `games` do Supabase.
  ///
  /// Gera um UUID se [result.id] for null. O resultado é enviado
  /// diretamente ao servidor — cache Hive é responsabilidade do
  /// [HybridGameRepository].
  @override
  Future<void> save(GameResult result) async {
    final id = result.id ?? _uuid.v4();

    try {
      await _client.from('games').insert({
        'id': id,
        'player_id': result.playerId,
        'player_name': result.playerName,
        'played_at': result.playedAt.toIso8601String(),
        'duration_seconds': result.durationSeconds,
        'phase_reached': result.phaseReached,
        'correct_answers': result.correctAnswers,
        'wrong_answers': result.wrongAnswers,
        'score': result.score,
        'accuracy': result.accuracy,
      });
    } catch (e) {
      // ignore: avoid_print
      print('SupabaseGameRepository.save erro: $e');
      rethrow;
    }
  }

  /// Consulta o leaderboard global via view `leaderboard` do Supabase.
  ///
  /// A view `leaderboard` deve expor as colunas: rank, player_name,
  /// best_score, total_games, average_accuracy.
  /// Ordenação decrescente por `best_score` — jogadores com maior
  /// pontuação primeiro.
  @override
  Future<List<LeaderboardEntry>> getLeaderboard({int limit = 100}) async {
    try {
      final response = await _client
          .from('leaderboard')
          .select()
          .limit(limit)
          .order('best_score', ascending: false);

      return (response as List<dynamic>).map((row) {
        final map = row as Map<String, dynamic>;
        return LeaderboardEntry(
          rank: (map['rank'] as num?)?.toInt() ?? 0,
          playerName: map['player_name'] as String? ?? '',
          bestScore: (map['best_score'] as num?)?.toInt() ?? 0,
          totalGames: (map['total_games'] as num?)?.toInt() ?? 0,
          averageAccuracy:
              (map['average_accuracy'] as num?)?.toDouble() ?? 0.0,
        );
      }).toList();
    } catch (e) {
      // ignore: avoid_print
      print('SupabaseGameRepository.getLeaderboard erro: $e');
      return [];
    }
  }

  // ---------------------------------------------------------------------------
  // Não implementados (delegados ao Hive / repositório híbrido)
  // ---------------------------------------------------------------------------

  @override
  Future<List<GameResult>> getHistory(String playerId, {int limit = 50}) {
    throw UnimplementedError(
      'getHistory é delegado ao HiveGameRepository. '
      'Use HybridGameRepository para acesso híbrido.',
    );
  }

  @override
  Future<PlayerStats> getStats(String playerId) {
    throw UnimplementedError(
      'getStats é delegado ao HiveGameRepository. '
      'Use HybridGameRepository para acesso híbrido.',
    );
  }

  /// No-op: a sincronização de partidas pendentes é orquestrada pelo
  /// [HybridGameRepository], que coordena Hive (local) e Supabase (remoto).
  @override
  Future<SyncResult> sync() async {
    return const SyncResult(synced: 0);
  }

  @override
  Future<void> saveProfile(PlayerProfile profile) {
    throw UnimplementedError(
      'saveProfile é delegado ao HiveGameRepository. '
      'Perfis são persistidos localmente via Hive.',
    );
  }

  @override
  Future<PlayerProfile?> loadProfile(String playerId) {
    throw UnimplementedError(
      'loadProfile é delegado ao HiveGameRepository. '
      'Use HybridGameRepository para acesso híbrido.',
    );
  }
}
