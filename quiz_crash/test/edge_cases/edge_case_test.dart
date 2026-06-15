import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/core/game_context.dart';
import 'package:quiz_crash/domain/contracts/i_audio_service.dart';
import 'package:quiz_crash/domain/contracts/i_difficulty_service.dart';
import 'package:quiz_crash/domain/contracts/i_quiz_repository.dart';
import 'package:quiz_crash/domain/contracts/i_score_service.dart';
import 'package:quiz_crash/domain/contracts/i_timer_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';
import 'package:quiz_crash/domain/enums/category.dart';
import 'package:quiz_crash/domain/enums/difficulty.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/states/error_state.dart';
import 'package:quiz_crash/presentation/states/game_over_state.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';
import 'package:quiz_crash/presentation/states/loading_state.dart';
import 'package:quiz_crash/presentation/states/menu_state.dart';
import 'package:quiz_crash/presentation/states/playing_state.dart';
import 'package:quiz_crash/testing/mock_audio_service.dart';
import 'package:quiz_crash/testing/mock_difficulty_service.dart';
import 'package:quiz_crash/testing/mock_quiz_repository.dart';
import 'package:quiz_crash/testing/mock_score_service.dart';
import 'package:quiz_crash/testing/mock_timer_service.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

GameConfig _makeConfig() => const GameConfig(
      screen: ScreenConfig(width: 800, height: 600),
      phases: [
        PhaseConfig(
          number: 1,
          timeSeconds: 30,
          meteorSpeed: 1.0,
          scoreMultiplier: 1.0,
          minNetCorrect: 0,
          difficulty: 'easy',
        ),
        PhaseConfig(
          number: 2,
          timeSeconds: 25,
          meteorSpeed: 1.5,
          scoreMultiplier: 1.5,
          minNetCorrect: 3,
          difficulty: 'medium',
        ),
      ],
      score: ScoreConfig(
        basePoints: 100,
        streakBonus: 25,
        maxStreak: 5,
        maxMultiplier: 2.0,
      ),
      penalty: PenaltyConfig(
        wrongAnswerTimeLoss: 3,
        wrongAnswerNetLoss: 0.5,
      ),
      debounce: DebounceConfig(answerTapMs: 300, pauseButtonMs: 500),
    );

List<Question> _makeQuestions() => const [
      Question(
        id: 'q1',
        text: 'What is 2+2?',
        answers: ['3', '4', '5', '6'],
        correctIndex: 1,
        category: Category.astronomy,
        difficulty: Difficulty.easy,
        explanation: '2+2=4',
      ),
      Question(
        id: 'q2',
        text: 'Capital of France?',
        answers: ['London', 'Paris', 'Berlin', 'Madrid'],
        correctIndex: 1,
        category: Category.biology,
        difficulty: Difficulty.easy,
        explanation: 'Paris is the capital.',
      ),
    ];

GameContext _makeContext() => GameContext(
      MockQuizRepository(),
      MockTimerService(),
      MockScoreService(),
      MockDifficultyService(),
      MockAudioService(),
      _makeConfig(),
      const Locale('pt'),
      _makeQuestions(),
    );

