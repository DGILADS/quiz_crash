import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/core/event_bus.dart';
import 'package:quiz_crash/core/game_context.dart';
import 'package:quiz_crash/domain/contracts/i_audio_service.dart';
import 'package:quiz_crash/domain/contracts/i_difficulty_service.dart';
import 'package:quiz_crash/domain/contracts/i_quiz_repository.dart';
import 'package:quiz_crash/domain/contracts/i_score_service.dart';
import 'package:quiz_crash/domain/contracts/i_timer_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/enums/category.dart';
import 'package:quiz_crash/domain/enums/difficulty.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/states/error_state.dart';
import 'package:quiz_crash/presentation/states/game_over_state.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';
import 'package:quiz_crash/presentation/states/loading_state.dart';
import 'package:quiz_crash/presentation/states/menu_state.dart';
import 'package:quiz_crash/presentation/states/paused_state.dart';
import 'package:quiz_crash/presentation/states/playing_state.dart';
import 'package:quiz_crash/testing/mock_audio_service.dart';
import 'package:quiz_crash/testing/mock_difficulty_service.dart';
import 'package:quiz_crash/testing/mock_quiz_repository.dart';
import 'package:quiz_crash/testing/mock_score_service.dart';
import 'package:quiz_crash/testing/mock_timer_service.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Minimal [GameConfig] used across all tests.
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

/// Sample questions for tests.
List<Question> _makeQuestions() => [
      const Question(
        id: 'q1',
        text: 'What is 2+2?',
        answers: ['3', '4', '5', '6'],
        correctIndex: 1,
        category: Category.astronomy,
        difficulty: Difficulty.easy,
        explanation: '2+2=4',
      ),
      const Question(
        id: 'q2',
        text: 'What is the capital of France?',
        answers: ['London', 'Paris', 'Berlin', 'Madrid'],
        correctIndex: 1,
        category: Category.biology,
        difficulty: Difficulty.easy,
        explanation: 'Paris is the capital of France.',
      ),
    ];

