import 'package:flutter/material.dart' show
    BuildContext, SizedBox, StatelessWidget, Widget;
import 'package:flame/game.dart' show GameWidget;

import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/overlays/feedback_overlay.dart'
    show FeedbackOverlay;
import 'package:quiz_crash/presentation/overlays/hud_overlay.dart'
    show HudOverlay;
import 'package:quiz_crash/presentation/overlays/pause_overlay.dart'
    show PauseOverlay;
import 'package:quiz_crash/presentation/overlays/question_overlay.dart'
    show QuestionOverlay;
import 'package:quiz_crash/presentation/overlays/error_overlay.dart'
    show ErrorOverlay;
import 'package:quiz_crash/presentation/screens/game_over_screen.dart'
    show GameOverScreen;
import 'package:quiz_crash/presentation/screens/menu_screen.dart'
    show MenuScreen;

/// Wrapper widget that embeds the Flame [GameWidget] with all overlay
/// builders.
///
/// Extracted from [QuizCrashApp] so the game screen can be used standalone.
class GameScreen extends StatelessWidget {
  final QuizCrashGame game;

  const GameScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return GameWidget<QuizCrashGame>(
      game: game,
      overlayBuilderMap: <String, Widget Function(BuildContext, QuizCrashGame)>{
        QuizCrashGame.overlayHud: (ctx, g) => HudOverlay(
              player: g.currentPlayer,
              timerService: g.context!.timerService,
            ),
        QuizCrashGame.overlayQuestion: (ctx, g) {
          final question = g.currentQuestion;
          if (question == null) return const SizedBox.shrink();
          return QuestionOverlay(
            question: question,
            onAnswer: g.inputHandler.onTapAnswer,
          );
        },
        QuizCrashGame.overlayFeedback: (ctx, g) => FeedbackOverlay(
              isCorrect: g.lastWasCorrect ?? false,
              onComplete: () {/* timing handled by PlayingState */},
            ),
        QuizCrashGame.overlayPause: (ctx, g) => PauseOverlay(game: g),
        QuizCrashGame.overlayMenu: (ctx, g) => MenuScreen(game: g),
        QuizCrashGame.overlayGameOver: (ctx, g) => GameOverScreen(game: g),
        QuizCrashGame.overlayError: (ctx, g) => ErrorOverlay(game: g),
      },
    );
  }
}
