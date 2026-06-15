# TASK-07.07: Integrar audio nos eventos do jogo

- **Arquivo(s):** `lib/presentation/states/playing_state.dart` (editar), `lib/presentation/states/game_over_state.dart` (editar)
- **Descrição:** Acerto → `audioService.playCorrect()`. Erro → `playWrong()`. GameOver → `playGameOver()` + `playExplosion()`. PhaseUp → `playPhaseUp()`. Timer warning (< 5s) → `playTick()` a cada 1s.
- **Entrada:** TASK-07.06, TASK-05.03, TASK-05.05
- **Saída:** Feedback sonoro em todos os eventos criticos
- **Critério de Aceite:** Ao jogar, sons tocam nos momentos corretos
- **Depende de:** TASK-07.06, TASK-05.03, TASK-05.05
- **Esforço:** P
