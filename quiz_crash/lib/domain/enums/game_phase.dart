enum GamePhase {
  one,
  two,
  three,
  four,
  five;

  int get number => index + 1;

  factory GamePhase.fromNumber(int n) {
    return GamePhase.values.firstWhere(
      (p) => p.number == n,
      orElse: () => throw ArgumentError('Invalid phase number: $n'),
    );
  }
}
