import 'package:flutter/cupertino.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';

abstract class IQuizRepository {
  Future<List<Question>> loadQuestions(Locale locale);
  Question? next(List<Question> pool, int phase, List<String> usedIds);
  QuizResult checkAnswer(
      Question question, int selectedIndex, double timeTakenMs);
  List<Question> shufflePool(List<Question> all);
}
