# TASK-06.08: Integrar overlays no PlayingState

- **Arquivo(s):** `lib/presentation/states/playing_state.dart` (editar)
- **Descrição:** `enter(game)`: `overlays.add('hud')`, `overlays.add('question')`. Apos resposta: `overlays.add('feedback')`, apos 1s remover feedback, mostrar resultado nos botoes, nova pergunta. `exit(game)`: remover 'hud', 'question', 'feedback'.
- **Entrada:** TASK-06.05, TASK-06.06, TASK-06.07, TASK-05.03, TASK-06.01
- **Saída:** PlayingState com HUD completo + perguntas + feedback
- **Critério de Aceite:** Ao entrar: HUD + pergunta visiveis. Ao responder: feedback aparece. Ao sair: todos overlays removidos.
- **Depende de:** TASK-06.05, TASK-06.06, TASK-06.07, TASK-05.03, TASK-06.01
- **Esforço:** M
