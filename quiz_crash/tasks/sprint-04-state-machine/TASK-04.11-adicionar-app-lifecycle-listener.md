# TASK-04.11: Adicionar AppLifecycleListener

- **Arquivo(s):** `lib/presentation/game/quiz_crash_game.dart` (editar)
- **Descrição:** No `onLoad`, registrar `AppLifecycleListener`: `onHide/onInactive`: se PlayingState, `emit(GameEvent.pause)`. `onShow/onResume`: se PausedState, `emit(GameEvent.resume)`. `onDetach`: `emit(GameEvent.quit)`.
- **Entrada:** TASK-04.10
- **Saída:** Pausa automatica ao minimizar o app
- **Critério de Aceite:** Jogando → minimizar app → PausedState. Voltar → PlayingState continua.
- **Depende de:** TASK-04.10
- **Esforço:** P
