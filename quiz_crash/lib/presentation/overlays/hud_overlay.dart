import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/presentation/widgets/streak_indicator.dart'
    show StreakIndicator;

/// Overlay da HUD (Heads-Up Display).
///
/// Sempre visível durante [PlayingState]. Mostra o placar atual, streak,
/// fase e vidas (corações). Os dados vêm de [Player], recebidos como props
/// pelo [QuizCrashGame.currentPlayer].
///
/// Layout (top → bottom):
///   - **Linha 1 (HUD principal):** [StreakIndicator] + indicador de
///     fase "FASE N" + placar tabular + botão de pausa.
///   - **Linha 2 (vidas):** 5 corações; cada erro remove 1 coração.
class HudOverlay extends StatefulWidget {
  /// Estado atual do jogador — placar, streak e demais atributos.
  final Player player;

  /// Erros cometidos na fase atual (0-5). Cada erro remove 1 coração.
  final int phaseErrors;

  /// Callback disparado quando o jogador toca no botão de pausar.
  final VoidCallback? onPause;

  const HudOverlay({
    super.key,
    required this.player,
    this.phaseErrors = 0,
    this.onPause,
  });

  @override
  State<HudOverlay> createState() => _HudOverlayState();
}

class _HudOverlayState extends State<HudOverlay>
    with SingleTickerProviderStateMixin {
  int _displayedScore = 0;
  late final AnimationController _scoreController;
  late Animation<double> _scoreAnimation;
  CurvedAnimation? _previousCurve;

  @override
  void initState() {
    super.initState();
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
      _previousCurve?.dispose();
      final curve = CurvedAnimation(
        parent: _scoreController,
        curve: MotionConstants.emphasisCurve,
      );
      _previousCurve = curve;
      _scoreAnimation = curve.drive(
        Tween<double>(begin: oldScore.toDouble(), end: newScore.toDouble()),
      );
      _scoreController.forward(from: 0.0);
    }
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

  Color _phaseColor(int phase) {
    if (phase >= 4) return AppColors.timerDanger;
    if (phase >= 2) return AppColors.timerWarning;
    return AppColors.textMuted;
  }

  double _sidePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 600) return AppSpacing.xl;
    return AppSpacing.lg;
  }

  @override
  Widget build(BuildContext context) {
    final livesRemaining = (5 - widget.phaseErrors).clamp(0, 5);

    return SafeArea(
      top: true,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: _sidePadding(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StreakIndicator(
                    streak: widget.player.streak,
                    multiplier: _computeMultiplier(widget.player.streak),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Text(
                    'FASE ${widget.player.phase + 1}',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      color: _phaseColor(widget.player.phase),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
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
                  const SizedBox(width: AppSpacing.sm),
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
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            // Corações de vida: 5 no total, 1 removido por erro.
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (i) {
                  final alive = i < livesRemaining;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Opacity(
                      opacity: alive ? 1.0 : 0.18,
                      child: Image.asset(
                        'assets/images/ui_heart.png',
                        width: 26,
                        height: 26,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _computeMultiplier(int streak) {
    const maxStreak = 5;
    const maxMultiplier = 3.0;
    final effective = streak < maxStreak ? streak : maxStreak;
    return 1.0 + (effective / maxStreak) * (maxMultiplier - 1.0);
  }
}
