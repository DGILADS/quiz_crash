import 'package:quiz_crash/domain/contracts/i_timer_service.dart';

/// Mock do [ITimerService] para testes.
///
/// Hand-written (sem mockito/mocktail). Mantém estado interno de tempo restante,
/// expirado e aviso. O [remaining] é um setter público — o test pode pular
/// o tempo virtual instantaneamente atribuindo um valor (< 0 força expirado).
/// [pause] e [resume] são no-op; para testar freeze do timer, atribua valores
/// diretamente aos setters de [_isExpired] e [_isWarning].
class MockTimerService implements ITimerService {
  double _remaining = 0;
  bool _isExpired = false;
  bool _isWarning = false;

  /// Tempo restante em segundos. Atribuir um valor ≤ 0 força [isExpired].
  @override
  double get remaining => _remaining;

  /// Setter público: atualiza [_remaining] e recalcula [_isWarning].
  set remaining(double value) {
    _remaining = value;
    _isWarning = value <= 5;
  }

  /// Limite de tempo — igual a [remaining] neste mock.
  @override
  double get limit => _remaining; // igual a remaining no mock

  /// Se o tempo expirou. Setter público para forçar expiração nos testes.
  @override
  bool get isExpired => _isExpired;

  set isExpired(bool value) {
    _isExpired = value;
  }

  /// Se o tempo está na zona de aviso (≤ 5s). Setter público para testes.
  @override
  bool get isWarning => _isWarning;

  set isWarning(bool value) {
    _isWarning = value;
  }

  /// Reinicia o timer com [seconds] segundos.
  ///
  /// Zera a flag de expirado e recalcula [_isWarning].
  @override
  void reset(double seconds) {
    _remaining = seconds;
    _isExpired = false;
    _isWarning = seconds <= 5;
  }

  /// Avança o tempo virtual em [dt] segundos.
  ///
  /// Decrementa [_remaining]; se chegar a ≤ 0, fixa em 0 e ativa [_isExpired].
  /// Para acelerar drasticamente o teste, chame `remaining = 0.1` e depois
  /// `tick(0.2)` para disparar expiração.
  @override
  void tick(double dt) {
    _remaining -= dt;
    if (_remaining <= 0) {
      _remaining = 0;
      _isExpired = true;
    }
    _isWarning = _remaining <= 5;
  }

  /// Pausa o timer — no-op neste mock.
  @override
  void pause() {
    // no-op no mock
  }

  /// Retoma o timer — no-op neste mock.
  @override
  void resume() {
    // no-op no mock
  }
}
