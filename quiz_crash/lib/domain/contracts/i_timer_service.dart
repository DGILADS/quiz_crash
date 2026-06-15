abstract class ITimerService {
  void reset(double seconds);
  void tick(double dt);
  void pause();
  void resume();
  double get remaining;
  bool get isExpired;
  bool get isWarning;
}
