# TASK-08.06: Testes unitarios — GameEventBus

- **Arquivo(s):** `test/core/event_bus_test.dart`
- **Descrição:** 4 testes: 1) emit(drain retorna). 2) drain vazio retorna []. 3) hasEvents true apos emit, false apos drain. 4) Multiplos emit → drain retorna todos na ordem.
- **Entrada:** TASK-04.01
- **Saída:** 4 testes verdes
- **Critério de Aceite:** `flutter test test/core/event_bus_test.dart` → 4/4 pass
- **Depende de:** TASK-04.01
- **Esforço:** P
