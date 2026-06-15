# TASK-02.15: Criar core/game_context.dart (contratos)

- **Arquivo(s):** `lib/core/game_context.dart`
- **Descrição:** Criar `GameContext` com campos de interface: `final IQuizRepository quizRepository`, `final ITimerService timerService`, `final IScoreService scoreService`, `final IDifficultyService difficultyService`, `final IAudioService audioService`, `final GameConfig config`, `final Locale locale`. Construtor posicional (todos obrigatorios).
- **Entrada:** TASK-02.10 a TASK-02.14, TASK-02.09
- **Saída:** GameContext que aceita qualquer implementacao dos contratos
- **Critério de Aceite:** `GameContext(repo, timer, score, diff, audio, config, locale)` compila
- **Depende de:** TASK-02.10, TASK-02.11, TASK-02.12, TASK-02.13, TASK-02.14, TASK-02.09
- **Esforço:** P
