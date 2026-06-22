import 'package:quiz_crash/domain/entities/game_result.dart';
import 'package:quiz_crash/domain/entities/leaderboard_entry.dart';
import 'package:quiz_crash/domain/entities/player_profile.dart';

/// Contrato para persistência de resultados de partidas.
///
/// Opera em modo híbrido:
///   - **Local** (Hive): leitura/escrita rápida, funciona offline.
///   - **Remoto** (Supabase/PostgreSQL): leaderboard, sync entre dispositivos.
///
/// A implementação híbrida ([HybridGameRepository]) salva localmente primeiro
/// e sincroniza com o remoto quando há conexão.
abstract class IGameResultRepository {
  /// Salva o resultado de uma partida.
  ///
  /// - Se online: salva no Supabase + cache Hive.
  /// - Se offline: salva apenas no Hive (pendente de sync).
  Future<void> save(GameResult result);

  /// Retorna o histórico de partidas de um jogador.
  /// Resultados mais recentes primeiro.
  Future<List<GameResult>> getHistory(String playerId, {int limit = 50});

  /// Retorna estatísticas agregadas de um jogador.
  Future<PlayerStats> getStats(String playerId);

  /// Retorna o ranking global (leaderboard).
  /// Requer conexão com Supabase. Fallback para ranking local.
  Future<List<LeaderboardEntry>> getLeaderboard({int limit = 100});

  /// Sincroniza partidas locais pendentes com o servidor remoto.
  /// Deve ser chamado após o login ou quando a conexão for restabelecida.
  Future<SyncResult> sync();

  /// Salva o perfil do jogador localmente (Hive).
  Future<void> saveProfile(PlayerProfile profile);

  /// Carrega o perfil do jogador do cache local.
  Future<PlayerProfile?> loadProfile(String playerId);
}

/// Resultado da operação de sincronização.
class SyncResult {
  final int synced;
  final int failed;
  final List<String> errors;

  const SyncResult({
    this.synced = 0,
    this.failed = 0,
    this.errors = const [],
  });

  bool get isSuccessful => failed == 0;
}
