# TASK-04.12: Verificar baseline — State Machine navega sem crash

- **Arquivo(s):** Nenhum (verificacao)
- **Descrição:** Iniciar app, verificar log: "LoadingState entered" → "MenuState entered". Simular eventos: start → Playing, pause → Paused, resume → Playing, gameOver → GameOver. Tentar transicoes invalidas → log warning, sem crash.
- **Entrada:** TASK-04.10, TASK-04.11
- **Saída:** Navegacao completa entre estados via eventos
- **Critério de Aceite:** Todas as transicoes validas funcionam. Invalidas ignoradas (log, sem crash).
- **Depende de:** TASK-04.10, TASK-04.11
- **Esforço:** P
