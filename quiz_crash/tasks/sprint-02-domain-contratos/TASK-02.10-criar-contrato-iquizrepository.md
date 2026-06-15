# TASK-02.10: Criar contrato — IQuizRepository

- **Arquivo(s):** `lib/domain/contracts/i_quiz_repository.dart`
- **Descrição:** Classe abstrata: `Future<List<Question>> loadQuestions(Locale locale)`, `Question? next(List<Question> pool, int phase, List<String> usedIds)`, `QuizResult checkAnswer(Question question, int selectedIndex, double timeTakenMs)`, `List<Question> shufflePool(List<Question> all)`.
- **Entrada:** TASK-02.05, TASK-02.07
- **Saída:** Interface contratual do repositorio de quiz
- **Critério de Aceite:** Compila como classe abstrata pura
- **Depende de:** TASK-02.05, TASK-02.07
- **Esforço:** P
