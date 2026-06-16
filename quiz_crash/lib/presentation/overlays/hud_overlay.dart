import 'package:flutter/material.dart';

import 'package:quiz_crash/domain/contracts/i_timer_service.dart' show ITimerService;
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/presentation/widgets/streak_indicator.dart'
    show StreakIndicator;
import 'package:quiz_crash/presentation/widgets/timer_bar.dart' show TimerBar;

/// Heads-up display overlay shown during gameplay.
///
/// Layout:
///   - **Top left:** [StreakIndicator] (streak count + multiplier).
///   - **Top center:** [TimerBar] (count-down timer).
///   - **Top right:** Score display (white 24 px text).
class HudOverlay extends StatelessWidget {
  final Player player;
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
          // Top row: streak | spacer | score
          Row(
            children: [
              StreakIndicator(
                streak: player.streak,
                multiplier: _computeMultiplier(player.streak),
              ),
              const Spacer(),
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
          // Timer bar — centered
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

  /// Computes the approximate score multiplier from the streak.
  ///
  /// Uses the same formula as [ScoreServiceImpl.calculateMultiplier].
  /// Defaults: maxStreak = 5, maxMultiplier = 2.0.
  double _computeMultiplier(int streak) {
    const maxStreak = 5;
    const maxMultiplier = 2.0;
    final effective = streak < maxStreak ? streak : maxStreak;
    return 1.0 + (effective / maxStreak) * (maxMultiplier - 1.0);
  }
}
