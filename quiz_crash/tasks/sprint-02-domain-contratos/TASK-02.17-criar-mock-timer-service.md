# TASK-02.17: Criar MockTimerService

- **Arquivo(s):** `lib/testing/mock_timer_service.dart`
- **Descrição:** `MockTimerService implements ITimerService`. Aceita configurar `remaining` via setter para testes. `isExpired` respeita setter. `isWarning` respeita setter.
- **Entrada:** TASK-02.11
- **Saída:** Mock que permite controlar o tempo manualmente nos testes
- **Critério de Aceite:** `mock.remaining = 3; mock.isWarning == true`
- **Depende de:** TASK-02.11
- **Esforço:** P
