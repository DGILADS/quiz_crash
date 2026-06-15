import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/data/services/timer_service_impl.dart';

void main() {
  late TimerServiceImpl timer;

  setUp(() {
    timer = TimerServiceImpl();
  });

  group('reset and tick', () {
    test('reset() sets elapsed=0, tick(dt) increments, remaining is correct',
        () {
      timer.reset(30.0);
      expect(timer.remaining, 30.0);

      timer.tick(5.0);
      expect(timer.remaining, 25.0);

      timer.tick(10.0);
      expect(timer.remaining, 15.0);
    });
  });

  group('isExpired', () {
    test('tick repeatedly until isExpired returns true', () {
      timer.reset(10.0);

      timer.tick(5.0);
      expect(timer.isExpired, isFalse);

      timer.tick(5.0);
      expect(timer.isExpired, isTrue);
      expect(timer.remaining, 0.0);
    });
  });

  group('pause and resume', () {
    test('pause() freezes remaining time (tick does not decrease remaining)',
        () {
      timer.reset(20.0);
      timer.tick(5.0);
      expect(timer.remaining, 15.0);

      timer.pause();
      timer.tick(10.0);
      // Still 15.0 because paused
      expect(timer.remaining, 15.0);
    });

    test('resume() unfreezes (tick works again)', () {
      timer.reset(20.0);
      timer.pause();
      timer.tick(5.0);
      expect(timer.remaining, 20.0);

      timer.resume();
      timer.tick(5.0);
      expect(timer.remaining, 15.0);
    });
  });

  group('remaining clamp', () {
    test('remaining never goes below 0 (clamped)', () {
      timer.reset(5.0);
      timer.tick(10.0);
      // 5 - 10 = -5, clamped to 0
      expect(timer.remaining, 0.0);
    });
  });

  group('isWarning', () {
    test('isWarning is true when remaining <= 5 and > 0', () {
      timer.reset(30.0);

      // At 30 remaining, not warning
      expect(timer.isWarning, isFalse);

      // Tick down to 4.5 remaining
      timer.tick(25.5);
      expect(timer.remaining, 4.5);
      expect(timer.isWarning, isTrue);

      // Tick to exactly 5.0 remaining
      timer.reset(10.0);
      timer.tick(5.0);
      expect(timer.remaining, 5.0);
      expect(timer.isWarning, isTrue);

      // At 0 remaining (expired), not warning
      timer.tick(5.0);
      expect(timer.remaining, 0.0);
      expect(timer.isWarning, isFalse);
    });
  });
}