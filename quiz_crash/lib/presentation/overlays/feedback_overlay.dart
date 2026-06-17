import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/motion_constants.dart';

/// Feedback visual breve exibido após o jogador responder uma pergunta.
///
/// Aparece durante [PlayingState] com um debounce visual de 300 ms
/// (configurado em [GameConstants.answerDebounceMs]) entre respostas.
/// Usa [QuizCrashGame.lastWasCorrect] como origem dos dados.
///
///   - `isCorrect == true` → check-mark verde (✓).
///   - `isCorrect == false` → X vermelho (✗).
///
/// Sequência de animação (800 ms total):
///   1. Escala 0.5 → 1.2 → 1.0 durante os primeiros 300 ms (pop-in).
///   2. Fade-out nos 500 ms restantes.
///   3. Chama [onComplete] quando a animação termina.
class FeedbackOverlay extends StatefulWidget {
  /// Se a resposta do jogador estava correta.
  final bool isCorrect;

  /// Callback chamado ao fim da animação (800 ms).
  /// Normalmente usado para disparar [GameEvent.answerSelected]
  /// e avançar para a próxima pergunta.
  final VoidCallback onComplete;

  const FeedbackOverlay({
    super.key,
    required this.isCorrect,
    required this.onComplete,
  });

  @override
  State<FeedbackOverlay> createState() => _FeedbackOverlayState();
}

class _FeedbackOverlayState extends State<FeedbackOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    // Controlador de animação com duração total via MotionConstants.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.feedbackDurationMs),
    );

    // Escala: 0.5 → 1.2 → 1.0 durante os primeiros 37.5% da animação (≈300 ms).
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.5, end: 1.2), weight: 0.6),
      TweenSequenceItem(tween: Tween<double>(begin: 1.2, end: 1.0), weight: 0.4),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.375, curve: Curves.easeOut),
      ),
    );

    // Opacidade: cheia nos primeiros 300 ms, fade-out nos 500 ms finais.
    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.375, 1.0, curve: Curves.easeIn),
      ),
    );

    // Notifica o callback ao final da animação para limpar o overlay.
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete();
      }
    });

    // Inicia a animação imediatamente.
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder reconstrói a cada tick da animação,
    // aplicando opacidade e escala ao símbolo de feedback.
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacityAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          ),
        );
      },
      // ✓ (U+2713) para acerto, ✗ (U+2717) para erro.
      child: Center(
        child: Text(
          widget.isCorrect ? '\u{2713}' : '\u{2717}',
          style: TextStyle(
            color: widget.isCorrect ? AppColors.correct : AppColors.wrong,
            fontSize: 80,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
