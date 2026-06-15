# TASK-06.01: Configurar sistema de overlays no QuizCrashGame

- **Arquivo(s):** `lib/presentation/game/quiz_crash_game.dart` (editar)
- **Descrição:** Definir overlay IDs: `hud`, `question`, `pause`, `feedback`, `menu`, `gameOver`. Metodos helper `showOverlay(String id)` e `hideOverlay(String id)` encapsulando `game.overlays.add/remove`.
- **Entrada:** TASK-04.10
- **Saída:** Sistema de overlays integrado ao Flame Game
- **Critério de Aceite:** `game.overlays.add('hud')` nao crasha
- **Depende de:** TASK-04.10
- **Esforço:** P
