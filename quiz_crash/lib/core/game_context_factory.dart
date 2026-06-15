import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:quiz_crash/core/game_context.dart';
import 'package:quiz_crash/data/repositories/json_quiz_repository.dart';
import 'package:quiz_crash/data/services/audio_service_impl.dart';
import 'package:quiz_crash/data/services/difficulty_service_impl.dart';
import 'package:quiz_crash/data/services/score_service_impl.dart';
import 'package:quiz_crash/data/services/timer_service_impl.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';

class GameContextFactory {
  /// Creates a fully initialized [GameContext] for the given [locale].
  ///
  /// Throws [AssertionError] if the config JSON is invalid.
  /// Throws [StateError] if no questions could be loaded.
  static Future<GameContext> create(Locale locale) async {
    // 1) Load and validate game config
    final configJson =
        await rootBundle.loadString('lib/data/game_config.json');
    final config =
        GameConfig.fromJson(json.decode(configJson) as Map<String, dynamic>);
    config.validate();

    // 2) Create repository and load questions
    final quizRepository = JsonQuizRepository();
    final questions = await quizRepository.loadQuestions(locale);
    if (questions.isEmpty) {
      throw StateError(
        'No questions loaded for locale ${locale.languageCode}',
      );
    }

    // 3) Create services
    final timerService = TimerServiceImpl();
    final scoreService = ScoreServiceImpl();
    final difficultyService = DifficultyServiceImpl();
    final audioService = AudioServiceImpl();

    return GameContext(
      quizRepository,
      timerService,
      scoreService,
      difficultyService,
      audioService,
      config,
      locale,
      questions,
    );
  }
}
