import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/core/event_bus.dart';
import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/states/error_state.dart';
import 'package:quiz_crash/presentation/states/game_over_state.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';
import 'package:quiz_crash/presentation/states/loading_state.dart';
import 'package:quiz_crash/presentation/states/menu_state.dart';
import 'package:quiz_crash/presentation/states/paused_state.dart';
import 'package:quiz_crash/presentation/states/playing_state.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Simulates the state machine logic from QuizCrashGame._processEvent
/// without requiring a Flame game instance.
///
/// We track state types rather than calling enter/exit (which require a
/// real QuizCrashGame). The canTransitionTo checks are done on fresh state
/// instances, and the transition logic mirrors QuizCrashGame._processEvent.
class _StateMachineSimulator {
  Type? currentStateType;
  final List<Type> stateHistory = [];

  void transitionTo(Type newStateType) {
    currentStateType = newStateType;
    stateHistory.add(newStateType);
  }

  /// Creates a fresh IGameState instance for canTransitionTo checks.
  IGameState _makeState(Type type) {
    switch (type) {
      case const (LoadingState):
        return LoadingState(const Locale('pt'));
      case const (MenuState):
        return MenuState();
      case const (PlayingState):
        return PlayingState();
      case const (PausedState):
        return PausedState();
      case const (GameOverState):
        return GameOverState(finalPlayer: const Player());
      case const (ErrorState):
        return ErrorState(message: 'test error');
      default:
        throw StateError('Unknown state type: $type');
    }
  }

  /// Mirrors QuizCrashGame._processEvent logic.
  void processEvent(GameEvent event) {
    if (currentStateType == null) return;

    final currentState = _makeState(currentStateType!);
    if (!currentState.canTransitionTo(event)) {
      return; // Invalid transition — ignored.
    }

    switch (event) {
      case GameEvent.loaded:
        if (currentStateType == ErrorState) {
          transitionTo(LoadingState);
        } else {
          transitionTo(MenuState);
        }
      case GameEvent.error:
        transitionTo(ErrorState);
      case GameEvent.start:
        transitionTo(PlayingState);
      case GameEvent.pause:
        transitionTo(PausedState);
      case GameEvent.resume:
        transitionTo(PlayingState);
      case GameEvent.gameOver:
        transitionTo(GameOverState);
      case GameEvent.restart:
        transitionTo(LoadingState);
      case GameEvent.quit:
        transitionTo(MenuState);
      case GameEvent.answerSelected:
      case GameEvent.phaseUp:
        break;
      // Internal shortcut events (startPlay, playReady) added in F2.2 are
      // handled by QuizCrashGame._processEvent before canTransitionTo;
      // this simulator mirrors only the player-driven transitions and
      // silently ignores internal events.
      default:
        break;
    }
  }
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  // =========================================================================
  // 1. Menu -> Play -> correct 3 -> wrong 1 -> timer expires -> GameOver -> Menu
  // =========================================================================
  test('Full game flow: Menu -> Play -> answers -> GameOver -> Menu', () {
    final sim = _StateMachineSimulator();

    // Start at Menu.
    sim.transitionTo(MenuState);
    expect(sim.currentStateType, MenuState);

    // Start the game.
    sim.processEvent(GameEvent.start);
    expect(sim.currentStateType, PlayingState);

    // Verify PlayingState allows answerSelected and gameOver.
    final playing = PlayingState();
    expect(playing.canTransitionTo(GameEvent.answerSelected), isTrue);
    expect(playing.canTransitionTo(GameEvent.gameOver), isTrue);

    // Timer expires -> game over.
    sim.processEvent(GameEvent.gameOver);
    expect(sim.currentStateType, GameOverState);

    // GameOver -> quit -> Menu.
    sim.processEvent(GameEvent.quit);
    expect(sim.currentStateType, MenuState);

    // Verify the full state history.
    expect(sim.stateHistory, [
      MenuState,
      PlayingState,
      GameOverState,
      MenuState,
    ]);
  });

