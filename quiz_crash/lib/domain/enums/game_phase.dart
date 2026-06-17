/// Fase atual da partida, controlando a progressão de dificuldade.
///
/// Cada fase define tempo limite, velocidade do meteoro e multiplicador
/// de pontuação distintos (configurados em [GameConfig.phases]).
/// A progressão é linear: 1 → 5, onde a fase 1 é a mais fácil e a 5 a mais difícil.
///
/// Mapeamento para dificuldade das perguntas:
///   fases 1–2 → `easy`, fases 3–4 → `medium`, fase 5 → `hard`.
///
/// Consumido por [IDifficultyService.currentPhase] e [IQuizRepository.next].
enum GamePhase {
  /// Fase 1 — introdução: 60s, velocidade 1.0×, multiplicador 1.0×.
  one,

  /// Fase 2 — aquecimento: 50s, velocidade 1.2×, multiplicador 1.2×.
  two,

  /// Fase 3 — intermediária: 40s, velocidade 1.5×, multiplicador 1.5×.
  three,

  /// Fase 4 — avançada: 30s, velocidade 1.8×, multiplicador 2.0×.
  four,

  /// Fase 5 — crítica: 20s, velocidade 2.2×, multiplicador 3.0×.
  five;

  int get number => index + 1;

  factory GamePhase.fromNumber(int n) {
    return GamePhase.values.firstWhere(
      (p) => p.number == n,
      orElse: () => throw ArgumentError('Invalid phase number: $n'),
    );
  }
}