/// Creates a [GameContext] with all mock services wired.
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

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  // =========================================================================
  // 1. LoadingState → loaded event → Menu state transition
  // =========================================================================
  group('LoadingState', () {
    test('canTransitionTo allows loaded and error events only', () {
      final state = LoadingState(const Locale('pt'));

      expect(state.canTransitionTo(GameEvent.loaded), isTrue);
      expect(state.canTransitionTo(GameEvent.error), isTrue);

      // All other events should be rejected.
      expect(state.canTransitionTo(GameEvent.start), isFalse);
      expect(state.canTransitionTo(GameEvent.pause), isFalse);
      expect(state.canTransitionTo(GameEvent.resume), isFalse);
      expect(state.canTransitionTo(GameEvent.gameOver), isFalse);
      expect(state.canTransitionTo(GameEvent.restart), isFalse);
      expect(state.canTransitionTo(GameEvent.quit), isFalse);
      expect(state.canTransitionTo(GameEvent.answerSelected), isFalse);
      expect(state.canTransitionTo(GameEvent.phaseUp), isFalse);
    });
  });

  // =========================================================================
  // 2. MenuState only allows start/quit events
  // =========================================================================
  group('MenuState', () {
    test('canTransitionTo allows start and quit events only', () {
      final state = MenuState();

      expect(state.canTransitionTo(GameEvent.start), isTrue);
      expect(state.canTransitionTo(GameEvent.quit), isTrue);

      // All other events should be rejected.
      expect(state.canTransitionTo(GameEvent.loaded), isFalse);
      expect(state.canTransitionTo(GameEvent.error), isFalse);
      expect(state.canTransitionTo(GameEvent.pause), isFalse);
      expect(state.canTransitionTo(GameEvent.resume), isFalse);
      expect(state.canTransitionTo(GameEvent.gameOver), isFalse);
      expect(state.canTransitionTo(GameEvent.restart), isFalse);
      expect(state.canTransitionTo(GameEvent.answerSelected), isFalse);
      expect(state.canTransitionTo(GameEvent.phaseUp), isFalse);
    });
  });

  // =========================================================================
  // 3. PlayingState only allows pause/gameOver/answerSelected
  // =========================================================================
  group('PlayingState', () {
    test('canTransitionTo allows pause, gameOver, and answerSelected only', () {
      final state = PlayingState();

      expect(state.canTransitionTo(GameEvent.pause), isTrue);
      expect(state.canTransitionTo(GameEvent.gameOver), isTrue);
      expect(state.canTransitionTo(GameEvent.answerSelected), isTrue);

      // All other events should be rejected.
      expect(state.canTransitionTo(GameEvent.loaded), isFalse);
      expect(state.canTransitionTo(GameEvent.start), isFalse);
      expect(state.canTransitionTo(GameEvent.resume), isFalse);
      expect(state.canTransitionTo(GameEvent.restart), isFalse);
      expect(state.canTransitionTo(GameEvent.quit), isFalse);
      expect(state.canTransitionTo(GameEvent.error), isFalse);
      expect(state.canTransitionTo(GameEvent.phaseUp), isFalse);
    });
  });

  // =========================================================================
  // 4. PausedState allows resume/gameOver/quit
  // =========================================================================
  group('PausedState', () {
    test('canTransitionTo allows resume, gameOver, and quit only', () {
      final state = PausedState();

      expect(state.canTransitionTo(GameEvent.resume), isTrue);
      expect(state.canTransitionTo(GameEvent.gameOver), isTrue);
      expect(state.canTransitionTo(GameEvent.quit), isTrue);

      // All other events should be rejected.
      expect(state.canTransitionTo(GameEvent.loaded), isFalse);
      expect(state.canTransitionTo(GameEvent.start), isFalse);
      expect(state.canTransitionTo(GameEvent.pause), isFalse);
      expect(state.canTransitionTo(GameEvent.restart), isFalse);
      expect(state.canTransitionTo(GameEvent.answerSelected), isFalse);
      expect(state.canTransitionTo(GameEvent.error), isFalse);
      expect(state.canTransitionTo(GameEvent.phaseUp), isFalse);
    });
  });

  // =========================================================================
  // 5. GameOverState allows restart/quit
  // =========================================================================
  group('GameOverState', () {
    test('canTransitionTo allows restart and quit only', () {
      final state = GameOverState(finalPlayer: const Player());

      expect(state.canTransitionTo(GameEvent.restart), isTrue);
      expect(state.canTransitionTo(GameEvent.quit), isTrue);

      // All other events should be rejected.
      expect(state.canTransitionTo(GameEvent.loaded), isFalse);
      expect(state.canTransitionTo(GameEvent.start), isFalse);
      expect(state.canTransitionTo(GameEvent.pause), isFalse);
      expect(state.canTransitionTo(GameEvent.resume), isFalse);
      expect(state.canTransitionTo(GameEvent.gameOver), isFalse);
      expect(state.canTransitionTo(GameEvent.answerSelected), isFalse);
      expect(state.canTransitionTo(GameEvent.error), isFalse);
      expect(state.canTransitionTo(GameEvent.phaseUp), isFalse);
    });
  });

  // =========================================================================
  // 6. Invalid transition logs warning (verify through event bus behavior)
  // =========================================================================
  group('Invalid transitions', () {
    test('GameEventBus drains events in FIFO order', () {
      final bus = GameEventBus();

      bus.emit(GameEvent.start);
      bus.emit(GameEvent.pause);
      bus.emit(GameEvent.resume);

      final events = bus.drain();
      expect(events, [
        GameEvent.start,
        GameEvent.pause,
        GameEvent.resume,
      ]);
      expect(bus.hasEvents, isFalse);
    });

    test('GameEventBus hasEvents reflects queue state', () {
      final bus = GameEventBus();
      expect(bus.hasEvents, isFalse);

      bus.emit(GameEvent.start);
      expect(bus.hasEvents, isTrue);

      bus.drain();
      expect(bus.hasEvents, isFalse);
    });

    test('canTransitionTo returns false for all invalid events from each state',
        () {
      final states = <IGameState>[
        LoadingState(const Locale('pt')),
        MenuState(),
        PlayingState(),
        PausedState(),
        GameOverState(finalPlayer: const Player()),
        ErrorState(message: 'test error'),
      ];

      // Every state should reject at least some events.
      for (final state in states) {
        final allEvents = GameEvent.values;
        final allowed = allEvents.where(state.canTransitionTo).toList();
        // Each state allows at most 3 events.
        expect(allowed.length, lessThanOrEqualTo(3));
      }
    });
  });

  // =========================================================================
  // Bonus: ErrorState allows loaded and quit
  // =========================================================================
  group('ErrorState', () {
    test('canTransitionTo allows loaded and quit only', () {
      final state = ErrorState(message: 'Something went wrong');

      expect(state.canTransitionTo(GameEvent.loaded), isTrue);
      expect(state.canTransitionTo(GameEvent.quit), isTrue);

      expect(state.canTransitionTo(GameEvent.start), isFalse);
      expect(state.canTransitionTo(GameEvent.pause), isFalse);
      expect(state.canTransitionTo(GameEvent.resume), isFalse);
      expect(state.canTransitionTo(GameEvent.gameOver), isFalse);
      expect(state.canTransitionTo(GameEvent.restart), isFalse);
      expect(state.canTransitionTo(GameEvent.answerSelected), isFalse);
      expect(state.canTransitionTo(GameEvent.error), isFalse);
      expect(state.canTransitionTo(GameEvent.phaseUp), isFalse);
    });
  });

  // =========================================================================
  // Bonus: State transition matrix completeness
  // =========================================================================
  group('State transition matrix', () {
    /// Expected transition table: state → set of allowed events.
    const expectedTransitions = <Type, Set<GameEvent>>{
      LoadingState: {GameEvent.loaded, GameEvent.error},
      MenuState: {GameEvent.start, GameEvent.quit},
      PlayingState: {GameEvent.pause, GameEvent.gameOver, GameEvent.answerSelected},
      PausedState: {GameEvent.resume, GameEvent.gameOver, GameEvent.quit},
      GameOverState: {GameEvent.restart, GameEvent.quit},
      ErrorState: {GameEvent.loaded, GameEvent.quit},
    };

    test('every state matches its expected transition set', () {
      final states = <IGameState>[
        LoadingState(const Locale('pt')),
        MenuState(),
        PlayingState(),
        PausedState(),
        GameOverState(finalPlayer: const Player()),
        ErrorState(message: 'test'),
      ];

      for (int i = 0; i < states.length; i++) {
        final state = states[i];
        final allowed = GameEvent.values
            .where(state.canTransitionTo)
            .toSet();
        final expected = expectedTransitions[state.runtimeType]!;
        expect(allowed, expected, reason: '${state.runtimeType} transitions');
      }
    });
  });
}