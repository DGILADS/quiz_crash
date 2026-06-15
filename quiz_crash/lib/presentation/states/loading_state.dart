import 'package:flutter/cupertino.dart';

import 'package:quiz_crash/core/game_context_factory.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Initial loading state that bootstraps the game context.
///
/// On [enter] it kicks off an async [GameContextFactory.create] call.
/// On success: stores the context in the game and emits [GameEvent.loaded].
/// On failure: stores the error message and emits [GameEvent.error].
///
/// The async work is fire-and-forget (not awaited) — results flow back
/// through the event bus during the next [update] cycle.
class LoadingState implements IGameState {
  final Locale _locale;

  LoadingState(this._locale);

  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('LoadingState entered');

    GameContextFactory.create(_locale).then((ctx) async {
      game.context = ctx;
      await ctx.audioService.preload();
      game.eventBus.emit(GameEvent.loaded);
    }).catchError((Object error) {
      game.lastErrorMessage = error.toString();
      game.eventBus.emit(GameEvent.error);
    });
  }

  @override
  void exit(QuizCrashGame game) {
    // No cleanup needed.
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // The async loading Future handles itself; no per-frame work.
  }

  @override
  bool canTransitionTo(GameEvent event) {
    return event == GameEvent.loaded || event == GameEvent.error;
  }
}
