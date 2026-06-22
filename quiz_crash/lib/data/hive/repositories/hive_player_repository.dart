import 'package:hive/hive.dart';

import 'package:quiz_crash/data/hive/hive_boxes.dart';
import 'package:quiz_crash/data/hive/models/hive_player_profile.dart';
import 'package:quiz_crash/domain/entities/player_profile.dart';

/// Repositório local (Hive) para perfis de jogadores.
///
/// Armazena o perfil do jogador na box `profiles`, usando o [PlayerProfile.id]
/// como chave. Suporta jogadores offline (ID local) e autenticados (UUID do
/// Supabase).
class HivePlayerRepository {
  final Box<HivePlayerProfile> _box;

  HivePlayerRepository()
      : _box = Hive.box<HivePlayerProfile>(HiveBoxes.profiles);

  /// Salva o perfil do jogador no Hive.
  ///
  /// Converte [PlayerProfile] para [HivePlayerProfile] e armazena na box
  /// usando [PlayerProfile.id] como chave (sobrescreve se já existir).
  Future<void> saveProfile(PlayerProfile profile) async {
    final hiveProfile = HivePlayerProfile.fromDomain(profile);
    await _box.put(profile.id, hiveProfile);
  }

  /// Carrega o perfil do jogador pelo [id].
  ///
  /// Retorna `null` se nenhum perfil for encontrado para o [id] informado.
  Future<PlayerProfile?> loadProfile(String id) async {
    final hiveProfile = _box.get(id);
    if (hiveProfile == null) return null;
    return hiveProfile.toDomain();
  }
}
