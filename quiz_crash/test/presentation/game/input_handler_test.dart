import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/core/event_bus.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/core/game_context.dart';
import 'package:quiz_crash/presentation/game/input_handler.dart';

/// Minimal mock game that provides the dependencies InputHandler needs.
class _MockQuizCrashGame extends FlameGame {
  final GameEventBus eventBus = GameEventBus();
  GameContext? context;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Provide a default context with debounce config.
    context = GameContext(
      _MockQuizRepository(),
      _MockTimerService(),
      _MockScoreService(),
      _MockDifficultyService(),
      _MockAudioService(),
      const GameConfig(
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
        ],
        score: ScoreConfig(
          basePoints: 100,
          streakBonus: 25,
          maxStreak: 5,
          maxMultiplier: 3.0,
        ),
        penalty: PenaltyConfig(
          wrongAnswerTimeLoss: 3,
          wrongAnswerNetLoss: 0.5,
        ),
        debounce: DebounceConfig(answerTapMs: 300, pauseButtonMs: 500),
      ),
      const Locale('pt'),
      [],
    );
  }
}

// Minimal mock stubs for GameContext dependencies.
class _MockQuizRepository implements IQuizRepository {
  @override
  Future<List<Question>> loadQuestions(Locale locale) async => [];
  @override
  Question? next(List<Question> pool, int phase, List<String> usedIds) => null;
  @override
  QuizResult checkAnswer(Question q, int i, double t) =>
      QuizResult(q.id, i, false, t);
  @override
  List<Question> shufflePool(List<Question> all) => all;
}

class _MockTimerService implements ITimerService {
  @override
  void reset(double seconds) {}
  @override
  void tick(double dt) {}
  @override
  void pause() {}
  @override
  void resume() {}
  @override
  double get remaining => 0;
  @override
  double get limit => 0;
  @override
  bool get isExpired => false;
  @override
  bool get isWarning => false;
}

class _MockScoreService implements IScoreService {
  @override
  int calculatePoints(int b, double r, int s, double m) => 0;
  @override
  double calculateMultiplier(int s, int ms, double mm) => 1.0;
  @override
  Player applyCorrect(Player p, QuizResult r, GameConfig c) => p;
  @override
  Player applyWrong(Player p, QuizResult r, GameConfig c) => p;
}

class _MockDifficultyService implements IDifficultyService {
  @override
  PhaseConfig currentPhase(Player p, GameConfig c) => c.phases.first;
  @override
  bool shouldLevelUp(Player p, GameConfig c) => false;
  @override
  String difficultyForPhase(int phase) => 'easy';
}

class _MockAudioService implements IAudioService {
  @override
  Future<void> playCorrect() async {}
  @override
  Future<void> playWrong() async {}
  @override
  Future<void> playGameOver() async {}
  @override
  Future<void> playPhaseUp() async {}
  @override
  Future<void> playClick() async {}
  @override
  Future<void> dispose() async {}
}

// Need to import the missing types
import 'package:flutter/cupertino.dart';
import 'package:quiz_crash/domain/contracts/i_quiz_repository.dart';
import 'package:quiz_crash/domain/contracts/i_timer_service.dart';
import 'package:quiz_crash/domain/contracts/i_score_service.dart';
import 'package:quiz_crash/domain/contracts/i_difficulty_service.dart';
import 'package:quiz_crash/domain/contracts/i_audio_service.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';
import 'package:quiz_crash/domain/entities/player.dart';

void main() {
  group('InputHandler', () {
    testWithFlameGame<_MockQuizCrashGame>(
      'onTapAnswer sets pendingAnswerIndex and emits answerSelected',
      _MockQuizCrashGame.new,
      (game) async {
        final handler = InputHandler();
        game.add(handler);
        await game.ready();

        handler.onTapAnswer(2);

        expect(handler.pendingAnswerIndex, 2);
        expect(game.eventBus.hasEvents, isTrue);
        final events = game.eventBus.drain();
        expect(events, contains(GameEvent.answerSelected));
      },
    );

    testWithFlameGame<_MockQuizCrashGame>(
      'two taps within 300ms → second tap is ignored (debounce)',
      _MockQuizCrashGame.new,
      (game) async {
        final handler = InputHandler();
        game.add(handler);
        await game.ready();

        handler.onTapAnswer(0);
        // Immediately tap again — should be debounced.
        handler.onTapAnswer(1);

        expect(handler.pendingAnswerIndex, 0);
        // Only one event should have been emitted.
        final events = game.eventBus.drain();
        expect(events.length, 1);
        expect(events.first, GameEvent.answerSelected);
      },
    );

    testWithFlameGame<_MockQuizCrashGame>(
      'tap after debounce threshold processes correctly',
      _MockQuizCrashGame.new,
      (game) async {
        final handler = InputHandler();
        game.add(handler);
        await game.ready();

        handler.onTapAnswer(0);

        // Simulate waiting past the debounce threshold.
        // We override the internal timestamp by directly setting it.
        handler._lastAnswerTap =
            DateTime.now().millisecondsSinceEpoch - 400;

        handler.onTapAnswer(1);

        expect(handler.pendingAnswerIndex, 1);
        final events = game.eventBus.drain();
        expect(events.length, 2);
      },
    );

    testWithFlameGame<_MockQuizCrashGame>(
      'onTapPause debounces at 500ms threshold',
      _MockQuizCrashGame.new,
      (game) async {
        final handler = InputHandler();
        game.add(handler);
        await game.ready();

        handler.onTapPause();
        // Immediate second tap should be debounced.
        handler.onTapPause();

        final events = game.eventBus.drain();
        expect(events.length, 1);
        expect(events.first, GameEvent.pause);

        // After threshold, should work again.
        handler._lastPauseTap =
            DateTime.now().millisecondsSinceEpoch - 600;
        handler.onTapPause();

        final events2 = game.eventBus.drain();
        expect(events2.length, 1);
        expect(events2.first, GameEvent.pause);
      },
    );
  });
}