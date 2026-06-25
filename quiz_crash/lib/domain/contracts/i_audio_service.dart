/// Contrato para reprodução de áudio e efeitos sonoros do jogo.
///
/// Permite que o jogo funcione normalmente mesmo sem arquivos de áudio:
/// a implementação real ([AudioServiceImpl]) envolve toda chamada ao
/// `FlameAudio.play()` / `FlameAudio.bgm` em try/catch — arquivos ausentes
/// apenas geram um log de debug, sem crash. Em testes, [MockAudioService]
/// provê no-ops silenciosos.
///
/// Há duas famílias de som:
///   - **SFX** (efeitos curtos): acerto, erro, explosão, etc.
///   - **BGM** (música de fundo em loop): menu, gameplay, game-over.
///
/// Tudo respeita o estado de [isMuted], persistido entre sessões.
abstract class IAudioService {
  /// Pré-carrega todos os assets de áudio disponíveis (SFX + BGM).
  ///
  /// Deve ser chamado uma vez antes do jogo iniciar. Assets ausentes
  /// são ignorados silenciosamente.
  Future<void> preload();

  // ── SFX ────────────────────────────────────────────────────────────────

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

  /// Som de clique em botões da interface.
  void playButtonClick();

  /// Som de reforço quando a sequência de acertos (streak) sobe de nível.
  void playStreakUp();

  /// Som de power-up (concedido ou ativado).
  void playPowerUp();

  // ── BGM (música de fundo em loop) ────────────────────────────────────────

  /// Inicia (em loop) a música do menu principal.
  void playMenuMusic();

  /// Inicia (em loop) a música de gameplay.
  void playGameplayMusic();

  /// Inicia (em loop) a música de game-over.
  void playGameOverMusic();

  /// Pausa a música de fundo atual (mantém a posição para retomar).
  void pauseMusic();

  /// Retoma a música de fundo pausada.
  void resumeMusic();

  /// Para completamente a música de fundo.
  void stopMusic();

  // ── Mute (persistido) ────────────────────────────────────────────────────

  /// Se o áudio está silenciado no momento.
  bool get isMuted;

  /// Define o estado de mute e persiste a preferência. Silenciar para a
  /// música em andamento; dessilenciar retoma a música contextual atual.
  void setMuted(bool muted);

  /// Alterna o estado de mute e retorna o novo valor.
  bool toggleMuted();
}
