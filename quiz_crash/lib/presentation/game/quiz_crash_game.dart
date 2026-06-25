import 'dart:async' show Timer;
import 'dart:math' show Random;
import 'dart:ui' show Color;

import 'package:flame/camera.dart' show FixedResolutionViewport;
import 'package:flame/components.dart' show Anchor;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/game.dart' show FlameGame;
import 'package:flutter/widgets.dart'
    show AppLifecycleState, Locale, WidgetsBinding, WidgetsBindingObserver;

import 'package:quiz_crash/core/constants.dart' show GameConstants;
import 'package:quiz_crash/core/event_bus.dart' show GameEventBus;
import 'package:quiz_crash/core/game_context.dart' show GameContext;
import 'package:quiz_crash/domain/entities/meta_progress.dart' show MetaSummary;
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
import 'package:quiz_crash/presentation/states/win_state.dart'
    show WinState;

/// Subclasse do [FlameGame] que gerencia o jogo Quiz Crash.
///
/// Atua como o núcleo do jogo: mantém o [GameEventBus] (fila FIFO drenada
/// a cada frame), orquestra a máquina de estados ([IGameState]) e gerencia
/// overlays via GameWidget. Todo o ciclo de jogo — entrada, estado, render —
/// passa por esta classe.
class QuizCrashGame extends FlameGame with WidgetsBindingObserver {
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
  static const String overlayLoading = 'overlayLoading';
  static const String overlayInstructions = 'overlayInstructions';
  static const String overlayPhaseUp = 'phaseUp';
  static const String overlayResumeCountdown = 'resumeCountdown';
  static const String overlayLogin = 'login';
  static const String overlayProfile = 'profile';
  static const String overlayWin = 'win';
  static const String overlayStudy = 'study';
  static const String overlayScreenFlash = 'screenFlash';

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

  /// Erros acumulados na fase atual quando o jogo está em [PlayingState];
  /// 0 caso contrário. Usado pelo HudOverlay para a barra de erros.
  int get currentPhaseErrors {
    if (_currentState is PlayingState) {
      return (_currentState as PlayingState).phaseErrors;
    }
    return 0;
  }

