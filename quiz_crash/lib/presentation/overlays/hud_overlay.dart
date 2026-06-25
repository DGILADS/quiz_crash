import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/contracts/i_powerup_service.dart'
    show IPowerUpService;
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/enums/power_up_type.dart';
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

  /// Multiplicador efetivo de pontuação (streak × fase), calculado pelo
  /// [IScoreService] real e pela [PhaseConfig] atual. Exibido pelo
  /// [StreakIndicator] para refletir fielmente a pontuação aplicada.
  final double multiplier;

  /// Callback disparado quando o jogador toca no botão de pausar.
  final VoidCallback? onPause;

  /// Se o áudio está silenciado — controla o ícone do botão de mute.
  final bool isMuted;

  /// Callback disparado ao tocar no botão de mute (alterna o áudio).
  final VoidCallback? onToggleMute;

  /// Serviço de power-ups — fonte do inventário e dos efeitos ativos exibidos
  /// na barra de power-ups. Se `null`, a barra não é renderizada.
  final IPowerUpService? powerups;

  /// Callback ao tocar num power-up disponível (ativa o efeito).
  final void Function(PowerUpType)? onActivatePowerup;

  const HudOverlay({
    super.key,
    required this.player,
    this.phaseErrors = 0,
    this.multiplier = 1.0,
    this.onPause,
    this.isMuted = false,
    this.onToggleMute,
    this.powerups,
    this.onActivatePowerup,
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
                    multiplier: widget.multiplier,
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
                    icon: Icon(
                      widget.isMuted ? Icons.volume_off : Icons.volume_up,
                      color: AppColors.textSecondary,
                      size: 24,
                    ),
                    onPressed: widget.onToggleMute,
                    tooltip: widget.isMuted ? 'Ativar som' : 'Silenciar',
                    splashRadius: 22,
                  ),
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
            if (widget.powerups != null)
              _PowerUpBar(
                powerups: widget.powerups!,
                onActivate: widget.onActivatePowerup,
              ),
          ],
        ),
      ),
    );
  }
}

/// Barra de power-ups da HUD.
///
/// Mostra um chip por [PowerUpType] que esteja no inventário (count > 0) ou
/// com efeito ativo. Tocar num chip disponível ativa o efeito via
/// [onActivate]. Chips de efeitos ativos exibem um destaque + tempo/uso
/// restante; chips só de inventário exibem a quantidade.
class _PowerUpBar extends StatelessWidget {
  final IPowerUpService powerups;
  final void Function(PowerUpType)? onActivate;

  const _PowerUpBar({required this.powerups, this.onActivate});

  bool _isActive(PowerUpType type) => switch (type) {
        PowerUpType.shield => powerups.shieldActive,
        PowerUpType.slowMo => powerups.slowMoRemaining > 0,
        PowerUpType.doublePoints => powerups.doublePointsRemaining > 0,
      };

  /// Texto do badge: tempo/uso restante se ativo, senão a quantidade.
  String _badge(PowerUpType type, int count) => switch (type) {
        PowerUpType.shield => powerups.shieldActive ? 'ON' : '$count',
        PowerUpType.slowMo => powerups.slowMoRemaining > 0
            ? '${powerups.slowMoRemaining.ceil()}s'
            : '$count',
        PowerUpType.doublePoints => powerups.doublePointsRemaining > 0
            ? '${powerups.doublePointsRemaining}×'
            : '$count',
      };

  @override
  Widget build(BuildContext context) {
    final visible = PowerUpType.values
        .where((t) => powerups.countOf(t) > 0 || _isActive(t))
        .toList();
    if (visible.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: visible.map((type) {
          final count = powerups.countOf(type);
          final active = _isActive(type);
          final canActivate = count > 0;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: canActivate ? () => onActivate?.call(type) : null,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.accent.withValues(alpha: 0.22)
                      : AppColors.surfaceDeep.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: active
                        ? AppColors.accent
                        : AppColors.textMuted.withValues(alpha: 0.4),
                    width: active ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/${type.asset}',
                      width: 22,
                      height: 22,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _badge(type, count),
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        color: active
                            ? AppColors.accent
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
