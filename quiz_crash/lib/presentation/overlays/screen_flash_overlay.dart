import 'dart:async' show Timer;

import 'package:flutter/material.dart';

import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Overlay de flash de tela cheia — um clarão colorido que esmaece
/// rapidamente para reforçar o impacto de acerto (verde) ou erro (vermelho).
///
/// A cor é lida do estado pendente de [QuizCrashGame.flashColor] em
/// [initState] (o overlayBuilderMap não aceita argumentos). O veil cobre
/// toda a tela com [IgnorePointer] (nunca bloqueia toque) e se auto-descarta
/// ao fim da animação.
class ScreenFlashOverlay extends StatefulWidget {
  final QuizCrashGame game;

  const ScreenFlashOverlay({super.key, required this.game});

  @override
  State<ScreenFlashOverlay> createState() => _ScreenFlashOverlayState();
}

class _ScreenFlashOverlayState extends State<ScreenFlashOverlay>
    with SingleTickerProviderStateMixin {
  static const int _durationMs = 280;

  late final AnimationController _controller;
  late final Animation<double> _opacity;
  Timer? _dismissTimer;
  late final Color _color;

  @override
  void initState() {
    super.initState();
    _color = widget.game.flashColor ?? const Color(0xFFFFFFFF);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _durationMs),
    );
    // Clarão: opacidade inicial visível → 0 (easeOut).
    _opacity = Tween<double>(begin: 0.38, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();

    _dismissTimer = Timer(
      const Duration(milliseconds: _durationMs),
      () => widget.game.hideOverlay(QuizCrashGame.overlayScreenFlash),
    );
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            color: _color.withValues(alpha: _opacity.value),
          );
        },
      ),
    );
  }
}
