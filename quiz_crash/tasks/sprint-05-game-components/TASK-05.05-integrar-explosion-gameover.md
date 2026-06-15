# TASK-05.05: Integrar ExplosionComponent no GameOver

- **Arquivo(s):** `lib/presentation/states/game_over_state.dart` (editar)
- **Descrição:** `enter(game)`: pegar posicao do meteorComponent, criar ExplosionComponent nessa posicao, `game.add(explosion)`, chamar `explosion.play(meteorPosition)`, tocar `audioService.playExplosion()`.
- **Entrada:** TASK-05.04, TASK-04.08
- **Saída:** Animacao de explosao ao entrar em GameOver
- **Critério de Aceite:** Ao mudar para GameOver, explosao aparece na posicao do meteoro
- **Depende de:** TASK-05.04, TASK-04.08
- **Esforço:** P
