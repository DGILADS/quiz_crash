# TASK-03.04: Criar DifficultyServiceImpl

- **Arquivo(s):** `lib/data/services/difficulty_service_impl.dart`
- **Descrição:** `DifficultyServiceImpl implements IDifficultyService`. `currentPhase(player, config)`: varre phases, retorna a maior fase cujo minNetCorrect <= player.netCorrect. `shouldLevelUp(player, config)`: true se currentPhase > player.phase. `difficultyForPhase(phase)`: string "easy"|"easy_medium"|"medium"|"medium_hard"|"hard".
- **Entrada:** TASK-02.13, TASK-02.09
- **Saída:** Servico de progressao de dificuldade
- **Critério de Aceite:** Player netCorrect=0 → fase 1. netCorrect=3.5 → fase 2. netCorrect=2.5 → fase 1.
- **Depende de:** TASK-02.13, TASK-02.09
- **Esforço:** P
