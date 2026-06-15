# TASK-08.10: Teste de integracao — Fluxo completo

- **Arquivo(s):** `test/integration/game_flow_test.dart`
- **Descrição:** Usar flame_test + mocks. 3 cenarios: 1) Menu→Play→acertar3→errar1→timer expira→GameOver→Menu. 2) Play→Pause→Resume→GameOver. 3) Loading falha→Error→retry→Menu. Verificar score/streak/fase.
- **Entrada:** Todos os mocks e implementacoes
- **Saída:** 3 cenarios de integracao verdes
- **Critério de Aceite:** Score > 0, streak final = 0, fase >= 2. Pause congela timer.
- **Depende de:** TASK-02.16 a TASK-02.18, TASK-04.10, TASK-07.08
- **Esforço:** G
