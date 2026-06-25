import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Estado do menu principal — ponto de entrada após carregamento bem-sucedido.
///
/// Exibe o overlay [MenuScreen] com os botões "JOGAR" e "SAIR".
///
/// Consome: [GameEvent.start], [GameEvent.quit].
/// Emite: —
/// Transições: Menu → Playing (start), Menu → saída do app (quit).
///
/// Este estado é reutilizado como destino de [GameEvent.quit] a partir de
/// [PausedState], [GameOverState] e [ErrorState], funcionando como um hub
/// central de retorno ao menu.
class MenuState implements IGameState {
  @override
  void enter(QuizCrashGame game) {
    // Garante que overlays de perfil/login abertos durante navegação
    // sejam removidos ao retornar ao menu (ex: "JOGAR SEM CONTA" no
    // login não fecha o perfil que o antecedeu).
    game.hideOverlay(QuizCrashGame.overlayProfile);
    game.hideOverlay(QuizCrashGame.overlayLogin);
    game.showOverlay(QuizCrashGame.overlayMenu);

    // Trilha do menu — em loop, troca automaticamente ao iniciar a partida.
    game.context?.audioService.playMenuMusic();
  }

  @override
  void exit(QuizCrashGame game) {
    game.hideOverlay(QuizCrashGame.overlayMenu);
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // Aguardando input do jogador; sem atualização por frame.
  }

  @override
  bool canTransitionTo(GameEvent event) {
    // O menu aceita iniciar partida ou sair do aplicativo.
    return event == GameEvent.start || event == GameEvent.quit;
  }
}
