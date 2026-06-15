# TASK-08.02: Testes unitarios — TimerServiceImpl

- **Arquivo(s):** `test/data/services/timer_service_impl_test.dart`
- **Descrição:** 6 testes: 1) reset/tick/remaining. 2) tick ate expirar. 3) pause congela. 4) resume descongela. 5) remaining nunca < 0. 6) isWarning true quando <= 5s.
- **Entrada:** TASK-03.02
- **Saída:** 6 testes verdes
- **Critério de Aceite:** `flutter test test/data/services/timer_service_impl_test.dart` → 6/6 pass
- **Depende de:** TASK-03.02
- **Esforço:** M
