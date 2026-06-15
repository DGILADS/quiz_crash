# TASK-05.02: Integrar meteor no PlayingState

- **Arquivo(s):** `lib/presentation/states/playing_state.dart` (editar)
- **Descrição:** `enter(game)`: criar MeteorComponent, `game.add(meteorComponent)`. Apos resposta correta: remover meteor, recriar com nova pos X aleatoria e speed da fase. Apos resposta errada: `meteorComponent.shake()`. `exit(game)`: remover meteorComponent.
- **Entrada:** TASK-05.01, TASK-04.06
- **Saída:** PlayingState gerencia ciclo de vida do meteoro
- **Critério de Aceite:** Acertar → meteoro some e novo surge. Errar → meteoro treme. GameOver → meteoro removido.
- **Depende de:** TASK-05.01, TASK-04.06
- **Esforço:** M
