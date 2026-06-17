import 'dart:math';

import 'package:quiz_crash/domain/contracts/i_timer_service.dart';

/// Implementação do [ITimerService] com suporte a pause/resume.
///
/// Mantém contagem de tempo decorrido ([_elapsed]) contra um limite
/// ([_limit]). Quando pausado ([_paused] == true), chamadas a [tick]
/// são ignoradas — o tempo "congela". O tempo restante nunca é negativo
/// graças a `max(0, ...)`. [isWarning] dispara nos últimos 5 segundos.
class TimerServiceImpl implements ITimerService {
  double _elapsed = 0;
  double _limit = 0;
  bool _paused = false;

  /// Reinicia o timer com um novo limite em segundos.
  ///
  /// Zera [_elapsed], define [_limit] e garante que o timer não está
  /// pausado. Chamado no início de cada fase.
  @override
  void reset(double seconds) {
    _elapsed = 0;
    _limit = seconds;
    _paused = false;
  }

  /// Avança o timer em [dt] segundos, a menos que esteja pausado.
  ///
  /// Quando [_paused] é true, esta chamada é um no-op — o tempo fica
  /// congelado. O caller (game loop) deve garantir que [dt] seja
  /// razoável (clamping de dt é feito externamente).
  @override
  void tick(double dt) {
    if (!_paused) {
      _elapsed += dt;
    }
  }

  /// Pausa o timer — chamadas subsequentes a [tick] serão ignoradas.
  @override
  void pause() {
    _paused = true;
  }

  /// Retoma o timer — [tick] volta a acumular tempo.
  @override
  void resume() {
    _paused = false;
  }

  /// Tempo restante em segundos, nunca negativo.
  ///
  /// Usa `max(0, ...)` para evitar valores negativos que confundiriam
  /// a UI e a lógica de [isExpired].
  @override
  double get remaining => max(0, _limit - _elapsed);

  /// Limite de tempo configurado para a fase atual.
  @override
  double get limit => _limit;

  /// True quando o tempo restante chegou a zero.
  @override
  bool get isExpired => remaining <= 0;

  /// True nos últimos 5 segundos (exclusive 0), usado para efeito de urgency.
  @override
  bool get isWarning => remaining <= 5 && remaining > 0;
}
