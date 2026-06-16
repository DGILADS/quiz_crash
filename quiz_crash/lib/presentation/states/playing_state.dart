import 'dart:math' show Random;
import 'dart:ui' show Color;

import 'package:quiz_crash/core/constants.dart'
    show GameConstants, MeteorConstants;
import 'package:quiz_crash/domain/entities/meteor.dart' show Meteor;
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/entities/question.dart' show Question;
import 'package:quiz_crash/domain/entities/quiz_result.dart' show QuizResult;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/components/meteor_component.dart'
    show MeteorComponent;
import 'package:quiz_crash/presentation/game/components/particle_component.dart'
    show ParticleComponent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/states/i_game_state.dart'
    show IGameState;

/// Core gameplay state.
///
/// Manages the [player] state, question pool, phase timer, falling meteor,
/// and particle effects. Integrates quiz answer flow, score calculation,
/// streak/penalty mechanics, and phase level-up transitions.
///
/// Overlay lifecycle (Sprint 6):
///   - On [enter]: shows `hud` and `question` overlays.
///   - On answer: shows `feedback` overlay, reveals correct/wrong on buttons.
///   - On [exit]: removes `hud`, `question`, and `feedback` overlays.
class PlayingState implements IGameState {
  Player player = Player();
  List<Question> questionPool = [];
  List<String> usedQuestionIds = [];
  Question? currentQuestion;

  /// The index the player last selected, or `null` before any answer.
  int? lastSelectedIndex;

  /// The index of the correct answer for the most recent question.
  int? lastCorrectIndex;

  /// Whether the most recent answer was correct.
  bool? lastWasCorrect;

  MeteorComponent? _meteorComponent;
  ParticleComponent? _particleComponent;
  double _questionStartMs = 0;
  bool _feedbackActive = false;
  double _lastTickTime = -5; // ensures first tick plays immediately in warning zone

  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('PlayingState entered');

    final ctx = game.context!;
    player = Player();
    questionPool = ctx.quizRepository.shufflePool(ctx.questions);
    usedQuestionIds = [];

    // Reset timer with current phase time.
    final phase = ctx.difficultyService.currentPhase(player, ctx.config);
    ctx.timerService.reset(phase.timeSeconds.toDouble());

    // Spawn the meteor.
    _spawnMeteor(game);

    // Add persistent particle component.
    _particleComponent = ParticleComponent();
    game.add(_particleComponent!);

    // Show HUD and question overlays.
    game.showOverlay(QuizCrashGame.overlayHud);
    game.showOverlay(QuizCrashGame.overlayQuestion);

