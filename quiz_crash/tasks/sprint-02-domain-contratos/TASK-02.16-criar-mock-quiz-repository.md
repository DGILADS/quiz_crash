# TASK-02.16: Criar MockQuizRepository

- **Arquivo(s):** `lib/testing/mock_quiz_repository.dart`
- **Descrição:** `MockQuizRepository implements IQuizRepository`. `loadQuestions()` retorna lista de 3-5 perguntas hardcoded. `next()` retorna proxima pergunta ciclica. `checkAnswer()` logica real (compara selectedIndex com correctIndex).
- **Entrada:** TASK-02.10
- **Saída:** Mock funcional para testes que nao dependem de JSON
- **Critério de Aceite:** `mock.loadQuestions().length >= 3`
- **Depende de:** TASK-02.10
- **Esforço:** P
