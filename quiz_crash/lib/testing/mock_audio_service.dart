import 'package:quiz_crash/domain/contracts/i_audio_service.dart';

/// Mock do [IAudioService] para testes — todas as operações são no-op.
///
/// Hand-written (sem mockito/mocktail). O áudio no jogo real é opcional
/// (tratado com try/catch), então este mock apenas suprime chamadas de som
/// sem efeito colateral. O estado de mute é mantido em memória para que
/// [setMuted]/[toggleMuted] tenham comportamento consistente em testes.
class MockAudioService implements IAudioService {
  bool _muted = false;

  /// Pré-carrega assets de áudio — no-op neste mock.
  @override
  Future<void> preload() async {}

  // ── SFX ──────────────────────────────────────────────────────────────────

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

  @override
  void playButtonClick() {}

  @override
  void playStreakUp() {}

  @override
  void playPowerUp() {}

  // ── BGM ──────────────────────────────────────────────────────────────────

  @override
  void playMenuMusic() {}

  @override
  void playGameplayMusic() {}

  @override
  void playGameOverMusic() {}

  @override
  void pauseMusic() {}

  @override
  void resumeMusic() {}

  @override
  void stopMusic() {}

  // ── Mute ──────────────────────────────────────────────────────────────────

  @override
  bool get isMuted => _muted;

  @override
  void setMuted(bool muted) => _muted = muted;

  @override
  bool toggleMuted() {
    _muted = !_muted;
    return _muted;
  }
}
