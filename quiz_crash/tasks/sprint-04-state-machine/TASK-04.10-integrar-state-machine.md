# TASK-04.10: Integrar State Machine no QuizCrashGame

- **Arquivo(s):** `lib/presentation/game/quiz_crash_game.dart` (editar)
- **Descrição:** Adicionar campos: `eventBus`, `GameContext? context`, `GameState? _currentState`, `InputHandler inputHandler`. `onLoad()`: criar eventBus, inputHandler, `_changeState(LoadingState(...))`. `update(dt)`: super.update, `_currentState?.update(dt, this)`, `eventBus.drain().forEach(_processEvent)`. `_processEvent(event)`: verificar canTransitionTo, mapear evento → novo estado. `_changeState(newState)`: exit → set → enter.
- **Entrada:** TASK-04.03 a TASK-04.09, TASK-01.04
- **Saída:** QuizCrashGame com State Machine completa
- **Critério de Aceite:** App inicia → LoadingState → MenuState. Tentar Menu→GameOver → log warning.
- **Depende de:** TASK-04.03, TASK-04.04, TASK-04.05, TASK-04.06, TASK-04.07, TASK-04.08, TASK-04.09
- **Esforço:** G
