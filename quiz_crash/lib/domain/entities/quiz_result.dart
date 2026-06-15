class QuizResult {
  final String questionId;
  final int selectedIndex;
  final bool isCorrect;
  final double timeTakenMs;

  const QuizResult(
    this.questionId,
    this.selectedIndex,
    this.isCorrect,
    this.timeTakenMs,
  );

  Map<String, dynamic> toJson() => {
        'question_id': questionId,
        'selected_index': selectedIndex,
        'is_correct': isCorrect,
        'time_taken_ms': timeTakenMs,
      };
}
