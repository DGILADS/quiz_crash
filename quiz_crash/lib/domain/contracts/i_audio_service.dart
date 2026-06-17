/// Contrato para reprodução de áudio e efeitos sonoros do jogo.
///
/// Permite que o jogo funcione normalmente mesmo sem arquivos de áudio:
/// a implementação real ([AudioServiceImpl]) envolve toda chamada ao
/// `FlameAudio.play()` em try/catch — arquivos `.mp3` ausentes apenas
/// geram um log de debug, sem crash. Em testes, [MockAudioService]
/// provê no-ops silenciosos.
abstract class IAudioService {
  /// Pré-carrega todos os assets de áudio disponíveis.
  ///
  /// Deve ser chamado uma vez antes do jogo iniciar. Assets ausentes
  /// são ignorados silenciosamente.
  Future<void> preload();

  /// Som de feedback para resposta correta.
  void playCorrect();

  /// Som de feedback para resposta errada.
  void playWrong();

  /// Som de explosão quando o meteoro atinge a Terra.
  void playExplosion();

  /// Som de fim de jogo (game over).
  void playGameOver();

  /// Som ao avançar para a próxima fase.
  void playPhaseUp();

  /// Som de tique-taque durante o aviso de tempo crítico.
  void playTick();
}
