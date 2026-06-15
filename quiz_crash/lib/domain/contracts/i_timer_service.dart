abstract class ITimerService {
  void reset(double seconds);
  void tick(double dt);
  void pause();
  void resume();
  double get remaining;
  double get limit;
  bool get isExpired;
  bool get isWarning;
}
