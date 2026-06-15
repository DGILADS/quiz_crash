enum Difficulty {
  easy,
  medium,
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
