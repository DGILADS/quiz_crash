# TASK-05.04: Criar ExplosionComponent

- **Arquivo(s):** `lib/presentation/game/components/explosion_component.dart`
- **Descrição:** `ExplosionComponent extends PositionComponent`. `onLoad()`: size 128x128, anchor.center. Desenhar circulo laranja/vermelho com animacao. `play(Vector2 position)`: this.position = position, animar escala 0.0 a 2.0 em 500ms com fade out. Apos 500ms, `removeFromParent()`.
- **Entrada:** Nenhuma
- **Saída:** Componente de explosao animada
- **Critério de Aceite:** `explosion.play(pos)` → circulo expande e desaparece. Apos 500ms, removido da arvore.
- **Depende de:** Nenhuma
- **Esforço:** M
