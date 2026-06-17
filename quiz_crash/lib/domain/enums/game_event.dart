/// Eventos que trafegam pela fila FIFO do [GameEventBus].
///
/// Cada estado do jogo ([IGameState]) declara quais eventos aceita.
/// Componentes, telas e overlays emitem eventos; o game loop os consome
/// um por frame, delegando ao estado atual via [IGameState.onEvent].
enum GameEvent {
  /// Perguntas carregadas com sucesso.
  /// Emitido por [LoadingState] ao concluir o carregamento dos dados.
  loaded,

  /// Partida iniciada pelo jogador.
  /// Emitido pelo botão "JOGAR" na [MenuScreen].
  start,

  /// Jogo pausado (via botão de pausa ou evento do sistema).
  /// Emitido por [InputHandler] ao detectar toque no botão de pausa.
  pause,

  /// Jogo retomado após pausa.
  /// Emitido pelo botão "Continuar" no [PauseOverlay].
  resume,

  /// Fim de jogo (tempo esgotado ou colisão com meteoro).
  /// Emitido por [PlayingState] (timeout) ou [MeteorComponent] (colisão).
  gameOver,

  /// Reiniciar partida após game over.
  /// Emitido pelo botão "Jogar Novamente" na [GameOverScreen].
  restart,

  /// Sair da tela atual e voltar ao menu principal.
  /// Emitido pelos botões "Sair", "Voltar" ou "Menu" em overlays/telas.
  quit,

  /// Jogador selecionou uma alternativa de resposta.
  /// Emitido por [InputHandler] ao detectar toque em uma opção de resposta.
  answerSelected,

  /// Jogador avançou para a próxima fase de dificuldade.
  /// Emitido por [PlayingState] quando netCorrect atinge o mínimo da fase atual.
  phaseUp,

  /// Erro durante o carregamento dos dados do jogo.
  /// Emitido por [LoadingState] quando o carregamento das perguntas falha.
  error;
}
