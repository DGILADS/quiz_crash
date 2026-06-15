# TASK-05.01: Criar MeteorComponent

- **Arquivo(s):** `lib/presentation/game/components/meteor_component.dart`
- **Descrição:** `MeteorComponent extends PositionComponent with HasGameRef<QuizCrashGame>`. Campos: `final Meteor meteor`. `onLoad()`: size = meteorWidth/Height, anchor.center, desenhar circulo cinza. `update(dt)`: se nao pausado, `meteor.y += meteor.speed * dt`, se `y >= earthY - 30` → `hasCollided = true`, `emit(GameEvent.gameOver)`. Metodo `reset(x, speed, phase)`. Metodo `shake()`: offset aleatorio por 300ms.
- **Entrada:** TASK-02.06, TASK-01.01
- **Saída:** Componente que renderiza meteoro caindo
- **Critério de Aceite:** Meteoro visivel descendo. Ao atingir a Terra, emite GameEvent.gameOver.
- **Depende de:** TASK-02.06, TASK-01.01, TASK-04.10
- **Esforço:** M
