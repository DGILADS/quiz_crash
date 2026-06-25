import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/motion_constants.dart';

/// Indicador de sequência de acertos consecutivos (streak) e
/// multiplicador de pontuação.
///
/// Regras visuais:
///   - `streak == 0` → completamente invisível ([SizedBox.shrink]).
///   - `streak >= 1` → exibe "\u{1F525} x{streak}" em laranja.
///   - `multiplier > 1` → exibe adicionalmente "{multiplier}x" em dourado.
///   - Uma animação de escala (elasticOut) é disparada sempre que o
///     streak incrementa, dando feedback visual ao jogador.
///
/// O streak é resetado para 0 quando o jogador erra uma resposta. O cap
/// visual é definido pela lógica de [ScoreService] — este widget apenas
/// renderiza o valor recebido.
///
/// Usado por [HudOverlay] na barra superior durante o jogo.
class StreakIndicator extends StatefulWidget {
  final int streak;
  final double multiplier;

  const StreakIndicator({
    super.key,
    required this.streak,
    required this.multiplier,
  });

  @override
  State<StreakIndicator> createState() => _StreakIndicatorState();
}

class _StreakIndicatorState extends State<StreakIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;
  int _lastStreak = 0;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.streakScaleMs),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
          parent: _scaleController, curve: MotionConstants.elasticCurve),
    );
  }

  @override
  void didUpdateWidget(StreakIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.streak > _lastStreak && widget.streak > 0) {
      _scaleController.forward(from: 0);
    }
    _lastStreak = widget.streak;
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  /// Escalada de cor do indicador de streak em função do nível de combo.
  ///
  /// Tiers (3 níveis, usando os tokens existentes do design system):
  ///   - streak 0-2 → [AppColors.streakBase]  (orange)   — pegou o ritmo.
  ///   - streak 3-4 → [AppColors.streakHot]   (deepOrange) — esquentando.
  ///   - streak 5+  → [AppColors.streakMax]   (red)       — pegando fogo.
  ///
  /// O glow é aplicado separadamente por [_streakShadows] para que a
  /// aura acompanhe a cor do tier ativo.
  Color _streakColor(int streak) {
    if (streak >= 5) return AppColors.streakMax;
    if (streak >= 3) return AppColors.streakHot;
    return AppColors.streakBase;
  }

  /// Aura (shadow) ao redor do número de streak em combos altos.
  ///
  /// - streak < 3  → sem aura (texto plano).
  /// - streak 3-4  → glow suave (blurRadius 8) na cor do tier.
  /// - streak >= 5 → glow intenso (blurRadius 12) na cor do tier.
  ///
  /// A cor do shadow sempre reflete o tier atual para que a sensação
  /// de calor cresça progressivamente com o combo.
  List<Shadow>? _streakShadows(int streak) {
    if (streak < 3) return null;
    final color = _streakColor(streak).withValues(alpha: 0.6);
    final blur = streak >= 5 ? 12.0 : 8.0;
    return [Shadow(color: color, blurRadius: blur)];
  }

  /// Renderiza o indicador de streak: invisível se streak < 1,
  /// caso contrário mostra ícone de fogo + contagem + multiplicador.
  ///
  /// Quando a animação de escala está ativa, envolve o conteúdo em
  /// [ListenableBuilder] + [Transform.scale] para aplicar a animação.
  @override
  Widget build(BuildContext context) {
    // Streak 0 = invisível (sem acertos consecutivos).
    if (widget.streak < 1) {
      return const SizedBox.shrink();
    }

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '\u{1F525} x${widget.streak}',
          style: TextStyle(
            fontFamily: 'Orbitron',
            color: _streakColor(widget.streak),
            fontSize: 20,
            fontWeight: FontWeight.bold,
            shadows: _streakShadows(widget.streak),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        // Medidor de combo: 5 segmentos que acendem conforme o streak,
        // na cor do tier ativo. Reforça o objetivo de "encher o combo".
        _ComboMeter(
          streak: widget.streak,
          color: _streakColor(widget.streak),
        ),
        if (widget.multiplier > 1) ...[
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${widget.multiplier.toStringAsFixed(1)}x',
            style: const TextStyle(
              fontFamily: 'Orbitron',
              color: AppColors.gold,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );

    return ListenableBuilder(
      listenable: _scaleController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: content,
    );
  }
}

/// Medidor de combo: 5 segmentos horizontais que acendem conforme o streak
/// (0–5) na cor do tier ativo. Segmentos apagados ficam discretos.
class _ComboMeter extends StatelessWidget {
  static const int _segments = 5;

  final int streak;
  final Color color;

  const _ComboMeter({required this.streak, required this.color});

  @override
  Widget build(BuildContext context) {
    final lit = streak.clamp(0, _segments);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_segments, (i) {
        final on = i < lit;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1.5),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: on ? color : color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(2),
              boxShadow: on
                  ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 4)]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}
