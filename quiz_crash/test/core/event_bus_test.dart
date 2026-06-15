import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/core/event_bus.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';

void main() {
  late GameEventBus bus;

  setUp(() {
    bus = GameEventBus();
  });

  group('GameEventBus', () {
    test('emit() then drain() returns the event', () {
      bus.emit(GameEvent.start);

      final events = bus.drain();

      expect(events, [GameEvent.start]);
    });

    test('drain() on empty bus returns empty list', () {
      final events = bus.drain();

      expect(events, isEmpty);
    });

    test('hasEvents is true after emit, false after drain', () {
      expect(bus.hasEvents, isFalse);

      bus.emit(GameEvent.pause);
      expect(bus.hasEvents, isTrue);

      bus.drain();
      expect(bus.hasEvents, isFalse);
    });

    test('multiple emit() → drain() returns all in FIFO order', () {
      bus.emit(GameEvent.loaded);
      bus.emit(GameEvent.start);
      bus.emit(GameEvent.pause);

      final events = bus.drain();

      expect(events.length, 3);
      expect(events[0], GameEvent.loaded);
      expect(events[1], GameEvent.start);
      expect(events[2], GameEvent.pause);
    });
  });
}