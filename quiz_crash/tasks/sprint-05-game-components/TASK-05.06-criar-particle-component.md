# TASK-05.06: Criar ParticleComponent

- **Arquivo(s):** `lib/presentation/game/components/particle_component.dart`
- **Descrição:** `ParticleComponent extends PositionComponent`. `onLoad()`: tamanho 8x8, cor verde. `burst(Vector2 origin, int count, Color color)`: criar count particulas filhas com velocidades aleatorias. Cada particula: `update(dt)` move e reduz alpha. Apos 600ms, remover todas.
- **Entrada:** Nenhuma
- **Saída:** Sistema simples de particulas para feedback visual
- **Critério de Aceite:** `particle.burst(pos, 10, Colors.green)` → 10 particulas voam e desaparecem
- **Depende de:** Nenhuma
- **Esforço:** M
