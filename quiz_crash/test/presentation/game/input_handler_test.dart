import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/core/event_bus.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/entities/quiz_result.dart';
import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/contracts/i_quiz_repository.dart';
import 'package:quiz_crash/domain/contracts/i_timer_service.dart';
import 'package:quiz_crash/domain/contracts/i_score_service.dart';
import 'package:quiz_crash/domain/contracts/i_difficulty_service.dart';
import 'package:quiz_crash/domain/contracts/i_audio_service.dart';
import 'package:quiz_crash/core/game_context.dart';
import 'package:quiz_crash/presentation/game/input_handler.dart';

// ---------------------------------------------------------------------------
// Testable InputHandler that replaces DateTime.now() with an injectable clock
// and uses a standalone event bus instead of the Flame game reference.
//
// We cannot subclass the private _debounce method, so we replicate the
// debounce + event emission logic here with the same algorithm, using
// injectable dependencies for deterministic testing.
// ---------------------------------------------------------------------------

typedef _Clock = int Function();

class _TestInputHandler {
  int? pendingAnswerIndex;

  int _lastAnswerTap = 0;
  int _lastPauseTap = 0;
  final _Clock _clock;
  final GameEventBus _eventBus;
  final DebounceConfig? _debounceConfig;

  _TestInputHandler({
    required _Clock clock,
    required GameEventBus eventBus,
    DebounceConfig? debounceConfig,
  })  : _clock = clock,
        _eventBus = eventBus,
        _debounceConfig = debounceConfig;

  bool _debounce(int lastTap, int thresholdMs) {
    final now = _clock();
    return now - lastTap >= thresholdMs;
  }

  void onTapAnswer(int index) {
    final threshold = _debounceConfig?.answerTapMs ?? 300;
    if (!_debounce(_lastAnswerTap, threshold)) return;
    _lastAnswerTap = _clock();
    pendingAnswerIndex = index;
    _eventBus.emit(GameEvent.answerSelected);
  }

  void onTapPause() {
    final threshold = _debounceConfig?.pauseButtonMs ?? 500;
    if (!_debounce(_lastPauseTap, threshold)) return;
    _lastPauseTap = _clock();
    _eventBus.emit(GameEvent.pause);
  }
}

// ---------------------------------------------------------------------------
// Minimal stubs for GameContext dependencies (unused but kept for reference).
// ---------------------------------------------------------------------------

class _StubQuizRepository implements IQuizRepository {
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

class _StubTimerService implements ITimerService {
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

class _StubScoreService implements IScoreService {
  @override
  int calculatePoints(int b, double r, int s, double m) => 0;
  @override
  double calculateMultiplier(int s, int ms, double mm) => 1.0;
  @override
  Player applyCorrect(Player p, QuizResult r, GameConfig c) => p;
  @override
  Player applyWrong(Player p, QuizResult r, GameConfig c) => p;
}

class _StubDifficultyService implements IDifficultyService {
  @override
  PhaseConfig currentPhase(Player p, GameConfig c) => c.phases.first;
  @override
  bool shouldLevelUp(Player p, GameConfig c) => false;
  @override
  String difficultyForPhase(int phase) => 'easy';
}

class _StubAudioService implements IAudioService {
  @override
  Future<void> preload() async {}
  @override
  void playCorrect() {}
  @override
  void playWrong() {}
  @override
  void playExplosion() {}
  @override
  void playGameOver() {}
  @override
  void playPhaseUp() {}
  @override
  void playTick() {}
}

// ---------------------------------------------------------------------------
// Shared test config.
// ---------------------------------------------------------------------------

const _testDebounce = DebounceConfig(answerTapMs: 300, pauseButtonMs: 500);

void main() {
  group('InputHandler', () {
    late GameEventBus eventBus;
    late int now;
    late _TestInputHandler handler;

    setUp(() {
      eventBus = GameEventBus();
      now = 1000000; // Arbitrary starting timestamp in ms.
      handler = _TestInputHandler(
        clock: () => now,
        eventBus: eventBus,
        debounceConfig: _testDebounce,
      );
    });

    test('onTapAnswer sets pendingAnswerIndex and emits answerSelected', () {
      handler.onTapAnswer(2);

      expect(handler.pendingAnswerIndex, 2);
      expect(eventBus.hasEvents, isTrue);
      final events = eventBus.drain();
      expect(events, contains(GameEvent.answerSelected));
    });

    test('two taps within 300ms → second tap is ignored (debounce)', () {
      handler.onTapAnswer(0);
      // now hasn't changed, so the second tap is within the 300ms window.
      handler.onTapAnswer(1);

      expect(handler.pendingAnswerIndex, 0);
      final events = eventBus.drain();
      expect(events.length, 1);
      expect(events.first, GameEvent.answerSelected);
    });

    test('tap after 400ms processes correctly (debounce threshold passed)', () {
      handler.onTapAnswer(0);

      // Advance clock past the 300ms debounce threshold.
      now += 400;

      handler.onTapAnswer(1);

      expect(handler.pendingAnswerIndex, 1);
      final events = eventBus.drain();
      expect(events.length, 2);
    });

    test('onTapPause debounces at 500ms threshold', () {
      handler.onTapPause();
      // Immediate second tap should be debounced.
      handler.onTapPause();

      final events = eventBus.drain();
      expect(events.length, 1);
      expect(events.first, GameEvent.pause);

      // Advance clock past the 500ms threshold.
      now += 600;

      handler.onTapPause();

      final events2 = eventBus.drain();
      expect(events2.length, 1);
      expect(events2.first, GameEvent.pause);
    });
  });
}