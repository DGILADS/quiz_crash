import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/domain/entities/meta_progress.dart';

/// Painel de resumo de progressão exibido nas telas de fim de partida.
///
/// Mostra, de forma compacta: XP ganho, nível atual com barra de progresso,
/// progresso da missão diária e conquistas desbloqueadas nesta partida.
/// Recebe um [MetaSummary] já calculado pelo `IMetaProgressService`.
class MetaSummaryPanel extends StatelessWidget {
  final MetaSummary summary;

  const MetaSummaryPanel({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final level = summary.level;
    final mission = summary.mission;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // XP ganho.
          Text(
            '+${summary.xpGained} XP',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Orbitron',
              color: AppColors.gold,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Nível + barra de progresso.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'NÍVEL ${level.level}',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (summary.leveledUp)
                const Text(
                  'SUBIU DE NÍVEL!',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    color: AppColors.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                )
              else
                Text(
                  '${level.xpIntoLevel}/${level.xpForNext}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          _ProgressBar(value: level.progress, color: AppColors.accent),

          const SizedBox(height: AppSpacing.md),

          // Missão diária.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  mission.description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                mission.missionLabel(summary.missionJustCompleted),
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: mission.isComplete
                      ? AppColors.correct
                      : AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _ProgressBar(
            value: mission.target <= 0
                ? 1.0
                : (mission.progress / mission.target).clamp(0.0, 1.0),
            color: mission.isComplete ? AppColors.correct : AppColors.gold,
          ),

          // Conquistas novas.
          if (summary.newAchievements.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Text(
              'CONQUISTAS',
              style: TextStyle(
                fontFamily: 'Orbitron',
                color: AppColors.textMuted,
                fontSize: 11,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: summary.newAchievements.map((a) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(a.icon, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 6),
                      Text(
                        a.title,
                        style: const TextStyle(
                          fontFamily: 'Orbitron',
                          color: AppColors.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Rótulo da missão: "CONCLUÍDA!" se completada agora, senão progresso n/m.
extension on DailyMissionState {
  String missionLabel(bool justCompleted) {
    if (justCompleted) return 'CONCLUÍDA! +150 XP';
    if (isComplete) return 'CONCLUÍDA';
    return '$progress/$target';
  }
}

/// Barra de progresso arredondada simples.
class _ProgressBar extends StatelessWidget {
  final double value;
  final Color color;

  const _ProgressBar({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 8,
        backgroundColor: AppColors.surface,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}
