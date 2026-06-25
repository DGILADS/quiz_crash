/// Tipos de power-up disponíveis no jogo.
///
/// Cada power-up usa um sprite já existente em `assets/images/` e tem um
/// efeito distinto, aplicado pelo `IPowerUpService` durante a partida.
enum PowerUpType {
  /// Sobrevive a um impacto do meteoro (consumido na colisão).
  shield,

  /// Câmera-lenta: desacelera meteoro e cronômetro por alguns segundos.
  slowMo,

  /// Dobra os pontos dos próximos acertos.
  doublePoints,
}

/// Metadados de apresentação de cada [PowerUpType] (asset e rótulo).
extension PowerUpTypeInfo on PowerUpType {
  /// Nome do arquivo de sprite (em assets/images/) que representa o power-up.
  String get asset => switch (this) {
        PowerUpType.shield => 'powerup_shield.png',
        PowerUpType.slowMo => 'powerup_slowmo.png',
        PowerUpType.doublePoints => 'powerup_multiplier.png',
      };

  /// Rótulo curto exibido em feedback ao jogador.
  String get label => switch (this) {
        PowerUpType.shield => 'ESCUDO',
        PowerUpType.slowMo => 'CÂMERA LENTA',
        PowerUpType.doublePoints => 'PONTOS 2×',
      };
}
