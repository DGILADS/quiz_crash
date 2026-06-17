/// Categoria temática das perguntas do quiz.
///
/// Usada para agrupar, filtrar e sortear questões no repositório de perguntas.
/// Cada pergunta pertence a exatamente uma categoria.
enum Category {
  /// Astronomia — perguntas sobre planetas, estrelas, galáxias e corpos celestes.
  astronomy,

  /// Biologia — perguntas sobre seres vivos, ecossistemas, genética e evolução.
  biology,

  /// Física — perguntas sobre forças, energia, movimento e leis da natureza.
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