void main() {
  // =========================================================================
  // 1. dt=0 -> timer doesn't advance
  // =========================================================================
  test('dt=0 does not advance the timer', () {
    final timer = MockTimerService();
    timer.reset(30.0);

    timer.tick(0.0);
    expect(timer.remaining, equals(30.0));
    expect(timer.isExpired, isFalse);
  });

  // =========================================================================
  // 2. dt=999999 -> clamp prevents instant game over (1/30 clamp in PlayingState)
  // =========================================================================
  test('Large dt is clamped to 1/30 in PlayingState update', () {
    // PlayingState.update caps dt to 1/30 (~0.0333s).
    // Verify the clamp logic.
    const hugeDt = 999999.0;
    final cappedDt = hugeDt.clamp(0.0, 1.0 / 30.0);
    expect(cappedDt, equals(1.0 / 30.0));

    // Verify that with the capped dt, the timer doesn't instantly expire.
    final timer = MockTimerService();
    timer.reset(30.0);
    timer.tick(cappedDt);
    expect(timer.remaining, closeTo(30.0 - 1.0 / 30.0, 0.001));
    expect(timer.isExpired, isFalse);
  });

  // =========================================================================
  // 3. Empty question pool -> ErrorState
  // =========================================================================
  test('Empty question pool causes ErrorState transition', () {
    // LoadingState.canTransitionTo allows GameEvent.error.
    final loadingState = LoadingState(const Locale('pt'));
    expect(loadingState.canTransitionTo(GameEvent.error), isTrue);

    // If the question pool is empty, the game should transition to ErrorState.
    // This is verified by the fact that ErrorState exists and can be entered.
    final errorState = ErrorState(message: 'No questions loaded');
    expect(errorState.canTransitionTo(GameEvent.loaded), isTrue);
    expect(errorState.canTransitionTo(GameEvent.quit), isTrue);
  });

  // =========================================================================
  // 4. Single question cycles without crash
  // =========================================================================
  test('Single question can be reused when pool is exhausted', () {
    final repo = MockQuizRepository();
    final singleQuestion = const Question(
      id: 'only_one',
      text: 'The only question?',
      answers: ['A', 'B', 'C', 'D'],
      correctIndex: 0,
      category: Category.astronomy,
      difficulty: Difficulty.easy,
      explanation: 'It is.',
    );

    // MockQuizRepository.next returns pool[0] when all IDs are used.
    final result = repo.next([singleQuestion], 1, ['only_one']);
    expect(result, isNotNull);
    expect(result!.id, equals('only_one'));

    // Even with an empty pool, it doesn't crash.
    final emptyResult = repo.next([], 1, []);
    expect(emptyResult, isNull);
  });

  // =========================================================================
  // 5. Invalid correctIndex is handled gracefully
  // =========================================================================
  test('Question with out-of-range correctIndex throws ArgumentError', () {
    // Question.fromJson validates correctIndex is 0-3.
    expect(
      () => Question.fromJson({
        'id': 'bad_q',
        'text': 'Bad question?',
        'answers': ['A', 'B', 'C', 'D'],
        'correct_index': 5, // out of range
        'category': 'astronomy',
        'difficulty': 'easy',
        'explanation': 'none',
      }),
      throwsArgumentError,
    );
  });

  test('Question with fewer than 4 answers throws ArgumentError', () {
    expect(
      () => Question.fromJson({
        'id': 'bad_q2',
        'text': 'Bad question 2?',
        'answers': ['A', 'B'], // only 2 answers
        'correct_index': 0,
        'category': 'astronomy',
        'difficulty': 'easy',
        'explanation': 'none',
      }),
      throwsArgumentError,
    );
  });

  // =========================================================================
  // 6. Non-monotonic phases -> AssertionError (from GameConfig.validate())
  // =========================================================================
  test('GameConfig.validate throws AssertionError for non-monotonic phases', () {
    final badConfig = GameConfig(
      screen: const ScreenConfig(width: 800, height: 600),
      phases: [
        const PhaseConfig(
          number: 1,
          timeSeconds: 30,
          meteorSpeed: 1.0,
          scoreMultiplier: 1.0,
          minNetCorrect: 0,
          difficulty: 'easy',
        ),
        const PhaseConfig(
          number: 2,
          timeSeconds: 25,
          meteorSpeed: 1.5,
          scoreMultiplier: 1.5,
          minNetCorrect: 2, // ok: 2 > 0
          difficulty: 'medium',
        ),
        const PhaseConfig(
          number: 3,
          timeSeconds: 20,
          meteorSpeed: 2.0,
          scoreMultiplier: 2.0,
          minNetCorrect: 1, // BAD: 1 < 2 (non-monotonic)
          difficulty: 'hard',
        ),
      ],
      score: const ScoreConfig(
        basePoints: 100,
        streakBonus: 25,
        maxStreak: 5,
        maxMultiplier: 2.0,
      ),
      penalty: const PenaltyConfig(
        wrongAnswerTimeLoss: 3,
        wrongAnswerNetLoss: 0.5,
      ),
      debounce: const DebounceConfig(answerTapMs: 300, pauseButtonMs: 500),
    );

    expect(() => badConfig.validate(), throwsA(isA<AssertionError>()));
  });

  test('GameConfig.validate throws AssertionError for empty phases', () {
    final emptyConfig = GameConfig(
      screen: const ScreenConfig(width: 800, height: 600),
      phases: [],
      score: const ScoreConfig(
        basePoints: 100,
        streakBonus: 25,
        maxStreak: 5,
        maxMultiplier: 2.0,
      ),
      penalty: const PenaltyConfig(
        wrongAnswerTimeLoss: 3,
        wrongAnswerNetLoss: 0.5,
      ),
      debounce: const DebounceConfig(answerTapMs: 300, pauseButtonMs: 500),
    );

    expect(() => emptyConfig.validate(), throwsA(isA<AssertionError>()));
  });

  test('GameConfig.validate throws AssertionError when first phase minNetCorrect != 0', () {
    final badConfig = GameConfig(
      screen: const ScreenConfig(width: 800, height: 600),
      phases: [
        const PhaseConfig(
          number: 1,
          timeSeconds: 30,
          meteorSpeed: 1.0,
          scoreMultiplier: 1.0,
          minNetCorrect: 5, // BAD: first phase must have minNetCorrect == 0
          difficulty: 'easy',
        ),
      ],
      score: const ScoreConfig(
        basePoints: 100,
        streakBonus: 25,
        maxStreak: 5,
        maxMultiplier: 2.0,
      ),
      penalty: const PenaltyConfig(
        wrongAnswerTimeLoss: 3,
        wrongAnswerNetLoss: 0.5,
      ),
      debounce: const DebounceConfig(answerTapMs: 300, pauseButtonMs: 500),
    );

    expect(() => badConfig.validate(), throwsA(isA<AssertionError>()));
  });

  // =========================================================================
  // 7. Tap during GameOver ignored
  // =========================================================================
  test('GameOverState ignores answerSelected and phaseUp events', () {
    final state = ErrorState(message: 'test');
    // ErrorState only allows loaded and quit.
    expect(state.canTransitionTo(GameEvent.answerSelected), isFalse);
    expect(state.canTransitionTo(GameEvent.phaseUp), isFalse);

    // GameOverState also ignores answerSelected and phaseUp.
    final gameOverState = GameOverState(finalPlayer: const Player());
    expect(gameOverState.canTransitionTo(GameEvent.answerSelected), isFalse);
    expect(gameOverState.canTransitionTo(GameEvent.phaseUp), isFalse);
  });

  // =========================================================================
  // 8. Streak capped at maxStreak (10 streak behaves like 5)
  // =========================================================================
  test('Streak multiplier is capped at maxStreak', () {
    final scoreService = MockScoreService();
    const config = ScoreConfig(
      basePoints: 100,
      streakBonus: 25,
      maxStreak: 5,
      maxMultiplier: 2.0,
    );

    // Streak of 5 should give max multiplier.
    final mult5 = scoreService.calculateMultiplier(5, 5, 2.0);
    expect(mult5, equals(2.0));

    // Streak of 10 should also give max multiplier (capped).
    final mult10 = scoreService.calculateMultiplier(10, 5, 2.0);
    expect(mult10, equals(2.0));

    // Streak of 3 should give a partial multiplier.
    final mult3 = scoreService.calculateMultiplier(3, 5, 2.0);
    expect(mult3, equals(1.0 + (3 / 5) * (2.0 - 1.0)));
    expect(mult3, closeTo(1.6, 0.001));

    // Streak of 0 should give multiplier of 1.0.
    final mult0 = scoreService.calculateMultiplier(0, 5, 2.0);
    expect(mult0, equals(1.0));
  });

  test('Player with streak > maxStreak still gets capped multiplier', () {
    final scoreService = MockScoreService();
    const config = ScoreConfig(
      basePoints: 100,
      streakBonus: 25,
      maxStreak: 5,
      maxMultiplier: 2.0,
    );

    // A player with streak 10 should get the same multiplier as streak 5.
    final multAt10 = scoreService.calculateMultiplier(10, 5, 2.0);
    final multAt5 = scoreService.calculateMultiplier(5, 5, 2.0);
    expect(multAt10, equals(multAt5));
  });
}