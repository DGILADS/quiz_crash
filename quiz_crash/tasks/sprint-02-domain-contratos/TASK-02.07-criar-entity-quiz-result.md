# TASK-02.07: Criar entity — QuizResult

- **Arquivo(s):** `lib/domain/entities/quiz_result.dart`
- **Descrição:** Classe Dart pura. Campos: `String questionId`, `int selectedIndex`, `bool isCorrect`, `double timeTakenMs`. Construtor posicional. Método `toJson()` para serialização.
- **Entrada:** Nenhuma
- **Saída:** Entidade QuizResult
- **Critério de Aceite:** `QuizResult("q1", 2, true, 1500).isCorrect == true`
- **Depende de:** Nenhuma
- **Esforço:** P
