import 'package:flutter/material.dart';

import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Overlay de pausa semitransparente.
///
/// Visível apenas durante [PausedState]. O [QuizCrashGame.isPaused]
/// é `true` enquanto este overlay está ativo. O estado é ativado por
/// [GameEvent.pause] (botão de pause ou app em background) e desativado
/// por [GameEvent.resume]. Os botões emitem eventos diretamente no
/// [QuizCrashGame.eventBus] (GameEventBus), que drena a fila FIFO a
/// cada frame.
///
/// Layout:
///   - Fundo preto com 70% de opacidade.
///   - Texto "PAUSADO" centralizado (fonte Orbitron, 40 px).
///   - Botão "Continuar" → emite [GameEvent.resume].
///   - Botão "Sair" → emite [GameEvent.quit].
///   - Animação de fade-in na entrada (300 ms).
class PauseOverlay extends StatefulWidget {
  /// Referência ao jogo para acessar o [GameEventBus].
  final QuizCrashGame game;

  const PauseOverlay({super.key, required this.game});

  @override
  State<PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<PauseOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    // Controlador de animação configurado para 300 ms.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    // Fade-in: opacidade de 0.0 → 1.0 com curva easeIn.
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    // Dispara a animação assim que o overlay é montado.
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        // Fundo preto semitransparente cobre toda a tela do jogo.
        color: Colors.black.withValues(alpha: 0.7),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Título "PAUSADO" em fonte Orbitron.
              const Text(
                'PAUSADO',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 48),
              // Botão "Continuar" — emite GameEvent.resume via eventBus.
              // O estado PausedState faz exit e restaura o PlayingState salvo.
              ElevatedButton(
                onPressed: () =>
                    widget.game.eventBus.emit(GameEvent.resume),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Continuar'),
              ),
              const SizedBox(height: 20),
              // Botão "Sair" — emite GameEvent.quit via eventBus.
              // Retorna ao MenuState, descartando a partida atual.
              ElevatedButton(
                onPressed: () => widget.game.eventBus.emit(GameEvent.quit),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF44336),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Sair'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
