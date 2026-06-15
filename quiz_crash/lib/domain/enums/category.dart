enum Category {
  astronomy,
  biology,
  physics;

  String get label {
    switch (this) {
      case Category.astronomy:
        return 'Astronomia';
      case Category.biology:
        return 'Biologia';
      case Category.physics:
        return 'Fisica';
    }
  }

  factory Category.fromString(String value) {
    return Category.values.firstWhere(
      (c) => c.name.toLowerCase() == value.toLowerCase(),
      orElse: () => throw ArgumentError('Invalid Category: $value'),
    );
  }
}
