import 'package:quiz_crash/domain/contracts/i_audio_service.dart';

/// Mock do [IAudioService] para testes — todas as operações são no-op.
///
/// Hand-written (sem mockito/mocktail). O áudio no jogo real é opcional
/// (tratado com try/catch), então este mock apenas suprime chamadas de som
/// sem efeito colateral. Nenhum campo público: se o test precisar verificar
/// quais métodos foram chamados, crie flags booleanas em uma subclasse.
class MockAudioService implements IAudioService {
  /// Pré-carrega assets de áudio — no-op neste mock.
  @override
  Future<void> preload() async {}

  /// Som de resposta correta — no-op.
  @override
  void playCorrect() {}

  /// Som de resposta errada — no-op.
  @override
  void playWrong() {}

  /// Som de explosão do meteoro — no-op.
  @override
  void playExplosion() {}

  /// Som de game over — no-op.
  @override
  void playGameOver() {}

  /// Som de avanço de fase — no-op.
  @override
  void playPhaseUp() {}

  /// Som de tick do temporizador — no-op.
  @override
  void playTick() {}
}
