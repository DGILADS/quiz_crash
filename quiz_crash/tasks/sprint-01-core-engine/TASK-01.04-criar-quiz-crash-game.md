# TASK-01.04: Criar QuizCrashGame (FlameGame vazio)

- **Arquivo(s):** `lib/presentation/game/quiz_crash_game.dart`
- **Descrição:** Criar `QuizCrashGame extends FlameGame`. Sobrescrever `onLoad()`: chamar `super.onLoad()` vazio. Inicializar `camera.viewport = FixedResolutionViewport(resolution)` com GameConstants.
- **Entrada:** TASK-01.01
- **Saída:** FlameGame que renderiza tela preta 800x600
- **Critério de Aceite:** `flutter run` mostra tela preta (não branca). Sem crash.
- **Depende de:** TASK-01.01, TASK-01.03
- **Esforço:** P
