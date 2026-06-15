# TASK-07.05: Integrar MenuScreen e GameOverScreen nos estados

- **Arquivo(s):** `lib/presentation/states/menu_state.dart` (editar), `lib/presentation/states/game_over_state.dart` (editar)
- **Descrição:** MenuState.enter(game): `overlays.add('menu')`. MenuState.exit: `overlays.remove('menu')`. GameOverState.enter: `overlays.add('gameOver')`. GameOverState.exit: `overlays.remove('gameOver')`.
- **Entrada:** TASK-07.01, TASK-07.04, TASK-04.05, TASK-04.08
- **Saída:** Overlays integrados nos estados corretos
- **Critério de Aceite:** MenuState → menu overlay visivel. GameOverState → game over visivel.
- **Depende de:** TASK-07.01, TASK-07.04, TASK-04.05, TASK-04.08
- **Esforço:** P