    // Load the first question.
    _loadNextQuestion(game);
  }

  @override
  void exit(QuizCrashGame game) {
    // Store meteor position for explosion in GameOverState.
    if (_meteorComponent != null) {
      game.lastMeteorPosition = _meteorComponent!.position;
    }
    _removeMeteor(game);
    if (_particleComponent != null && _particleComponent!.isMounted) {
      _particleComponent!.removeFromParent();
    }
    _particleComponent = null;

    // Remove all overlays managed by this state.
    game.hideOverlay(QuizCrashGame.overlayHud);
    game.hideOverlay(QuizCrashGame.overlayQuestion);
    if (_feedbackActive) {
      game.hideOverlay(QuizCrashGame.overlayFeedback);
      _feedbackActive = false;
    }
  }

  @override
  void update(double dt, QuizCrashGame game) {
    final cappedDt = dt.clamp(0.0, 1.0 / 30.0);
    game.context!.timerService.tick(cappedDt);

    // Play tick sound every second when timer is in warning zone (< 5 s).
    final remaining = game.context!.timerService.remaining;
    if (remaining > 0 && remaining <= 5) {
      _lastTickTime += cappedDt;
      if (_lastTickTime >= 1.0) {
        _lastTickTime = 0.0;
        game.context!.audioService.playTick();
      }
    } else {
      _lastTickTime = -5; // reset when not in warning zone
    }

    // Timer expired → game over.
    if (game.context!.timerService.isExpired) {
      game.eventBus.emit(GameEvent.gameOver);
      return;
    }

    // Process pending answer from InputHandler.
    final answerIndex = game.inputHandler.pendingAnswerIndex;
    if (answerIndex != null && currentQuestion != null) {
      game.inputHandler.pendingAnswerIndex = null;
      _handleAnswer(answerIndex, game);
    }
  }

  // ---------------------------------------------------------------------------
  // Answer handling
  // ---------------------------------------------------------------------------

  void _handleAnswer(int selectedIndex, QuizCrashGame game) {
    final ctx = game.context!;
    final timeTaken =
        DateTime.now().millisecondsSinceEpoch.toDouble() - _questionStartMs;

    final result = ctx.quizRepository.checkAnswer(
      currentQuestion!,
      selectedIndex,
      timeTaken,
    );

    // Track answer state for overlays.
    lastSelectedIndex = selectedIndex;
    lastCorrectIndex = currentQuestion!.correctIndex;
    lastWasCorrect = result.isCorrect;

    // Show feedback overlay.
    _feedbackActive = true;
    game.showOverlay(QuizCrashGame.overlayFeedback);

    if (result.isCorrect) {
      _handleCorrect(game, result);
    } else {
      _handleWrong(game, result);
    }

    // Schedule: remove feedback, then load next question.
    _scheduleNextQuestion(game);
  }

  void _handleCorrect(QuizCrashGame game, QuizResult result) {
    final ctx = game.context!;
    usedQuestionIds.add(currentQuestion!.id);

    // Compute remaining time ratio for score bonus (real timer state, not 1.0).
    final limit = ctx.timerService.limit;
    final remainingRatio =
        limit > 0 ? (ctx.timerService.remaining / limit).clamp(0.0, 1.0) : 0.0;

    // Apply score.
    player =
        ctx.scoreService.applyCorrect(player, result, remainingRatio, ctx.config);

    // Green particle burst at meteor position.
    _emitParticles(const Color(0xFF4CAF50), 8);

    // Audio feedback.
    ctx.audioService.playCorrect();

    // Reset meteor (disappears and respawns).
    _removeMeteor(game);
    _spawnMeteor(game);

    // Check phase level-up.
    if (ctx.difficultyService.shouldLevelUp(player, ctx.config)) {
      final newPhase = ctx.difficultyService.currentPhase(player, ctx.config);
      player = player.copyWith(phase: newPhase.number);
      ctx.timerService.reset(newPhase.timeSeconds.toDouble());
      ctx.audioService.playPhaseUp();
      game.eventBus.emit(GameEvent.phaseUp);
    }
  }

  void _handleWrong(QuizCrashGame game, QuizResult result) {
    final ctx = game.context!;
    usedQuestionIds.add(currentQuestion!.id);

    // Apply penalty to score.
    player = ctx.scoreService.applyWrong(player, result, ctx.config);

    // Shake meteor.
    _meteorComponent?.shake();

    // Red particle burst at meteor position.
    _emitParticles(const Color(0xFFF44336), 4);

    // Audio feedback.
    ctx.audioService.playWrong();

    // Time penalty.
    ctx.timerService.tick(ctx.config.penalty.wrongAnswerTimeLoss.toDouble());
  }

  /// Waits ~1.2 s so the player can see the feedback, then removes the
  /// feedback overlay, resets answer state, and loads the next question.
  void _scheduleNextQuestion(QuizCrashGame game) {
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!_feedbackActive) return; // Already cleaned up (exit).
      _feedbackActive = false;
      game.hideOverlay(QuizCrashGame.overlayFeedback);

      // Reset answer state so buttons return to neutral.
      // The overlay will rebuild with the new question on next frame.
      lastSelectedIndex = null;
      lastCorrectIndex = null;
      lastWasCorrect = null;

      _loadNextQuestion(game);
    });
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _spawnMeteor(QuizCrashGame game) {
    final ctx = game.context!;
    final phase = ctx.difficultyService.currentPhase(player, ctx.config);

    final half = MeteorConstants.meteorWidth / 2;
    final randomX = half +
        Random().nextDouble() *
            (GameConstants.gameWidth - MeteorConstants.meteorWidth);

    final meteor = Meteor(
      x: randomX,
      speed: 50.0 * phase.meteorSpeed,
      phase: phase.number,
    );

    _meteorComponent = MeteorComponent(meteor: meteor);
    game.add(_meteorComponent!);
  }

  void _removeMeteor(QuizCrashGame game) {
    if (_meteorComponent != null && _meteorComponent!.isMounted) {
      _meteorComponent!.removeFromParent();
    }
    _meteorComponent = null;
  }

  void _emitParticles(Color color, int count) {
    if (_meteorComponent != null && _particleComponent != null) {
      _particleComponent!.burst(_meteorComponent!.position, count, color);
    }
    // Silent if components are not yet ready (enter phase).
  }

  void _loadNextQuestion(QuizCrashGame game) {
    final ctx = game.context!;
    final phase = ctx.difficultyService.currentPhase(player, ctx.config);
    currentQuestion =
        ctx.quizRepository.next(questionPool, phase.number, usedQuestionIds);
    _questionStartMs = DateTime.now().millisecondsSinceEpoch.toDouble();
  }

  @override
  bool canTransitionTo(GameEvent event) {
    return event == GameEvent.pause ||
        event == GameEvent.gameOver ||
        event == GameEvent.answerSelected;
  }
}
