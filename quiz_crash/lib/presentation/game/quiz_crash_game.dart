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

/// Subclasse do [FlameGame] que gerencia o jogo Quiz Crash.
///
/// Atua como o núcleo do jogo: mantém o [GameEventBus] (fila FIFO drenada
/// a cada frame), orquestra a máquina de estados ([IGameState]) e gerencia
/// overlays via GameWidget. Todo o ciclo de jogo — entrada, estado, render —
/// passa por esta classe.
class QuizCrashGame extends FlameGame {
  /// Localidade usada para selecionar o idioma das perguntas.
  final Locale locale;

  QuizCrashGame({required this.locale});

  // ---------------------------------------------------------------------------
  // Identificadores de overlay usados pelo overlayBuilderMap no GameWidget.
  // ---------------------------------------------------------------------------
  static const String overlayHud = 'hud';
  static const String overlayQuestion = 'question';
  static const String overlayFeedback = 'feedback';
  static const String overlayPause = 'pause';
  static const String overlayMenu = 'menu';
  static const String overlayGameOver = 'gameOver';
  static const String overlayError = 'error';

  /// Exibe o overlay identificado por [id].
  void showOverlay(String id) => overlays.add(id);

  /// Oculta o overlay identificado por [id].
  void hideOverlay(String id) => overlays.remove(id);

  // ---------------------------------------------------------------------------
  // Acessores de conveniência para overlays
  // ---------------------------------------------------------------------------

  /// [Player] atual quando o jogo está em [PlayingState]; vazio caso contrário.
  Player get currentPlayer {
    if (_currentState is PlayingState) {
      return (_currentState as PlayingState).player;
    }
    return Player();
  }

  /// [Question] atual quando o jogo está em [PlayingState]; nulo caso contrário.
  Question? get currentQuestion {
    if (_currentState is PlayingState) {
      return (_currentState as PlayingState).currentQuestion;
    }
    return null;
  }

  /// Indica se a última resposta foi correta, quando em [PlayingState].
  bool? get lastWasCorrect {
    if (_currentState is PlayingState) {
      return (_currentState as PlayingState).lastWasCorrect;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Máquina de estados
  // ---------------------------------------------------------------------------
  late final GameEventBus eventBus;
  late final InputHandler inputHandler;
  GameContext? context;
  IGameState? _currentState;
  PlayingState? _savedPlayingState;

  /// Armazenado por [LoadingState] quando [GameContextFactory.create] falha.
  String lastErrorMessage = '';

  /// Última posição conhecida do meteoro, capturada por [PlayingState.exit]
  /// para que o [GameOverState] possa posicionar a explosão no local da colisão.
  Vector2? lastMeteorPosition;

  /// Snapshot do [Player] capturado pelo [GameOverState], ou `null` caso contrário.
  Player? get gameOverPlayer {
    if (_currentState is GameOverState) {
      return (_currentState as GameOverState).finalPlayer;
    }
    return null;
  }

  /// Se o jogo está atualmente no estado [PausedState].
  bool get isPaused => _currentState is PausedState;

  // ignore: unused_field — mantido para evitar garbage collection.
  AppLifecycleListener? _lifecycleListener;

  // ---------------------------------------------------------------------------
  // Ciclo de vida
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

    // Drena todos os eventos pendentes e processa cada um em ordem FIFO.
    final events = eventBus.drain();
    for (final event in events) {
      _processEvent(event);
    }
  }

  // ---------------------------------------------------------------------------
  // Internals da máquina de estados
  // ---------------------------------------------------------------------------

  /// Valida o evento contra o estado atual e realiza a transição se permitida.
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
          // Retentativa: volta para o carregamento.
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
        // Sai do estado pausado (retoma o timer) e restaura o PlayingState
        // salvo sem reentrar nele (o que reinicializaria o estado).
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
        // Tratado internamente pelo PlayingState em sprints posteriores.
        break;
    }
  }

  /// Extrai o [Player] atual para a tela de game-over.
  Player _resolvePlayerForGameOver() {
    if (_currentState is PlayingState) {
      return (_currentState as PlayingState).player;
    }
    if (_savedPlayingState != null) {
      return _savedPlayingState!.player;
    }
    return Player();
  }

  /// Transita para [newState]: sai do estado atual, reatribui, entra no novo.
  void _changeState(IGameState newState) {
    _currentState?.exit(this);
    _currentState = newState;
    _currentState?.enter(this);
  }

  // ---------------------------------------------------------------------------
  // Listener de ciclo de vida do app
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
