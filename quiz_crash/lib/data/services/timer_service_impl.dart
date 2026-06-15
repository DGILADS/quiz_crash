import 'dart:math';

import 'package:quiz_crash/domain/contracts/i_timer_service.dart';

class TimerServiceImpl implements ITimerService {
  double _elapsed = 0;
  double _limit = 0;
  bool _paused = false;

  @override
  void reset(double seconds) {
    _elapsed = 0;
    _limit = seconds;
    _paused = false;
  }

  @override
  void tick(double dt) {
    if (!_paused) {
      _elapsed += dt;
    }
  }

  @override
  void pause() {
    _paused = true;
  }

  @override
  void resume() {
    _paused = false;
  }

  @override
  double get remaining => max(0, _limit - _elapsed);

  @override
  double get limit => _limit;

  @override
  bool get isExpired => remaining <= 0;

  @override
  bool get isWarning => remaining <= 5 && remaining > 0;
}
