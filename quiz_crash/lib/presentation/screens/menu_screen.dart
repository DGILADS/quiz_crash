import 'package:flutter/material.dart';

import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Full-screen menu overlay.
///
/// Layout:
///   - Semi-transparent black background.
///   - Title "QUIZ CRASH" centered at top with fade-in animation.
///   - Subtitle below the title.
///   - "JOGAR" button centered → emits [GameEvent.start].
///   - Version text "versão 1.0.0" pinned at the bottom.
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

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: Column(
        children: [
          const Spacer(flex: 3),
          // Title with fade-in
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
          // Subtitle
          const Text(
            'Salve a Terra respondendo perguntas de ciência!',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(flex: 2),
          // JOGAR button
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
          // Version text at bottom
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
