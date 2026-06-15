# TASK-03.01: Criar JsonQuizRepository

- **Arquivo(s):** `lib/data/repositories/json_quiz_repository.dart`
- **Descrição:** `JsonQuizRepository implements IQuizRepository`. `loadQuestions(Locale)` carrega asset `data/questions_${locale.languageCode}.json`. Se array vazio, loga warning. Valida cada pergunta: answers.length==4, correctIndex 0-3. Ignora perguntas invalidas. `next(pool, phase, usedIds)`: filtra nao usadas, filtra por dificuldade da fase. `checkAnswer(...)`: logica real. `shufflePool(...)`: Fisher-Yates shuffle.
- **Entrada:** TASK-02.10, TASK-00.05
- **Saída:** Repositorio que carrega questions_pt.json
- **Critério de Aceite:** `repo.loadQuestions(Locale('pt'))` retorna 30 perguntas. `repo.loadQuestions(Locale('en'))` retorna vazio (sem crash). Pergunta com correctIndex=5 ignorada (log).
- **Depende de:** TASK-02.10, TASK-00.05, TASK-00.06
- **Esforço:** M
