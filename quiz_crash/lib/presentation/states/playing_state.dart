import 'package:quiz_crash/domain/entities/player.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Core gameplay state.
///
/// Manages the [player] state, question pool, and phase timer.
/// On [enter] it initialises the player, shuffles the question pool,
/// resets the timer with the first phase duration, and loads the first
/// question. On each [update] the timer ticks; if it expires the state
/// emits [GameEvent.gameOver] through the event bus.
///
/// Detailed quiz logic (answer checking, scoring, meteors) is added in
/// Sprint 5.
class PlayingState implements IGameState {
  Player player = Player();
  List<Question> questionPool = [];
  List<String> usedQuestionIds = [];
  Question? currentQuestion;

  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('PlayingState entered');

    final ctx = game.context!;
    player = Player();
    questionPool = ctx.quizRepository.shufflePool(ctx.questions);
    usedQuestionIds = [];

    // Reset timer with first phase time.
    final firstPhase = ctx.config.phases.first;
    ctx.timerService.reset(firstPhase.timeSeconds.toDouble());

    // Load first question.
    currentQuestion = ctx.quizRepository.next(questionPool, 1, usedQuestionIds);
  }

  @override
  void exit(QuizCrashGame game) {
    // No cleanup needed.
  }

  @override
  void update(double dt, QuizCrashGame game) {
    final cappedDt = dt.clamp(0.0, 1.0 / 30.0);
    game.context!.timerService.tick(cappedDt);

    if (game.context!.timerService.isExpired) {
      game.eventBus.emit(GameEvent.gameOver);
    }
  }

  @override
  bool canTransitionTo(GameEvent event) {
    return event == GameEvent.pause || event == GameEvent.gameOver;
  }
}
