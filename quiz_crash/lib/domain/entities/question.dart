import 'package:quiz_crash/domain/enums/category.dart';
import 'package:quiz_crash/domain/enums/difficulty.dart';

class Question {
  final String id;
  final String text;
  final List<String> answers;
  final int correctIndex;
  final Category category;
  final Difficulty difficulty;
  final String explanation;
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
