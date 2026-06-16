import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/core/event_bus.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/domain/entities/game_config.dart';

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
    required this._clock,
    required this._eventBus,
    this._debounceConfig,
  });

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