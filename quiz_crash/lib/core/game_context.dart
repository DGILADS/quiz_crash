import 'package:flutter/cupertino.dart';
import 'package:quiz_crash/domain/contracts/i_audio_service.dart';
import 'package:quiz_crash/domain/contracts/i_difficulty_service.dart';
import 'package:quiz_crash/domain/contracts/i_quiz_repository.dart';
import 'package:quiz_crash/domain/contracts/i_score_service.dart';
import 'package:quiz_crash/domain/contracts/i_timer_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/question.dart';

class GameContext {
  final IQuizRepository quizRepository;
  final ITimerService timerService;
  final IScoreService scoreService;
  final IDifficultyService difficultyService;
  final IAudioService audioService;
  final GameConfig config;
  final Locale locale;
  final List<Question> questions;

  GameContext(
    this.quizRepository,
    this.timerService,
    this.scoreService,
    this.difficultyService,
    this.audioService,
    this.config,
    this.locale,
    this.questions,
  );
}
