import 'package:quiz_crash/domain/enums/category.dart';
import 'package:quiz_crash/domain/enums/difficulty.dart';

/// Uma questão do quiz com 4 alternativas.
///
/// Entidade imutável carregada de questions_pt.json (ou questions_en.json).
/// Cada questão tem exatamente 4 respostas ([answers]), um índice da correta
/// ([correctIndex] entre 0 e 3), categoria, dificuldade, explicação e
/// opcionalmente uma dica.
///
/// A validação ocorre no [Question.fromJson]: 4 respostas e correctIndex
/// no intervalo [0, 3]. Questões inválidas no JSON causam [ArgumentError]
/// no boot, impedindo o jogo de iniciar com dados corrompidos.
class Question {
  /// Identificador único da questão (string do índice no JSON).
  final String id;
  /// Texto da pergunta exibido ao jogador.
  final String text;
  /// Lista com exatamente 4 alternativas. Índice 0 = opção A, 3 = opção D.
  final List<String> answers;
  /// Índice da resposta correta em [answers] (0–3).
  final int correctIndex;
  /// Categoria da questão (ex: Ciência, História, Esportes).
  final Category category;
  /// Dificuldade da questão (fácil, médio, difícil).
  final Difficulty difficulty;
  /// Explicação exibida após responder (acerto ou erro).
  final String explanation;
  /// Dica opcional exibida antes de responder (pode ser null).
  final String? hint;

  const Question({
    required this.id,
    required this.text,
    required this.answers,
    required this.correctIndex,
    required this.category,
    required this.difficulty,
    required this.explanation,
    this.hint,
  });

  /// Cria uma Question a partir de JSON com validação de integridade.
  ///
  /// Regras validadas:
  /// - [answers] deve ter exatamente 4 itens.
  /// - [correctIndex] deve estar entre 0 e 3 (inclusive).
  /// Violações lançam [ArgumentError] — questões malformadas são rejeitadas
  /// no carregamento, não em runtime.
  factory Question.fromJson(Map<String, dynamic> json) {
    final answers = List<String>.from(json['answers'] as List);
    if (answers.length != 4) {
      throw ArgumentError(
        'Question must have exactly 4 answers, got ${answers.length}',
      );
    }
    final correctIndex = json['correct_index'] as int;
    if (correctIndex < 0 || correctIndex >= 4) {
      throw ArgumentError(
        'correct_index must be between 0 and 3, got $correctIndex',
      );
    }

    return Question(
      id: json['id'].toString(),
      text: json['text'] as String,
      answers: answers,
      correctIndex: correctIndex,
      category: Category.fromString(json['category'] as String),
      difficulty: Difficulty.fromString(json['difficulty'] as String),
      explanation: json['explanation'] as String,
      hint: json['hint'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'answers': answers,
        'correct_index': correctIndex,
        'category': category.name,
        'difficulty': difficulty.name,
        'explanation': explanation,
        'hint': hint,
      };

  /// Cria uma cópia com campos opcionalmente sobrescritos.
  Question copyWith({
    String? id,
    String? text,
    List<String>? answers,
    int? correctIndex,
    Category? category,
    Difficulty? difficulty,
    String? explanation,
    String? hint,
  }) {
    return Question(
      id: id ?? this.id,
      text: text ?? this.text,
      answers: answers ?? this.answers,
      correctIndex: correctIndex ?? this.correctIndex,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      explanation: explanation ?? this.explanation,
      hint: hint ?? this.hint,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Question &&
          id == other.id &&
          text == other.text &&
          correctIndex == other.correctIndex &&
          category == other.category &&
          difficulty == other.difficulty &&
          explanation == other.explanation &&
          hint == other.hint &&
          answers.length == other.answers.length &&
          answers.every((a) => other.answers.contains(a));

  @override
  int get hashCode =>
      Object.hash(id, text, correctIndex, category, difficulty, explanation, hint);
}
