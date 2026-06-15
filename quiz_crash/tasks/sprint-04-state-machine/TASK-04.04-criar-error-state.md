# TASK-04.04: Criar ErrorState

- **Arquivo(s):** `lib/presentation/states/error_state.dart`
- **Descrição:** `ErrorState implements IGameState`. Campos: `String message`. `enter(game)`: exibir mensagem de erro via overlay (por enquanto log). `canTransitionTo(event)`: `[loaded]` (tentar novamente), `[quit]`.
- **Entrada:** TASK-04.01, TASK-04.02
- **Saída:** Estado de erro com retry
- **Critério de Aceite:** Se LoadingState der erro, transita para ErrorState. ErrorState mostra mensagem.
- **Depende de:** TASK-04.01, TASK-04.02, TASK-04.03
- **Esforço:** M
