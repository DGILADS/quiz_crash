import 'dart:collection';

import 'package:quiz_crash/domain/enums/game_event.dart';

/// Simple queue-based event bus for game state transitions.
///
/// Events are emitted into a FIFO queue and drained in batch during
/// the game's update loop. This decouples event producers (states,
/// input handlers, lifecycle listeners) from the state machine consumer.
class GameEventBus {
  final Queue<GameEvent> _queue = Queue<GameEvent>();

  /// Enqueues [event] for processing on the next frame.
  void emit(GameEvent event) {
    _queue.add(event);
  }

  /// Returns all pending events and clears the queue.
  ///
  /// After calling [drain], [hasEvents] returns `false`.
  List<GameEvent> drain() {
    final events = _queue.toList();
    _queue.clear();
    return events;
  }

  /// Whether the bus has unprocessed events.
  bool get hasEvents => _queue.isNotEmpty;
}
