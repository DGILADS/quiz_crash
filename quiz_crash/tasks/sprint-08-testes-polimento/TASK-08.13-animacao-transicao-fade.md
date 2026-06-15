# TASK-08.13: Animacao de transicao (fade) entre estados

- **Arquivo(s):** lib/presentation/states/*.dart (editar), quiz_crash_game.dart (editar)
- **Descrição:** Ao mudar de estado, fade out 200ms no estado atual + fade in 200ms no novo. `exit(game)`: disparar fade out. `enter(game)`: comecar opacidade 0, animar para 1 em 200ms.
- **Entrada:** TASK-04.10
- **Saída:** Transicoes suaves entre estados
- **Critério de Aceite:** Mudar Menu→Play mostra transicao de fade perceptivel
- **Depende de:** TASK-04.10
- **Esforço:** M
