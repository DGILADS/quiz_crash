# TASK-08.03: Testes unitarios — ScoreServiceImpl

- **Arquivo(s):** `test/data/services/score_service_impl_test.dart`
- **Descrição:** 7 testes: 1) Streak 0 → multiplier 1.0. 2) Streak 5 → multiplier entre 1.0-5.0. 3) Streak 10 → multiplier 5.0. 4) applyCorrect incrementa score/streak/correctAnswers. 5) applyWrong reseta streak, incrementa wrongAnswers. 6) calculatePoints ratio=1.0. 7) ratio=0.0.
- **Entrada:** TASK-03.03
- **Saída:** 7 testes verdes
- **Critério de Aceite:** `flutter test test/data/services/` → 7/7 pass
- **Depende de:** TASK-03.03
- **Esforço:** M