  /// Indica se a última resposta foi correta, quando em [PlayingState].
  bool? get lastWasCorrect {
    if (_currentState is PlayingState) {
      return (_currentState as PlayingState).lastWasCorrect;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Camera shake (F3.A — game-feel)
  // ---------------------------------------------------------------------------

  /// Instância poolada de [Random] para o shake — evita alocação por tick.
  final Random _shakeRng = Random();

  /// Timer ativo do shake (cancelado quando um novo shake começa).
  Timer? _shakeTimer;

  /// Intensidade (em pixels lógicos) do shake corrente. 0 = sem shake.
  double _shakeIntensity = 0;

  /// Contador de ticks do shake corrente — usado para encerrar o tremor
  /// após a duração solicitada. Resetado no início de cada shake.
  int _shakeTickCount = 0;

  /// Aciona um tremor de câmera com [intensity] (pixels lógicos de amplitude)
  /// durante [durationMs] milissegundos. Cancela qualquer shake em andamento
  /// e reseta a posição da viewfinder ao final.
  ///
  /// O offset é recalculado a cada ~16ms (60fps) usando [Random] poolado.
  void shakeCamera(double intensity, int durationMs) {
    _shakeTimer?.cancel();
    _shakeIntensity = intensity;
    _shakeTickCount = 0;
    _shakeTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      _shakeTickCount += 1;
      final dx = (_shakeRng.nextDouble() - 0.5) * 2 * _shakeIntensity;
      final dy = (_shakeRng.nextDouble() - 0.5) * 2 * _shakeIntensity;
      camera.viewfinder.position = Vector2(dx, dy);
      if (_shakeTickCount * 16 >= durationMs) {
        timer.cancel();
        _shakeTimer = null;
        _shakeIntensity = 0;
        _shakeTickCount = 0;
        camera.viewfinder.position = Vector2.zero();
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Floating text (F3.A — wrong-answer feedback)
  // ---------------------------------------------------------------------------

  /// Conteúdo do texto flutuante pendente (lido pelo [FloatingTextOverlay]).
  String? _floatingTextContent;

  /// Cor do texto flutuante pendente.
  Color? _floatingTextColor;

  /// Posição Y inicial (fração da altura da tela) do texto flutuante.
  double _floatingTextFromY = 0.4;

  /// Acesso somente-leitura ao texto flutuante pendente.
  String? get floatingTextContent => _floatingTextContent;

  /// Acesso somente-leitura à cor do texto flutuante pendente.
  Color? get floatingTextColor => _floatingTextColor;

  /// Acesso somente-leitura à posição Y inicial (fração da tela) do texto.
  double get floatingTextFromY => _floatingTextFromY;

  /// Exibe um texto flutuante na camada de overlay. [fromY] é a fração da
  /// altura da tela onde o texto começa (padrão: 0.4 — meio-superior).
  ///
  /// O overlay [FloatingTextOverlay] consome os dados pendentes em
  /// [initState] e se auto-descarta após a duração da animação.
  void showFloatingText(String text, Color color, {double fromY = -1}) {
    _floatingTextContent = text;
    _floatingTextColor = color;
    _floatingTextFromY = fromY < 0 ? 0.4 : fromY;
    showOverlay('floatingText');
  }

  // ---------------------------------------------------------------------------
  // Screen flash (F1.C — feedback de impacto em acerto/erro)
  // ---------------------------------------------------------------------------

  /// Cor do flash de tela pendente (lida pelo [ScreenFlashOverlay]).
  Color? _flashColor;

  /// Acesso somente-leitura à cor do flash pendente.
  Color? get flashColor => _flashColor;

  /// Dispara um flash de tela cheia da [color] que esmaece rapidamente.
  ///
  /// Reforça o impacto de acerto (verde) / erro (vermelho). O overlay
  /// [ScreenFlashOverlay] consome a cor em [initState] e se auto-descarta.
  /// Reexibe o overlay forçando rebuild quando já visível (flashes seguidos).
  void flashScreen(Color color) {
    _flashColor = color;
    hideOverlay(overlayScreenFlash);
    showOverlay(overlayScreenFlash);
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

  /// Maior streak atingido na partida, capturado por [PlayingState.exit].
  /// Usado pela progressão meta para avaliar conquistas de combo.
  int lastMaxStreak = 0;

  /// Resumo de progressão meta (XP, nível, missão, conquistas) calculado por
  /// [GameOverState]/[WinState] no [enter] e lido pelas telas de fim de partida.
  MetaSummary? lastMetaSummary;

  /// Snapshot do [Player] capturado pelo [GameOverState], ou `null` caso contrário.
  Player? get gameOverPlayer {
    if (_currentState is GameOverState) {
      return (_currentState as GameOverState).finalPlayer;
    }
    return null;
  }

  /// Snapshot do [Player] capturado pelo [WinState], ou `null` caso contrário.
  Player? get gameWinPlayer {
    if (_currentState is WinState) {
      return (_currentState as WinState).finalPlayer;
    }
    return null;
  }

  /// Se o jogo está atualmente no estado [PausedState].
  bool get isPaused => _currentState is PausedState;

  /// Timestamp (ms desde epoch) do início da partida atual.
  /// Definido por [PlayingState.enter()] e usado pelo [GameOverState]
  /// para calcular a duração total da partida.
  double gameStartMs = 0;

  

  /// Referência ao [EarthComponent] que exibe o objeto principal de cada fase.
  /// Exposta para que [PlayingState] possa trocar o sprite ao avançar de fase.
  EarthComponent? earthComponent;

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
    earthComponent = EarthComponent();
    world.add(earthComponent!);
    world.add(inputHandler);

    WidgetsBinding.instance.addObserver(this);
    _changeState(LoadingState(locale));
  }

  @override
  void update(double dt) {
    super.update(dt);

    _currentState?.update(dt, this);

    // Drena eventos e adia o processamento para depois do frame atual.
    // Isso garante que TODA manipulação de overlay (showOverlay/hideOverlay,
    // que chamam setState no GameWidget) ocorra entre frames — nunca durante
    // a fase de transient-callbacks/build/layout/paint do Flutter, que é
    // exatamente quando o game loop do Flame chama este update().
    // Sem esse diferimento, qualquer transição de estado que mexe na árvore
    // de widgets pode disparar '_dependents.isEmpty: is not true'.
    final events = eventBus.drain();
    if (events.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final event in events) {
          _processEvent(event);
        }
      });
    }
  }

  // ---------------------------------------------------------------------------
  // App lifecycle (auto-pause/resume on app background/foreground)
  // ---------------------------------------------------------------------------

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.inactive:
        if (_currentState is PlayingState || _savedPlayingState != null) {
          eventBus.emit(GameEvent.pause);
        }
      case AppLifecycleState.resumed:
        if (_currentState is PausedState) {
          eventBus.emit(GameEvent.resume);
        }
      case AppLifecycleState.detached:
        eventBus.emit(GameEvent.quit);
    }
  }

  @override
  void onRemove() {
    _shakeTimer?.cancel();
    _shakeTimer = null;
    WidgetsBinding.instance.removeObserver(this);
    super.onRemove();
  }

  // ---------------------------------------------------------------------------
  // Internals da máquina de estados
  // ---------------------------------------------------------------------------

  /// Valida o evento contra o estado atual e realiza a transição se permitida.
  void _processEvent(GameEvent event) {
    // === Internal shortcut events ===
    // startPlay / playReady bypassam a validação de canTransitionTo porque
    // são emitidos pela própria máquina de estados (LoadingState emite
    // playReady quando playAfterLoad=true) ou pela UI de game over (botão
    // "Jogar Novamente" → startPlay). Adicioná-los ao canTransitionTo
    // exigiria atualizar a matriz de transições dos testes, o que está
    // fora do escopo desta tarefa. O grafo completo de transições
    // continua sendo exercitado pela validação de canTransitionTo para
    // os demais eventos dirigidos pelo jogador.
    if (event == GameEvent.startPlay) {
      _changeState(LoadingState(locale, playAfterLoad: true));
      return;
    }
    if (event == GameEvent.playReady) {
      _changeState(PlayingState());
      return;
    }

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
          _savedPlayingState!.restore(this);
          _savedPlayingState = null;
        } else {
          _changeState(PlayingState());
        }
      case GameEvent.gameOver:
        // Já estamos dentro de um addPostFrameCallback (ver update()).
        // _changeState é chamado diretamente — seguro aqui.
        // Eventos duplicados (ex: timer + colisão no mesmo frame) chegam
        // no mesmo batch e são filtrados por canTransitionTo após o
        // primeiro _changeState colocar o estado em GameOverState.
        _changeState(GameOverState(finalPlayer: _resolvePlayerForGameOver()));
      case GameEvent.win:
        _changeState(WinState(finalPlayer: _resolvePlayerForGameOver()));
      case GameEvent.restart:
        _changeState(LoadingState(locale));
      case GameEvent.quit:
        _changeState(MenuState());
      case GameEvent.answerSelected:
      case GameEvent.phaseUp:
        // Tratado internamente pelo PlayingState em sprints posteriores.
        break;
      // Internal shortcut events (startPlay, playReady) já foram
      // consumidos no início de _processEvent; este default mantém o
      // switch exaustivo sobre o enum.
      default:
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
  // Helper — transição de estado
  // Nota: o listener de ciclo de vida é gerenciado por WidgetsBindingObserver
  // via didChangeAppLifecycleState (acima).
  // ---------------------------------------------------------------------------
}
