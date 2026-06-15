# TASK-05.07: Integrar particulas no acerto/erro

- **Arquivo(s):** `lib/presentation/states/playing_state.dart` (editar)
- **Descrição:** Apos resposta correta: `particleComponent.burst(position, 8, Colors.green)`. Apos errada: `particleComponent.burst(position, 4, Colors.red)`. Adicionar ParticleComponent permanente no enter do PlayingState.
- **Entrada:** TASK-05.06, TASK-05.03
- **Saída:** Feedback visual de particulas ao responder
- **Critério de Aceite:** Acertar → particulas verdes. Errar → vermelhas.
- **Depende de:** TASK-05.06, TASK-05.03
- **Esforço:** P
