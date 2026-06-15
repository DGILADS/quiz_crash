# TASK-08.07: Testes de estado — State Machine

- **Arquivo(s):** `test/presentation/states/state_machine_test.dart`
- **Descrição:** Usar GameContext com mocks. 6 testes: 1) Loading→loaded→Menu. 2) Menu aceita so start/quit. 3) Playing aceita so pause/gameOver. 4) Paused aceita so resume/gameOver/quit. 5) GameOver aceita so restart/quit. 6) Transicao invalida loga warning.
- **Entrada:** TASK-02.16 a TASK-02.18, TASK-04.10, TASK-04.03 a TASK-04.08
- **Saída:** 6 testes verdes
- **Critério de Aceite:** `flutter test test/presentation/states/` → 6/6 pass
- **Depende de:** TASK-02.16, TASK-02.17, TASK-02.18, TASK-04.10
- **Esforço:** G
