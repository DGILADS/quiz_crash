/// Nomes das boxes (tabelas) do Hive.
///
/// Usados por [HiveConfig] na inicialização e pelos repositories
/// para abrir/consultar cada box.
class HiveBoxes {
  HiveBoxes._();

  /// Box de perfis de jogadores.
  static const String profiles = 'profiles';

  /// Box de partidas (histórico).
  static const String games = 'games';

  /// Box de preferências do jogador.
  static const String preferences = 'preferences';
}
