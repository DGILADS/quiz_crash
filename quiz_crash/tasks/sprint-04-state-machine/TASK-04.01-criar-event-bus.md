# TASK-04.01: Criar EventBus

- **Arquivo(s):** `lib/core/event_bus.dart`
- **Descrição:** `GameEventBus`: `final _queue = Queue<GameEvent>()`, `void emit(GameEvent event)` → adiciona na fila, `List<GameEvent> drain()` → esvazia e retorna lista, `bool get hasEvents`. Para MVP eventos carregam contexto implicitamente (sem payload).
- **Entrada:** TASK-02.04
- **Saída:** EventBus funcional
- **Critério de Aceite:** `bus.emit(start); bus.drain().contains(start)`. Apos drain(), `bus.hasEvents == false`.
- **Depende de:** TASK-02.04
- **Esforço:** P
