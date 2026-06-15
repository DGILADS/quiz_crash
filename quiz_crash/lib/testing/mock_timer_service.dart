import 'package:quiz_crash/domain/contracts/i_timer_service.dart';

class MockTimerService implements ITimerService {
  double _remaining = 0;
  bool _isExpired = false;
  bool _isWarning = false;

  @override
  double get remaining => _remaining;

  set remaining(double value) {
    _remaining = value;
    _isWarning = value <= 5;
  }

  @override
  double get limit => _remaining; // same as remaining for mock

  @override
  bool get isExpired => _isExpired;

  set isExpired(bool value) {
    _isExpired = value;
  }

  @override
  bool get isWarning => _isWarning;

  set isWarning(bool value) {
    _isWarning = value;
  }

  @override
  void reset(double seconds) {
    _remaining = seconds;
    _isExpired = false;
    _isWarning = seconds <= 5;
  }

  @override
  void tick(double dt) {
    _remaining -= dt;
    if (_remaining <= 0) {
      _remaining = 0;
      _isExpired = true;
    }
    _isWarning = _remaining <= 5;
  }

  @override
  void pause() {
    // no-op for mock
  }

  @override
  void resume() {
    // no-op for mock
  }
}
