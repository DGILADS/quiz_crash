import 'dart:async' show Timer;

import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart' show AppColors;
import 'package:quiz_crash/core/motion_constants.dart' show MotionConstants;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Overlay de contagem regressiva "3, 2, 1, GO!" exibido brevemente quando
/// o jogador retoma uma partida pausada, dando-lhe um momento para
/// reorientar antes do jogo continuar.
///
/// Comportamento:
///   - [PausedState.exit] chama `showOverlay(overlayResumeCountdown)` ao
///     retomar; o overlay aparece sobre o jogo (que já está em
///     [PlayingState]).
///   - Auto-descarta via [Timer] chamando
///     `hideOverlay(overlayResumeCountdown)` ao fim dos 4 estágios.
///
/// Estágios (4 × [MotionConstants.resumeCountdownMs] = 1200 ms total):
///   - 0 (0.0–0.25): "3" em [AppColors.timerDanger] (vermelho).
///   - 1 (0.25–0.50): "2" em [AppColors.timerWarning] (âmbar).
///   - 2 (0.50–0.75): "1" em [AppColors.timerSafe] (azul).
///   - 3 (0.75–1.0):  "GO!" em [AppColors.correct] (verde).
///
/// Cada estágio anima scale-in rápido (1.2 → 1.0) e fade-out no terço
/// final do estágio, criando uma sucessão clara de "punches" arcade.
/// O fundo é semi-transparente para manter o jogo visível por baixo.
class ResumeCountdownOverlay extends StatefulWidget {
  /// Referência ao jogo para auto-descartar o overlay ao fim da animação.
  final QuizCrashGame game;

  const ResumeCountdownOverlay({super.key, required this.game});

  @override
  State<ResumeCountdownOverlay> createState() => _ResumeCountdownOverlayState();
}

class _ResumeCountdownOverlayState extends State<ResumeCountdownOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _dismissTimer;

  /// Duração total da sequência (4 estágios × 300 ms).
  static const int _totalMs = MotionConstants.resumeCountdownMs * 4;

  /// Rótulos e cores por estágio, indexados por `stage` (0..3).
  static const List<({String label, Color color})> _stages =
      <({String label, Color color})>[
    (label: '3', color: AppColors.timerDanger),
    (label: '2', color: AppColors.timerWarning),
    (label: '1', color: AppColors.timerSafe),
    (label: 'GO!', color: AppColors.correct),
  ];

  @override
  void initState() {
    super.initState();
    // Controlador único dirige a sequência inteira (4 estágios × 300 ms).
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _totalMs),
    )..forward();

    // Auto-descarta o overlay ao fim da sequência completa.
    _dismissTimer = Timer(
      const Duration(milliseconds: _totalMs),
      () => widget.game.hideOverlay(QuizCrashGame.overlayResumeCountdown),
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
      // Backdrop semitransparente — jogo continua visível por baixo.
      child: Container(
        color: AppColors.surfaceWithOpacity(0.6),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              // Mapeia o progresso global (0..1) em estágio + progresso local.
              final t = _controller.value.clamp(0.0, 1.0);
              final globalStage = (t * _stages.length).floor();
              final stage = globalStage.clamp(0, _stages.length - 1);
              // Progresso local dentro do estágio atual (0..1).
              final localT = (t * _stages.length) - globalStage;

              // Scale-in rápido: 1.2 → 1.0 nos primeiros 30% do estágio.
              final scaleT = (localT / 0.3).clamp(0.0, 1.0);
              final scale = 1.2 - 0.2 * scaleT;
              // Fade-out apenas no terço final do estágio.
              final fadeT = ((localT - 0.7) / 0.3).clamp(0.0, 1.0);
              final opacity = 1.0 - fadeT;

              final stageData = _stages[stage];

              return Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale,
                  child: Text(
                    stageData.label,
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 80,
                      fontWeight: FontWeight.bold,
                      color: stageData.color,
                      letterSpacing: 4,
                      shadows: <Shadow>[
                        Shadow(
                          blurRadius: 24,
                          color: stageData.color,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
