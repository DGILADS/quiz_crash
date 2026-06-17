import 'dart:async' show Timer;

import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart' show AppColors;
import 'package:quiz_crash/core/motion_constants.dart' show MotionConstants;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Banner centralizado "FASE {n}" exibido brevemente após o jogador
/// avançar de fase.
///
/// Animação de scale com curva `elasticOut` (entrada saltitante) +
/// fade-out nos últimos 30% da duração. Auto-descarta via [Timer]
/// chamando `hideOverlay(overlayPhaseUp)`.
///
/// O fundo é transparente: o jogo continua visível por trás do banner.
class PhaseUpBanner extends StatefulWidget {
  final QuizCrashGame game;
  final int phase;

  const PhaseUpBanner({super.key, required this.game, required this.phase});

  @override
  State<PhaseUpBanner> createState() => _PhaseUpBannerState();
}

class _PhaseUpBannerState extends State<PhaseUpBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.phaseUpBannerMs),
    );
    // Scale: 0.5 → 1.0 com elasticOut (efeito saltitante na entrada).
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    // Opacity: 1.0 → 0.0 nos últimos 30% do tempo (fade-out final).
    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeIn),
      ),
    );
    _controller.forward();

    // Auto-descarta o overlay quando a animação termina.
    _dismissTimer = Timer(
      const Duration(milliseconds: MotionConstants.phaseUpBannerMs),
      () => widget.game.hideOverlay(QuizCrashGame.overlayPhaseUp),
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
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Opacity(
              opacity: _opacityAnimation.value,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: Text(
                  'FASE ${widget.phase}',
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: AppColors.gold,
                    letterSpacing: 4,
                    shadows: <Shadow>[
                      Shadow(
                        blurRadius: 16,
                        color: AppColors.gold,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
