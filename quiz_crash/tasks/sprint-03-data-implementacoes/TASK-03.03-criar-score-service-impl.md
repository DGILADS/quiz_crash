# TASK-03.03: Criar ScoreServiceImpl

- **Arquivo(s):** `lib/data/services/score_service_impl.dart`
- **Descrição:** `ScoreServiceImpl implements IScoreService`. `calculatePoints(basePoints, remainingRatio, streak, multiplier)`: bonusVelocidade = (remainingRatio * 100).floor(), bonusStreak = min(streak, maxStreak) * streakBonus, return ((basePoints + bonusVelocidade + bonusStreak) * multiplier).floor(). `calculateMultiplier(streak, maxStreak, maxMultiplier)`: 1.0 + (effectiveStreak / maxStreak) * (maxMultiplier - 1.0). `applyCorrect/applyWrong`: atualiza Player.
- **Entrada:** TASK-02.12, TASK-02.09
- **Saída:** Servico de score com calculos completos
- **Critério de Aceite:** Streak 0, multiplier 1.0 → 100 pontos base. Streak 10, multiplier 5.0 → maximizado. Erro reseta streak.
- **Depende de:** TASK-02.12, TASK-02.09
- **Esforço:** M
