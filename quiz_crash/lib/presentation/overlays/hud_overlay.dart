import 'package:flutter/material.dart';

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
///   - **Topo direito:** Placar (texto branco, 24 px).
class HudOverlay extends StatelessWidget {
  /// Estado atual do jogador — placar, streak e demais atributos.
  final Player player;

  /// Serviço de timer que fornece tempo restante e limite da fase.
  final ITimerService timerService;

  const HudOverlay({
    super.key,
    required this.player,
    required this.timerService,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 12, right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Linha superior: streak | espaçador | placar
          Row(
            children: [
              StreakIndicator(
                streak: player.streak,
                multiplier: _computeMultiplier(player.streak),
              ),
              const Spacer(),
              // Placar renderizado com fonte tabular para evitar oscilação de largura.
              Text(
                '${player.score}',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Barra de timer — centralizada horizontalmente.
          Center(
            child: TimerBar(
              remainingSeconds: timerService.remaining,
              totalSeconds: timerService.limit,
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
