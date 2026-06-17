import 'package:flutter/material.dart';

import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Tela inicial do jogo — menu principal em tela cheia.
///
/// Exibe o título "QUIZ CRASH" com animação de fade-in, subtítulo
/// descritivo, botão "JOGAR" que emite [GameEvent.start] para iniciar
/// a partida e texto de versão fixado no rodapé.
///
/// Corresponde ao estado inicial do jogo (antes do jogo começar).
/// Usada como overlay [QuizCrashGame.overlayMenu] no [GameScreen].
class MenuScreen extends StatefulWidget {
  final QuizCrashGame game;

  const MenuScreen({super.key, required this.game});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  /// Inicializa o controlador de animação e dispara o fade-in do título.
  @override
  void initState() {
    super.initState();
    // Animação de fade-in para o título — 800ms com curva easeOut.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  /// Libera o controlador de animação ao remover a tela.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Constrói o layout do menu: fundo semi-transparente, título animado,
  /// subtítulo, botão jogar e versão no rodapé.
  @override
  Widget build(BuildContext context) {
    return Container(
      // Fundo preto com 85% de opacidade para manter o jogo visível por trás.
      color: Colors.black.withValues(alpha: 0.85),
      child: Column(
        children: [
          const Spacer(flex: 3),
          // Título com animação de fade-in (fonte Orbitron para identidade visual).
          FadeTransition(
            opacity: _fadeAnimation,
            child: const Text(
              'QUIZ CRASH',
              style: TextStyle(
                fontFamily: 'Orbitron',
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Subtítulo descritivo do tema do jogo.
          const Text(
            'Salve a Terra respondendo perguntas de ciência!',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(flex: 2),
          // Botão "JOGAR" — emite GameEvent.start via EventBus para iniciar o jogo.
          // A transição é gerenciada por QuizCrashGame._processEvent() no core.
          ElevatedButton(
            onPressed: () => widget.game.eventBus.emit(GameEvent.start),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 18),
              textStyle: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('JOGAR'),
          ),
          const Spacer(flex: 3),
          // Texto de versão fixado no rodapé (cor discreta para não distrair).
          const Padding(
            padding: EdgeInsets.only(bottom: 24),
            child: Text(
              'versão 1.0.0',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
