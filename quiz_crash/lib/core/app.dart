import 'package:flutter/material.dart';

import 'package:quiz_crash/core/constants.dart' show GameConstants;
import 'package:quiz_crash/core/theme.dart' show QuizCrashTheme;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/screens/game_screen.dart'
    show GameScreen;

/// Widget raiz do app — configura tema, locale e dispara o jogo.
///
/// Força o locale para português (`pt`) porque o arquivo de perguntas
/// em inglês (`questions_en.json`) está vazio, o que causaria
/// [ErrorState]. O [Builder] é usado para garantir que o [MaterialApp]
/// já esteja no contexto ao criar a tela do jogo.
class QuizCrashApp extends StatelessWidget {
  const QuizCrashApp({super.key});

  /// Constrói o [MaterialApp] com tema escuro, locale fixo `pt` e
  /// a [GameScreen] como tela inicial.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: GameConstants.title,
      theme: QuizCrashTheme.dark,
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) {
          // Força locale português para que questions_pt.json seja sempre
          // carregado, independentemente do idioma do sistema. O arquivo
          // questions_en.json está vazio e causaria ErrorState.
          const locale = Locale('pt');
          return GameScreen(game: QuizCrashGame(locale: locale));
        },
      ),
    );
  }
}
