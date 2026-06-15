# TASK-04.06: Criar PlayingState

- **Arquivo(s):** `lib/presentation/states/playing_state.dart`
- **Descrição:** `PlayingState implements IGameState`. Campos: `Player player`, `List<Question> questionPool`, `List<String> usedQuestionIds`. `enter(game)`: criar Player(), carregar pool, reset timer com config.phases[0].timeSeconds, carregar primeira pergunta. `update(dt, game)`: `cappedDt = dt.clamp(0, 1/30)`, timer tick, se expired → gameOver. `canTransitionTo(event)`: `[pause, gameOver]`.
- **Entrada:** TASK-02.15, TASK-04.01, TASK-04.02
- **Saída:** PlayingState com game loop draft (meteor/spawn/quiz integrados no Sprint 5)
- **Critério de Aceite:** enter nao crasha. update processa timer tick. Timer expirado emite gameOver.
- **Depende de:** TASK-02.15, TASK-04.01, TASK-04.02
- **Esforço:** G
