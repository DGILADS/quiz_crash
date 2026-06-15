# TASK-04.05: Criar MenuState

- **Arquivo(s):** `lib/presentation/states/menu_state.dart`
- **Descrição:** `MenuState implements IGameState`. `enter(game)`: log "Menu entered". `canTransitionTo(event)`: `[start, quit]`. Nenhuma logica de render aqui — sera feita por overlay (Sprint 7).
- **Entrada:** TASK-04.01, TASK-04.02
- **Saída:** Estado de menu vazio (preparado para overlay)
- **Critério de Aceite:** `menuState.canTransitionTo(GameEvent.gameOver) == false`
- **Depende de:** TASK-04.01, TASK-04.02
- **Esforço:** P
