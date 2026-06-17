import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/contracts/i_timer_service.dart' show ITimerService;
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/presentation/widgets/streak_indicator.dart'
    show StreakIndicator;
import 'package:quiz_crash/presentation/widgets/timer_bar.dart' show TimerBar;

/// Overlay da HUD (Heads-Up Display).
///
/// Sempre visível durante [PlayingState]. Mostra o placar atual, streak,
/// tempo restante e fase. Os dados vêm de [Player] e [ITimerService],
/// recebidos como props pelo [QuizCrashGame.currentPlayer] e
/// [QuizCrashGame.context] (Riverpod/Provider).
///
/// Renderizado acima do FlameGame em uma Stack via [GameWidget.overlayBuilderMap].
///
/// Layout:
///   - **Topo esquerdo:** [StreakIndicator] (contagem de streak + multiplicador).
///   - **Topo centro:** [TimerBar] (barra de contagem regressiva).
///   - **Topo direito:** botão de pausa + placar (texto branco, 24 px).
///   - **Centro:** indicador de fase "FASE N" (escala de cor por intensidade).
class HudOverlay extends StatefulWidget {
  /// Estado atual do jogador — placar, streak e demais atributos.
  final Player player;

  /// Serviço de timer que fornece tempo restante e limite da fase.
  final ITimerService timerService;

  /// Callback disparado quando o jogador toca no botão de pausar.
  /// Quando `null`, o botão fica inativo.
  final VoidCallback? onPause;

  const HudOverlay({
    super.key,
    required this.player,
    required this.timerService,
    this.onPause,
  });

  @override
  State<HudOverlay> createState() => _HudOverlayState();
}

class _HudOverlayState extends State<HudOverlay>
    with SingleTickerProviderStateMixin {
  /// Score currently shown in the HUD. Driven by [_scoreAnimation].
  int _displayedScore = 0;

  /// Drives the score count-up animation.
  late final AnimationController _scoreController;

  /// Animated tween from previous score to current score.
  late Animation<double> _scoreAnimation;

  @override
  void initState() {
    super.initState();
    // Seed displayed score with the player's current score so the first
    // frame (and the very first `pumpWidget` in tests) renders the correct
    // value. The count-up animation is intentionally NOT triggered on the
    // first build — it fires on every score change in `didUpdateWidget`.
    _displayedScore = widget.player.score;
    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.scoreCountUpMs),
    );
    _scoreController.addListener(_onScoreTick);
  }

  @override
  void didUpdateWidget(covariant HudOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldScore = oldWidget.player.score;
    final newScore = widget.player.score;
    if (oldScore != newScore) {
      // Replace the tween and run the controller from 0 with the new range.
      // The tween carries the visible start value; resetting the controller
      // is what re-triggers the animation.
      _scoreAnimation = _buildScoreTween(oldScore, newScore);
      _scoreController.forward(from: 0.0);
    }
  }

  Animation<double> _buildScoreTween(int from, int to) {
    return CurvedAnimation(
      parent: _scoreController,
      curve: MotionConstants.emphasisCurve,
    ).drive(Tween<double>(begin: from.toDouble(), end: to.toDouble()));
  }

  void _onScoreTick() {
    setState(() {
      _displayedScore = _scoreAnimation.value.floor();
    });
  }

  @override
  void dispose() {
    _scoreController.removeListener(_onScoreTick);
    _scoreController.dispose();
    super.dispose();
  }

  /// Returns a color for the phase label that escalates with intensity.
  ///
  /// Phase 0–1: muted white. Phase 2–3: amber. Phase 4+: red.
  Color _phaseColor(int phase) {
    if (phase >= 4) return AppColors.timerDanger;
    if (phase >= 2) return AppColors.timerWarning;
    return AppColors.textMuted;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.sm,
        left: AppSpacing.md,
        right: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Linha superior: streak | espaçador | botão de pausa | placar
          Row(
            children: [
              StreakIndicator(
                streak: widget.player.streak,
                multiplier: _computeMultiplier(widget.player.streak),
              ),
              const Spacer(),
              // Botão de pausa — aciona inputHandler.onTapPause (debounce 500ms).
              IconButton(
                icon: const Icon(
                  Icons.pause,
                  color: AppColors.textSecondary,
                  size: 28,
                ),
                onPressed: widget.onPause,
                tooltip: 'Pausar',
                splashRadius: 24,
              ),
              const SizedBox(width: AppSpacing.sm),
              // Placar renderizado com fonte tabular para evitar oscilação de largura.
              Text(
                '$_displayedScore',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          // Indicador de fase — centralizado, com cor escalável por intensidade.
          Center(
            child: Text(
              'FASE ${widget.player.phase + 1}',
              style: TextStyle(
                fontFamily: 'Orbitron',
                color: _phaseColor(widget.player.phase),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          // Barra de timer — centralizada horizontalmente.
          Center(
            child: TimerBar(
              remainingSeconds: widget.timerService.remaining,
              totalSeconds: widget.timerService.limit,
            ),
          ),
        ],
      ),
    );
  }

  /// Calcula o multiplicador aproximado de pontuação a partir do streak.
  ///
  /// Usa a mesma fórmula de [ScoreServiceImpl.calculateMultiplier].
  /// Padrões: maxStreak = 5, maxMultiplier = 2.0.
  double _computeMultiplier(int streak) {
    const maxStreak = 5;
    const maxMultiplier = 2.0;
    final effective = streak < maxStreak ? streak : maxStreak;
    return 1.0 + (effective / maxStreak) * (maxMultiplier - 1.0);
  }
}
