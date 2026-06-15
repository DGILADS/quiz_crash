# TASK-02.12: Criar contrato — IScoreService

- **Arquivo(s):** `lib/domain/contracts/i_score_service.dart`
- **Descrição:** Classe abstrata: `int calculatePoints(int basePoints, double remainingRatio, int streak, double multiplier)`, `double calculateMultiplier(int streak, int maxStreak, double maxMultiplier)`, `void applyCorrect(Player player, QuizResult result, GameConfig config)`, `void applyWrong(Player player, QuizResult result, GameConfig config)`.
- **Entrada:** TASK-02.08, TASK-02.09
- **Saída:** Interface contratual do score
- **Critério de Aceite:** Compila
- **Depende de:** TASK-02.08, TASK-02.09
- **Esforço:** P