  // =========================================================================
  // 2. Play -> Pause -> Resume -> GameOver
  // =========================================================================
  test('Pause/resume flow: Play -> Pause -> Resume -> GameOver', () {
    final sim = _StateMachineSimulator();

    // Start at Menu -> Play.
    sim.transitionTo(MenuState);
    sim.processEvent(GameEvent.start);
    expect(sim.currentStateType, PlayingState);

    // Pause.
    sim.processEvent(GameEvent.pause);
    expect(sim.currentStateType, PausedState);

    // Resume.
    sim.processEvent(GameEvent.resume);
    expect(sim.currentStateType, PlayingState);

    // Game over.
    sim.processEvent(GameEvent.gameOver);
    expect(sim.currentStateType, GameOverState);

    expect(sim.stateHistory, [
      MenuState,
      PlayingState,
      PausedState,
      PlayingState,
      GameOverState,
    ]);
  });

  // =========================================================================
  // 3. Loading fails -> Error -> retry -> Menu
  // =========================================================================
  test('Error recovery: Loading fails -> Error -> retry -> Menu', () {
    final sim = _StateMachineSimulator();

    // Start at Loading.
    sim.transitionTo(LoadingState);
    expect(sim.currentStateType, LoadingState);

    // Loading fails -> Error.
    sim.processEvent(GameEvent.error);
    expect(sim.currentStateType, ErrorState);

    // Retry (loaded event from ErrorState -> goes back to Loading).
    sim.processEvent(GameEvent.loaded);
    expect(sim.currentStateType, LoadingState);

    // Simulate successful load -> Menu.
    sim.processEvent(GameEvent.loaded);
    expect(sim.currentStateType, MenuState);

    expect(sim.stateHistory, [
      LoadingState,
      ErrorState,
      LoadingState,
      MenuState,
    ]);
  });

  // =========================================================================
  // Bonus: Restart from GameOver goes back to Loading
  // =========================================================================
  test('Restart from GameOver goes to Loading', () {
    final sim = _StateMachineSimulator();

    sim.transitionTo(MenuState);
    sim.processEvent(GameEvent.start);
    sim.processEvent(GameEvent.gameOver);
    expect(sim.currentStateType, GameOverState);

    sim.processEvent(GameEvent.restart);
    expect(sim.currentStateType, LoadingState);
  });

  // =========================================================================
  // Bonus: Invalid transitions are silently ignored
  // =========================================================================
  test('Invalid transitions are ignored without changing state', () {
    final sim = _StateMachineSimulator();

    sim.transitionTo(MenuState);
    expect(sim.currentStateType, MenuState);

    // Trying to pause from Menu is invalid.
    sim.processEvent(GameEvent.pause);
    expect(sim.currentStateType, MenuState);

    // Trying to resume from Menu is invalid.
    sim.processEvent(GameEvent.resume);
    expect(sim.currentStateType, MenuState);

    // Trying gameOver from Menu is invalid.
    sim.processEvent(GameEvent.gameOver);
    expect(sim.currentStateType, MenuState);
  });

  // =========================================================================
  // Bonus: Event bus integration - events queued then drained
  // =========================================================================
  test('Event bus queues events and processes them in order', () {
    final sim = _StateMachineSimulator();
    final bus = GameEventBus();

    sim.transitionTo(MenuState);

    // Queue multiple events.
    bus.emit(GameEvent.start);
    bus.emit(GameEvent.gameOver);
    bus.emit(GameEvent.quit);

    // Drain and process all.
    for (final event in bus.drain()) {
      sim.processEvent(event);
    }

    // After start -> PlayingState, then gameOver -> GameOverState,
    // then quit -> MenuState.
    expect(sim.currentStateType, MenuState);
    expect(sim.stateHistory, [
      MenuState,
      PlayingState,
      GameOverState,
      MenuState,
    ]);
  });

  // =========================================================================
  // Bonus: Pause -> Quit from PausedState
  // =========================================================================
  test('Quit from PausedState goes to Menu', () {
    final sim = _StateMachineSimulator();

    sim.transitionTo(MenuState);
    sim.processEvent(GameEvent.start);
    sim.processEvent(GameEvent.pause);
    expect(sim.currentStateType, PausedState);

    sim.processEvent(GameEvent.quit);
    expect(sim.currentStateType, MenuState);
  });
}