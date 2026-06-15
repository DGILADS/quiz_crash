# TASK-03.02: Criar TimerServiceImpl

- **Arquivo(s):** `lib/data/services/timer_service_impl.dart`
- **Descrição:** `TimerServiceImpl implements ITimerService`. `reset(seconds)`: `_elapsed = 0`, `_limit = seconds`, `_paused = false`. `tick(dt)`: se nao pausado, `_elapsed += dt`. `remaining`: `max(0, _limit - _elapsed)`. `isExpired`: `remaining <= 0`. `isWarning`: `remaining <= 5 && > 0`.
- **Entrada:** TASK-02.11
- **Saída:** Implementacao concreta do timer com acumulador _elapsed
- **Critério de Aceite:** `reset(30); tick(5); remaining == 25`. `pause(); tick(10); remaining == 25`. `resume(); tick(5); remaining == 20`.
- **Depende de:** TASK-02.11
- **Esforço:** P
