import 'package:flutter/material.dart';
import 'package:flame/game.dart';

import 'package:quiz_crash/core/constants.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';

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
          return GameWidget(game: QuizCrashGame(locale: locale));
        },
      ),
    );
  }
}
