import 'package:flame/camera.dart' show FixedResolutionViewport;
import 'package:flame/components.dart' show Anchor;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/game.dart' show FlameGame;
import 'package:flutter/widgets.dart' show AppLifecycleListener, Locale;

import 'package:quiz_crash/core/constants.dart' show GameConstants;
import 'package:quiz_crash/core/event_bus.dart' show GameEventBus;
import 'package:quiz_crash/core/game_context.dart' show GameContext;
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/entities/question.dart' show Question;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/components/background_component.dart'
    show BackgroundComponent;
import 'package:quiz_crash/presentation/game/components/earth_component.dart'
    show EarthComponent;
import 'package:quiz_crash/presentation/game/input_handler.dart'
    show InputHandler;
import 'package:quiz_crash/presentation/states/game_over_state.dart'
    show GameOverState;
import 'package:quiz_crash/presentation/states/i_game_state.dart'
    show IGameState;
import 'package:quiz_crash/presentation/states/error_state.dart'
    show ErrorState;
import 'package:quiz_crash/presentation/states/loading_state.dart'
    show LoadingState;
import 'package:quiz_crash/presentation/states/menu_state.dart' show MenuState;
import 'package:quiz_crash/presentation/states/paused_state.dart'
    show PausedState;
import 'package:quiz_crash/presentation/states/playing_state.dart'
    show PlayingState;

class QuizCrashGame extends FlameGame {
  final Locale locale;

  QuizCrashGame({required this.locale});

  // ---------------------------------------------------------------------------
  // Overlay identifiers used by the overlayBuilderMap in GameWidget.
  // ---------------------------------------------------------------------------
  static const String overlayHud = 'hud';
  static const String overlayQuestion = 'question';
  static const String overlayFeedback = 'feedback';
  static const String overlayPause = 'pause';
  static const String overlayMenu = 'menu';
  static const String overlayGameOver = 'gameOver';
  static const String overlayError = 'error';

  /// Shows the overlay identified by [id].
  void showOverlay(String id) => overlays.add(id);

  /// Hides the overlay identified by [id].
  void hideOverlay(String id) => overlays.remove(id);

  // ---------------------------------------------------------------------------
  // Convenience accessors for overlays
  // ---------------------------------------------------------------------------

  /// The current [Player] when the game is in [PlayingState], otherwise empty.
  Player get currentPlayer {
    if (_currentState is PlayingState) {
      return (_currentState as PlayingState).player;
    }
    return Player();
  }

  /// The current [Question] when the game is in [PlayingState], otherwise null.
  Question? get currentQuestion {
    if (_currentState is PlayingState) {
      return (_currentState as PlayingState).currentQuestion;
    }
    return null;
  }

  /// Whether the most recent answer was correct, when in [PlayingState].
  bool? get lastWasCorrect {
    if (_currentState is PlayingState) {
      return (_currentState as PlayingState).lastWasCorrect;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // State machine
  // ---------------------------------------------------------------------------
  late final GameEventBus eventBus;
  late final InputHandler inputHandler;
  GameContext? context;
  IGameState? _currentState;
  PlayingState? _savedPlayingState;

  /// Stored by [LoadingState] when [GameContextFactory.create] fails.
  String lastErrorMessage = '';

  /// Last known meteor position, captured by [PlayingState.exit] so the
  /// [GameOverState] can place an explosion at the collision site.
  Vector2? lastMeteorPosition;

  /// The [Player] snapshot captured by [GameOverState], or `null` otherwise.
  Player? get gameOverPlayer {
    if (_currentState is GameOverState) {
      return (_currentState as GameOverState).finalPlayer;
    }
    return null;
  }

  /// Whether the game is currently in the [PausedState].
  bool get isPaused => _currentState is PausedState;

  // ignore: unused_field — retained to prevent garbage collection.
  AppLifecycleListener? _lifecycleListener;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    camera.viewport = FixedResolutionViewport(
      resolution: Vector2(GameConstants.gameWidth, GameConstants.gameHeight),
    );
    camera.viewfinder.anchor = Anchor.topLeft;

    eventBus = GameEventBus();
    inputHandler = InputHandler();

    world.add(BackgroundComponent());
    world.add(EarthComponent());
    world.add(inputHandler);

    _registerLifecycleListener();
    _changeState(LoadingState(locale));
  }

  @override
  void update(double dt) {
    super.update(dt);

    _currentState?.update(dt, this);

    // Drain all pending events and process each one in FIFO order.
    final events = eventBus.drain();
    for (final event in events) {
      _processEvent(event);
    }
  }

  // ---------------------------------------------------------------------------
  // State machine internals
  // ---------------------------------------------------------------------------

  /// Validates the event against the current state and transitions if allowed.
  void _processEvent(GameEvent event) {
    if (_currentState == null || !_currentState!.canTransitionTo(event)) {
      // ignore: avoid_print
      print(
        'Warning: Invalid transition $event from ${_currentState.runtimeType}',
      );
      return;
    }

    switch (event) {
      case GameEvent.loaded:
        if (_currentState is ErrorState) {
          // Retry: go back to loading.
          _changeState(LoadingState(locale));
        } else {
          _changeState(MenuState());
        }
      case GameEvent.error:
        _changeState(ErrorState(message: lastErrorMessage));
      case GameEvent.start:
        _changeState(PlayingState());
      case GameEvent.pause:
        if (_currentState is PlayingState) {
          _savedPlayingState = _currentState as PlayingState;
        }
        _changeState(PausedState());
      case GameEvent.resume:
        // Exit the paused state (resumes the timer), then restore the saved
        // PlayingState without re-entering it (which would reinitialise).
        _currentState?.exit(this);
        if (_savedPlayingState != null) {
          _currentState = _savedPlayingState;
          _savedPlayingState = null;
        } else {
          _changeState(PlayingState());
        }
      case GameEvent.gameOver:
        final player = _resolvePlayerForGameOver();
        _changeState(GameOverState(finalPlayer: player));
      case GameEvent.restart:
        _changeState(LoadingState(locale));
      case GameEvent.quit:
        _changeState(MenuState());
      case GameEvent.answerSelected:
      case GameEvent.phaseUp:
        // Handled internally by PlayingState in later sprints.
        break;
    }
  }

  /// Extracts the current [Player] for the game-over screen.
  Player _resolvePlayerForGameOver() {
    if (_currentState is PlayingState) {
      return (_currentState as PlayingState).player;
    }
    if (_savedPlayingState != null) {
      return _savedPlayingState!.player;
    }
    return Player();
  }

  /// Transitions to [newState]: exits the current state, reassigns, enters.
  void _changeState(IGameState newState) {
    _currentState?.exit(this);
    _currentState = newState;
    _currentState?.enter(this);
  }

  // ---------------------------------------------------------------------------
  // App lifecycle listener
  // ---------------------------------------------------------------------------
  void _registerLifecycleListener() {
    _lifecycleListener = AppLifecycleListener(
      onHide: () {
        if (_currentState is PlayingState || _savedPlayingState != null) {
          eventBus.emit(GameEvent.pause);
        }
      },
      onInactive: () {
        if (_currentState is PlayingState || _savedPlayingState != null) {
          eventBus.emit(GameEvent.pause);
        }
      },
      onShow: () {
        if (_currentState is PausedState) {
          eventBus.emit(GameEvent.resume);
        }
      },
      onResume: () {
        if (_currentState is PausedState) {
          eventBus.emit(GameEvent.resume);
        }
      },
      onDetach: () {
        eventBus.emit(GameEvent.quit);
      },
    );
  }
}
