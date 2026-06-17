import 'dart:async' show Timer;

import 'package:flutter/material.dart';

import 'package:quiz_crash/core/motion_constants.dart' show MotionConstants;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Overlay de texto flutuante usado para feedback rápido (ex: "−5s" em
/// resposta errada). O texto sobe (drift) e desbota (fade-out) ao longo
/// da duração da animação, depois auto-descarta.
///
/// Os parâmetros visuais (texto, cor, posição Y) são lidos do estado
/// pendente de [QuizCrashGame] em [initState] — o overlayBuilderMap não
/// aceita argumentos customizados.
class FloatingTextOverlay extends StatefulWidget {
  final QuizCrashGame game;

  /// Posição Y inicial (fração da altura da tela) — default: 0.4
  /// (meio-superior). Pode ser sobrescrita via construtor; se negativa
  /// usa o valor lido do [QuizCrashGame.floatingTextFromY].
  final double fromY;

  const FloatingTextOverlay({
    super.key,
    required this.game,
    this.fromY = -1,
  });

  @override
  State<FloatingTextOverlay> createState() => _FloatingTextOverlayState();
}

class _FloatingTextOverlayState extends State<FloatingTextOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _positionAnimation;
  late final Animation<double> _opacityAnimation;
  Timer? _dismissTimer;

  /// Texto e cor consumidos do estado pendente do game em [initState].
  late final String _text;
  late final Color _color;
  late final double _fromY;

  @override
  void initState() {
    super.initState();
    // Consome os dados pendentes do game (definidos por [showFloatingText]).
    _text = widget.game.floatingTextContent ?? '';
    _color = widget.game.floatingTextColor ?? const Color(0xFFFFFFFF);
    _fromY = widget.fromY >= 0
        ? widget.fromY
        : widget.game.floatingTextFromY;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.floatingTextMs),
    );
    // Position drift: sobe 20% da tela ao longo da duração (easeOut).
    _positionAnimation = Tween<double>(begin: 0.0, end: -0.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    // Opacity: 1.0 → 0.0 (easeIn).
    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();

    // Auto-descarta o overlay quando a animação termina.
    _dismissTimer = Timer(
      const Duration(milliseconds: MotionConstants.floatingTextMs),
      () => widget.game.hideOverlay('floatingText'),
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
          // FractionalOffset em y: 0.0 = topo, 1.0 = base.
          // _fromY é onde o texto começa; _positionAnimation sobe a partir daí.
          final double dy = _fromY + _positionAnimation.value;
          return Align(
            alignment: FractionalOffset(0.5, dy),
            child: Opacity(
              opacity: _opacityAnimation.value,
              child: Text(
                _text,
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: _color,
                  letterSpacing: 2,
                  shadows: <Shadow>[
                    Shadow(
                      blurRadius: 12,
                      color: _color,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
