import 'package:quiz_crash/data/hive/repositories/hive_game_repository.dart';
import 'package:quiz_crash/data/hive/repositories/hive_player_repository.dart';
import 'package:quiz_crash/data/supabase/supabase_game_repository.dart';
import 'package:quiz_crash/domain/contracts/i_game_result_repository.dart';
import 'package:quiz_crash/domain/entities/game_result.dart';
import 'package:quiz_crash/domain/entities/leaderboard_entry.dart';
import 'package:quiz_crash/domain/entities/player_profile.dart';

/// Repositório híbrido que combina persistência local (Hive) e remota
/// (Supabase/PostgreSQL) para resultados de partidas.
///
/// Estratégia de operação:
///   - **Escrita**: salva localmente primeiro (rápido, offline-safe).
///     Se autenticado, tenta sincronizar com o Supabase em segundo plano.
///   - **Leitura (histórico)**: sempre do Hive (mais rápido).
///   - **Leaderboard**: tenta Supabase primeiro; fallback para ranking local.
///   - **Sync**: push de partidas não sincronizadas do Hive para o Supabase.
///
/// Oferece degradação graciosa: quando offline, todas as operações
/// funcionam usando apenas o cache Hive local.
class HybridGameRepository implements IGameResultRepository {
  final HiveGameRepository _local;
  final SupabaseGameRepository _remote;
  final HivePlayerRepository _playerRepo;
  final Future<bool> Function() _isAuthenticated;

  HybridGameRepository({
    required HiveGameRepository local,
    required SupabaseGameRepository remote,
    required HivePlayerRepository playerRepo,
    required Future<bool> Function() isAuthenticated,
  })  : _local = local,
        _remote = remote,
        _playerRepo = playerRepo,
        _isAuthenticated = isAuthenticated;

  // ---------------------------------------------------------------------------
  // Escrita — local primeiro, remoto em segundo plano
  // ---------------------------------------------------------------------------

  @override
  Future<void> save(GameResult result) async {
    // Salva localmente (sempre funciona, offline-safe).
    await _local.save(result);

    // Se autenticado, tenta salvar no Supabase.
    if (await _isAuthenticated()) {
      try {
        await _remote.save(result);
        await _local.markAsSynced(
          result.id != null ? [result.id!] : [],
        );
      } catch (_) {
        // Falha na rede — será sincronizado depois via sync().
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Leitura — local (rápido)
  // ---------------------------------------------------------------------------

  @override
  Future<List<GameResult>> getHistory(String playerId, {int limit = 50}) {
    return _local.getHistory(playerId, limit: limit);
  }

  @override
  Future<PlayerStats> getStats(String playerId) {
    return _local.getStats(playerId);
  }

  // ---------------------------------------------------------------------------
  // Leaderboard — remoto primeiro, fallback local
  // ---------------------------------------------------------------------------

  @override
  Future<List<LeaderboardEntry>> getLeaderboard({int limit = 100}) async {
    try {
      return await _remote.getLeaderboard(limit: limit);
    } catch (_) {
      // Offline: usa ranking local.
      return _local.getLeaderboard(limit: limit);
    }
  }

  // ---------------------------------------------------------------------------
  // Sincronização — push de partidas locais pendentes
  // ---------------------------------------------------------------------------

  @override
  Future<SyncResult> sync() async {
    if (!await _isAuthenticated()) {
      return const SyncResult(synced: 0);
    }

    final unsynced = await _local.getUnsynced();
    if (unsynced.isEmpty) {
      return const SyncResult(synced: 0);
    }

    final syncedIds = <String>[];
    final errors = <String>[];

    for (final result in unsynced) {
      try {
        await _remote.save(result);
        if (result.id != null) syncedIds.add(result.id!);
      } catch (e) {
        errors.add('${result.id}: $e');
      }
    }

    if (syncedIds.isNotEmpty) {
      await _local.markAsSynced(syncedIds);
    }

    return SyncResult(
      synced: syncedIds.length,
      failed: errors.length,
      errors: errors,
    );
  }

  // ---------------------------------------------------------------------------
  // Perfil — delegado ao HivePlayerRepository
  // ---------------------------------------------------------------------------

  @override
  Future<void> saveProfile(PlayerProfile profile) {
    return _playerRepo.saveProfile(profile);
  }

  @override
  Future<PlayerProfile?> loadProfile(String playerId) {
    return _playerRepo.loadProfile(playerId);
  }
}
