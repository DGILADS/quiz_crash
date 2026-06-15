import 'package:flutter/material.dart';
import 'package:flame/game.dart' show GameWidget;

import 'package:quiz_crash/core/constants.dart' show GameConstants;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/overlays/feedback_overlay.dart'
    show FeedbackOverlay;
import 'package:quiz_crash/presentation/overlays/hud_overlay.dart'
    show HudOverlay;
import 'package:quiz_crash/presentation/overlays/question_overlay.dart'
    show QuestionOverlay;

class QuizCrashApp extends StatelessWidget {
  const QuizCrashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: GameConstants.title,
      theme: ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) {
          final locale = Localizations.localeOf(context);
          return GameWidget(
            game: QuizCrashGame(locale: locale),
            overlayBuilderMap: <String, Widget Function(BuildContext, QuizCrashGame)>{
              QuizCrashGame.overlayHud: (ctx, game) => HudOverlay(
                    player: game.currentPlayer,
                    timerService: game.context!.timerService,
                  ),
              QuizCrashGame.overlayQuestion: (ctx, game) {
                final question = game.currentQuestion;
                if (question == null) return const SizedBox.shrink();
                return QuestionOverlay(
                  question: question,
                  onAnswer: game.inputHandler.onTapAnswer,
                );
              },
              QuizCrashGame.overlayFeedback: (ctx, game) => FeedbackOverlay(
                    isCorrect: game.lastWasCorrect ?? false,
                    onComplete: () {/* timing handled by PlayingState */},
                  ),
              QuizCrashGame.overlayPause: (ctx, game) => const Center(
                    child: Text(
                      'Paused',
                      style: TextStyle(color: Colors.white, fontSize: 32),
                    ),
                  ),
              QuizCrashGame.overlayMenu: (ctx, game) => const Center(
                    child: Text(
                      'Menu',
                      style: TextStyle(color: Colors.white, fontSize: 32),
                    ),
                  ),
              QuizCrashGame.overlayGameOver: (ctx, game) => const Center(
                    child: Text(
                      'Game Over',
                      style: TextStyle(color: Colors.white, fontSize: 32),
                    ),
                  ),
            },
          );
        },
      ),
    );
  }
}
