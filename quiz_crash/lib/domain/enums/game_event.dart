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
  error,

  /// Inicia uma nova partida direto, sem passar pelo menu.
  /// Emitido pelo botão "Jogar Novamente" na [GameOverScreen] para que o
  /// jogador entre em jogo imediatamente após um game over.
  startPlay,

  /// Carregamento concluído e o jogo deve começar a jogar.
  /// Emitido por [LoadingState] quando [LoadingState.playAfterLoad] é
  /// `true` e as perguntas foram carregadas com sucesso — sinaliza que
  /// a máquina de estados pode saltar o [MenuState] e ir direto para
  /// [PlayingState].
  playReady,

  /// Jogador completou todas as fases (3 acertos na fase 5).
  /// Emitido por [PlayingState] quando o jogador atinge o número de
  /// acertos necessário na última fase — encerra a partida com vitória.
  win;
}
