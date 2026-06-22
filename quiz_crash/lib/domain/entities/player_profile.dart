/// Perfil do jogador — identidade e metadados.
///
/// Entidade imutável de domínio puro. Para jogadores autenticados via
/// Supabase, [id] é o UUID do auth.users. Para jogadores offline, [id]
/// é um UUID gerado localmente e armazenado no Hive.
class PlayerProfile {
  /// Identificador único do jogador.
  final String id;

  /// Nome público do jogador (exibido no leaderboard).
  final String name;

  /// Email do jogador (apenas para usuários autenticados).
  final String? email;

  /// Data de criação da conta/perfil local.
  final DateTime createdAt;

  const PlayerProfile({
    required this.id,
    required this.name,
    this.email,
    required this.createdAt,
  });

  /// Cria um perfil para jogador offline (local).
  factory PlayerProfile.local({required String id, required String name}) {
    return PlayerProfile(
      id: id,
      name: name,
      createdAt: DateTime.now(),
    );
  }

  PlayerProfile copyWith({
    String? id,
    String? name,
    String? email,
    DateTime? createdAt,
  }) {
    return PlayerProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
