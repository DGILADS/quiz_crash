# TASK-02.09: Criar entity — GameConfig

- **Arquivo(s):** `lib/domain/entities/game_config.dart`
- **Descrição:** @freezed: `ScreenConfig screen` (width, height), `List<PhaseConfig> phases`, `ScoreConfig score` (basePoints, streakBonus, maxStreak, maxMultiplier), `PenaltyConfig penalty` (wrongAnswerTimeLoss, wrongAnswerNetLoss), `DebounceConfig debounce` (answerTapMs, pauseButtonMs). `PhaseConfig`: number, timeSeconds, meteorSpeed, scoreMultiplier, minNetCorrect, difficulty. Método `validate()`: phases[0].minNetCorrect == 0 e sao monotonicas.
- **Entrada:** TASK-00.04, TASK-02.03
- **Saída:** GameConfig com fromJson e validate
- **Critério de Aceite:** Config valido passa validate(). Config com fases nao-monotonicas lanca AssertionError.
- **Depende de:** TASK-00.04, TASK-02.03
- **Esforço:** M
