# TASK-04.07: Criar PausedState

- **Arquivo(s):** `lib/presentation/states/paused_state.dart`
- **Descrição:** `PausedState implements IGameState`. `enter(game)`: `game.context.timerService.pause()`. `exit(game)`: `game.context.timerService.resume()`. `canTransitionTo(event)`: `[resume, gameOver, quit]`.
- **Entrada:** TASK-04.01, TASK-04.02
- **Saída:** Estado de pausa que congela o timer
- **Critério de Aceite:** Entrar em PausedState → timer parado. Sair → timer continua de onde parou.
- **Depende de:** TASK-04.01, TASK-04.02
- **Esforço:** P
