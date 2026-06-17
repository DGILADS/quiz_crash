import 'dart:collection';

import 'package:quiz_crash/domain/enums/game_event.dart';

/// Barramento de eventos do jogo baseado em fila (FIFO).
///
/// Eventos são emitidos para uma fila FIFO e drenados em lote durante
/// o loop de update do jogo. Isso desacopla os produtores de eventos
/// (estados, handlers de input, listeners de ciclo de vida) do consumidor
/// (a máquina de estados). A ordem FIFO garante que eventos sejam
/// processados na sequência em que ocorreram.
class GameEventBus {
  // Queue (FIFO) — garante ordem cronológica dos eventos pendentes.
  final Queue<GameEvent> _queue = Queue<GameEvent>();

  /// Enfileira [event] para processamento no próximo frame.
  void emit(GameEvent event) {
    _queue.add(event);
  }

  /// Retorna todos os eventos pendentes e esvazia a fila.
  ///
  /// Após chamar [drain], [hasEvents] retorna `false`.
  /// O dreno em lote evita que um evento gerado durante o processamento
  /// seja tratado no mesmo frame, prevenindo loops infinitos.
  List<GameEvent> drain() {
    final events = _queue.toList();
    _queue.clear();
    return events;
  }

  /// Se o barramento possui eventos não processados.
  bool get hasEvents => _queue.isNotEmpty;
}
