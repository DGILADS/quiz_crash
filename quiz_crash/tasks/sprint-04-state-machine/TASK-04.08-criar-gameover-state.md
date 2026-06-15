# TASK-04.08: Criar GameOverState

- **Arquivo(s):** `lib/presentation/states/game_over_state.dart`
- **Descrição:** `GameOverState implements IGameState`. Campos: `Player finalPlayer`. `enter(game)`: armazenar o player final. `canTransitionTo(event)`: `[restart, quit]`.
- **Entrada:** TASK-04.01, TASK-04.02
- **Saída:** Estado de game over
- **Critério de Aceite:** `canTransitionTo(GameEvent.pause) == false`
- **Depende de:** TASK-04.01, TASK-04.02
- **Esforço:** P
