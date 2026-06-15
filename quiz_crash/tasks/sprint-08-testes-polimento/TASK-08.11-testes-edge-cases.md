# TASK-08.11: Edge case tests

- **Arquivo(s):** `test/edge_cases/edge_case_test.dart`
- **Descrição:** 8 testes: 1) dt=0 → timer nao avanca. 2) dt=999999 → clamp evita GameOver instantaneo. 3) Pool vazio → ErrorState. 4) 1 pergunta cicla sem crash. 5) correctIndex invalido ignorado. 6) Fases nao-monotonicas → AssertionError. 7) Tap durante GameOver ignorado. 8) Streak 10 capped.
- **Entrada:** Todas implementacoes
- **Saída:** 8 edge case tests verdes
- **Critério de Aceite:** `flutter test test/edge_cases/` → 8/8 pass
- **Depende de:** TASK-03.01, TASK-03.02, TASK-03.03, TASK-03.04, TASK-03.06
- **Esforço:** M
