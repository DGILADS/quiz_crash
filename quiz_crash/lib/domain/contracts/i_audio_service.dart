abstract class IAudioService {
  Future<void> preload();
  void playCorrect();
  void playWrong();
  void playExplosion();
  void playGameOver();
  void playPhaseUp();
  void playTick();
}
