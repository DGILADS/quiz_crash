# TASK-08.01: Testes unitarios — JsonQuizRepository

- **Arquivo(s):** `test/data/repositories/json_quiz_repository_test.dart`
- **Descrição:** 7 testes: 1) loadQuestions(Locale('pt')) >= 30 perguntas. 2) loadQuestions(Locale('en')) vazio. 3) loadQuestions(Locale('xx')) vazio. 4) checkAnswer true para indice correto. 5) checkAnswer false para errado. 6) next() nao retorna pergunta ja usada. 7) shufflePool() retorna todas em ordem diferente.
- **Entrada:** TASK-03.01
- **Saída:** 7 testes verdes
- **Critério de Aceite:** `flutter test test/data/repositories/` → 7/7 pass
- **Depende de:** TASK-03.01
- **Esforço:** M
