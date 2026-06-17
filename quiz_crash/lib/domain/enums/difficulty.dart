/// Nível de dificuldade de uma pergunta do quiz.
///
/// Usado para filtrar perguntas conforme a fase do jogo:
/// fases 1–2 usam `easy`, fases 3–4 usam `medium`, fase 5 usa `hard`.
/// Consumido por [IQuizRepository.next] e [IDifficultyService.difficultyForPhase].
enum Difficulty {
  /// Fácil — usado nas fases 1 e 2, perguntas de conhecimento básico.
  easy,

  /// Médio — usado nas fases 3 e 4, perguntas de conhecimento intermediário.
  medium,

  /// Difícil — usado na fase 5, perguntas de conhecimento avançado.
  hard;

  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'Facil';
      case Difficulty.medium:
        return 'Medio';
      case Difficulty.hard:
        return 'Dificil';
    }
  }

  factory Difficulty.fromString(String value) {
    return Difficulty.values.firstWhere(
      (d) => d.name.toLowerCase() == value.toLowerCase(),
      orElse: () => throw ArgumentError('Invalid Difficulty: $value'),
    );
  }
}
