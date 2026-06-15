# TASK-08.05: Testes unitarios — InputHandler

- **Arquivo(s):** `test/presentation/game/input_handler_test.dart`
- **Descrição:** 4 testes: 1) onTapAnswer(0) → pendingAnswerIndex == 0. 2) Dois taps < 300ms → segundo ignorado. 3) Tap apos 400ms → processado. 4) onTapPause debounce 500ms.
- **Entrada:** TASK-04.09
- **Saída:** 4 testes verdes
- **Critério de Aceite:** `flutter test test/presentation/game/input_handler_test.dart` → 4/4 pass
- **Depende de:** TASK-04.09
- **Esforço:** M
