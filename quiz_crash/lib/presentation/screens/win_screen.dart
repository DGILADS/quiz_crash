import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/button_styles.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/entities/quiz_result.dart' show QuizResult;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/widgets/meta_summary_panel.dart'
    show MetaSummaryPanel;

/// Tela de vitória com resumo da partida.
///
/// Exibe o score final, estatísticas (acertos, erros, melhor streak,
/// precisão), tier de desempenho (S/A/B/C/D) e um indicador de jogo completo.
///
/// Ações disponíveis:
///   - "Jogar Novamente" → emite [GameEvent.startPlay]
///   - "Menu" → emite [GameEvent.quit]
class WinScreen extends StatefulWidget {
  final QuizCrashGame game;

  const WinScreen({super.key, required this.game});

  @override
  State<WinScreen> createState() => _WinScreenState();
}

class _WinScreenState extends State<WinScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  late final Animation<double> _titleAnim;
  late final Animation<double> _tierAnim;
  late final Animation<double> _scoreAnim;
  late final Animation<double> _statChipsAnim;
  late final Animation<double> _completionAnim;
  late final Animation<double> _accuracyChipAnim;
  late final Animation<double> _buttonsAnim;
  late final Animation<double> _scoreCountUp;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );

    _titleAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 300 / 1700, curve: MotionConstants.appearCurve),
    );
    _tierAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(300 / 1700, 700 / 1700,
          curve: MotionConstants.appearCurve),
    );
    _scoreAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(300 / 1700, 700 / 1700,
          curve: MotionConstants.appearCurve),
    );
    _statChipsAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(700 / 1700, 1100 / 1700,
          curve: MotionConstants.appearCurve),
    );
    _completionAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(1100 / 1700, 1400 / 1700,
          curve: MotionConstants.appearCurve),
    );
    _accuracyChipAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(1100 / 1700, 1400 / 1700,
          curve: MotionConstants.appearCurve),
    );
    _buttonsAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(1400 / 1700, 1.0,
          curve: MotionConstants.appearCurve),
    );
    _scoreCountUp = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(300 / 1700, 1300 / 1700,
            curve: MotionConstants.emphasisCurve),
      ),
    );

    _entrance.forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.game.gameWinPlayer ?? const Player();
    final totalAnswered = player.correctAnswers + player.wrongAnswers;
    final accuracy = totalAnswered > 0
        ? (player.correctAnswers / totalAnswered) * 100
        : 0.0;
    final tier = _tierFor(accuracy);
    // Melhor streak calculado do histórico.
    final bestStreak = _computeBestStreak(player.history);
    // Todas as 5 fases completadas — sempre mostrar "Completo!".
    final totalPhases = widget.game.context?.config.phases.length ?? 5;
    final finalScore = player.score.toDouble();

    return Container(
      // Fundo verde semi-transparente — tom de vitória.
      color: AppColors.primary.withValues(alpha: 0.85),
      child: SafeArea(
        child: Column(
          children: [
            // Máscara escura sobre as estatísticas — rolável para acomodar o
            // painel de progressão sem estourar a tela em telas baixas.
            Flexible(
              child: SingleChildScrollView(
                child: Container(
              color: AppColors.surfaceDeep.withValues(alpha: 0.6),
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: AppSpacing.xl,
                bottom: AppSpacing.xl,
              ),
              child: Column(
                children: [
                  // Título "VOCÊ VENCEU!" em Orbitron.
                  FadeTransition(
                    opacity: _titleAnim,
                    child: const Text(
                      'VOCÊ VENCEU!',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        color: AppColors.textPrimary,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Tier badge.
                  FadeTransition(
                    opacity: _tierAnim,
                    child: _WinTierBadge(tier: tier),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Score final com count-up.
                  FadeTransition(
                    opacity: _scoreAnim,
                    child: AnimatedBuilder(
                      animation: _scoreCountUp,
                      builder: (context, _) {
                        final value = (finalScore * _scoreCountUp.value).round();
                        return Text(
                          '$value',
                          style: const TextStyle(
                            fontFamily: 'Orbitron',
                            color: AppColors.gold,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Stat chips.
                  FadeTransition(
                    opacity: _statChipsAnim,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _WinStatChip(
                          label: 'Acertos',
                          value: '${player.correctAnswers}',
                          color: AppColors.correct,
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        _WinStatChip(
                          label: 'Erros',
                          value: '${player.wrongAnswers}',
                          color: AppColors.wrong,
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        _WinStatChip(
                          label: 'Streak',
                          value: '$bestStreak',
                          color: AppColors.streakBase,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Jogo completo — todas as fases finalizadas.
                  FadeTransition(
                    opacity: _completionAnim,
                    child: Text(
                      'Fase $totalPhases / $totalPhases — Completo!',
                      style: const TextStyle(
                        fontFamily: 'Orbitron',
                        color: AppColors.gold,
                        fontSize: 16,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  // Precisão.
                  FadeTransition(
                    opacity: _accuracyChipAnim,
                    child: _WinStatChip(
                      label: 'Precisão',
                      value: '${accuracy.toStringAsFixed(0)}%',
                      color: _accuracyColor(accuracy),
                    ),
                  ),
                  if (widget.game.lastMetaSummary != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl),
                      child: MetaSummaryPanel(
                        summary: widget.game.lastMetaSummary!,
                      ),
                    ),
                  ],
                ],
              ),
                ),
              ),
            ),
            // Botões.
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FadeTransition(
                  opacity: _buttonsAnim,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.lg,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () =>
                                widget.game.eventBus.emit(GameEvent.startPlay),
                            style: AppButtonStyles.large,
                            child: const Text('Jogar Novamente'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () =>
                                widget.game.eventBus.emit(GameEvent.quit),
                            style: AppButtonStyles.secondary,
                            child: const Text('Menu'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _tierFor(double accuracy) {
    if (accuracy >= 90) return 'S';
    if (accuracy >= 70) return 'A';
    if (accuracy >= 50) return 'B';
    if (accuracy >= 30) return 'C';
    return 'D';
  }

  Color _accuracyColor(double accuracy) {
    if (accuracy >= 70) return AppColors.correct;
    if (accuracy >= 40) return AppColors.timerWarning;
    return AppColors.wrong;
  }

  int _computeBestStreak(List<QuizResult> history) {
    int best = 0;
    int current = 0;
    for (final r in history) {
      if (r.isCorrect) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0;
      }
    }
    return best;
  }
}

/// Badge de tier de desempenho para a tela de vitória.
class _WinTierBadge extends StatelessWidget {
  final String tier;

  const _WinTierBadge({required this.tier});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.15),
        border: Border.all(color: AppColors.gold, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        tier,
        style: const TextStyle(
          fontFamily: 'Orbitron',
          color: AppColors.gold,
          fontSize: 48,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Chip de estatística para a tela de vitória.
class _WinStatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _WinStatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Orbitron',
            color: color,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: color.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
