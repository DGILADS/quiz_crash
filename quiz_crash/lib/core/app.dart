import 'package:flutter/material.dart';

import 'package:quiz_crash/core/constants.dart' show GameConstants;
import 'package:quiz_crash/core/theme.dart' show QuizCrashTheme;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/screens/game_screen.dart'
    show GameScreen;

class QuizCrashApp extends StatelessWidget {
  const QuizCrashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: GameConstants.title,
      theme: QuizCrashTheme.dark,
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) {
          final locale = Localizations.localeOf(context);
          return GameScreen(game: QuizCrashGame(locale: locale));
        },
      ),
    );
  }
}
