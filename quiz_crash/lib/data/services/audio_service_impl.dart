import 'package:quiz_crash/domain/contracts/i_audio_service.dart';

class AudioServiceImpl implements IAudioService {
  @override
  Future<void> preload() async {}

  @override
  void playCorrect() {}

  @override
  void playWrong() {}

  @override
  void playExplosion() {}

  @override
  void playGameOver() {}

  @override
  void playPhaseUp() {}

  @override
  void playTick() {}
}
