import 'package:quiz_crash/domain/entities/quiz_result.dart';

class Player {
  final int score;
  final int streak;
  final int phase;
  final int correctAnswers;
  final int wrongAnswers;
  final double netCorrect;
  final List<QuizResult> history;

  const Player({
    this.score = 0,
    this.streak = 0,
    this.phase = 0,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
    this.netCorrect = 0.0,
    this.history = const [],
  });

  Player addCorrect(QuizResult result) {
    return Player(
      score: score,
      streak: streak + 1,
      phase: phase,
      correctAnswers: correctAnswers + 1,
      wrongAnswers: wrongAnswers,
      netCorrect: netCorrect + 1.0,
      history: [...history, result],
    );
  }

  Player addWrong(QuizResult result) {
    return Player(
      score: score,
      streak: 0,
      phase: phase,
      correctAnswers: correctAnswers,
      wrongAnswers: wrongAnswers + 1,
      netCorrect: netCorrect - 0.5,
      history: [...history, result],
    );
  }

  Player copyWith({
    int? score,
    int? streak,
    int? phase,
    int? correctAnswers,
    int? wrongAnswers,
    double? netCorrect,
    List<QuizResult>? history,
  }) {
    return Player(
      score: score ?? this.score,
      streak: streak ?? this.streak,
      phase: phase ?? this.phase,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      wrongAnswers: wrongAnswers ?? this.wrongAnswers,
      netCorrect: netCorrect ?? this.netCorrect,
      history: history ?? this.history,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Player &&
          score == other.score &&
          streak == other.streak &&
          phase == other.phase &&
          correctAnswers == other.correctAnswers &&
          wrongAnswers == other.wrongAnswers &&
          netCorrect == other.netCorrect;

  @override
  int get hashCode =>
      Object.hash(score, streak, phase, correctAnswers, wrongAnswers, netCorrect);
}
