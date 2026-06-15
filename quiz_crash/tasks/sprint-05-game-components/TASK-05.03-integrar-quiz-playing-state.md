# TASK-05.03: Integrar QuizService no PlayingState

- **Arquivo(s):** `lib/presentation/states/playing_state.dart` (editar)
- **Descrição:** No `enter`: carregar questionPool embaralhado, carregar primeira pergunta. No `update`: se `inputHandler.pendingAnswerIndex != null`: chamar `checkAnswer()`, se correto → applyCorrect, reset meteoro, next pergunta. Se errado → applyWrong, shake meteoro, penalidade timer (-3s). Verificar `shouldLevelUp`.
- **Entrada:** TASK-03.01, TASK-03.03, TASK-03.04, TASK-04.06
- **Saída:** PlayingState com ciclo completo de pergunta/resposta
- **Critério de Aceite:** Resposta → score atualiza. Acerto → streak aumenta, nova pergunta. Erro → streak reseta, timer -3s.
- **Depende de:** TASK-03.01, TASK-03.03, TASK-03.04, TASK-04.06
- **Esforço:** G
