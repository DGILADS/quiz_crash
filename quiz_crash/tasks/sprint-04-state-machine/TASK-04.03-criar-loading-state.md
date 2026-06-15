# TASK-04.03: Criar LoadingState

- **Arquivo(s):** `lib/presentation/states/loading_state.dart`
- **Descrição:** `LoadingState implements IGameState`. `enter(game)`: chamar `GameContextFactory.create(locale)` em Future. Sucesso → `game.context = context`, `game.eventBus.emit(GameEvent.loaded)`. Erro → `game.eventBus.emit(GameEvent.error)`, armazenar excecao. `canTransitionTo(event)`: `[loaded, error]`. `update(dt, game)`: processa eventos do bus.
- **Entrada:** TASK-03.06, TASK-04.01, TASK-04.02
- **Saída:** Estado de loading funcional
- **Critério de Aceite:** LoadingState carrega JSON e emite loaded em < 1s. Se JSON nao existe, emite error.
- **Depende de:** TASK-03.06, TASK-04.01, TASK-04.02
- **Esforço:** M
