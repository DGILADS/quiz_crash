# TASK-02.08: Criar entity — Player

- **Arquivo(s):** `lib/domain/entities/player.dart`
- **Descrição:** @freezed: `int score`, `int streak`, `int phase`, `int correctAnswers`, `int wrongAnswers`, `double netCorrect`, `List<QuizResult> history`. Método `addCorrect(QuizResult)`: incrementa score, streak, correctAnswers, netCorrect. Método `addWrong(QuizResult)`: zera streak, incrementa wrongAnswers, decrementa netCorrect. Construtor default: tudo zero.
- **Entrada:** TASK-02.07
- **Saída:** Player entity com lógica de estado
- **Critério de Aceite:** Primeiro acerto: streak=1, correctAnswers=1, netCorrect=1.0. Primeiro erro: streak=0, wrongAnswers=1, netCorrect=-0.5.
- **Depende de:** TASK-02.07
- **Esforço:** M
