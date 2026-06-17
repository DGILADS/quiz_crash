import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Estado de erro — exibido quando a inicialização do jogo falha.
///
/// Alcançado quando [LoadingState] emite [GameEvent.error] (ex: JSON de
/// perguntas vazio, falha ao carregar assets, config inválida). O caso mais
/// comum é usar o locale `en` com `questions_en.json` vazio.
///
/// Consome: [GameEvent.loaded] (retry), [GameEvent.quit].
/// Emite: —
/// Transições: Error → Loading (loaded — tenta recarregar),
///             Error → Menu (quit).
///
/// O overlay de erro exibe a mensagem armazenada em [game.lastErrorMessage]
/// (definida pelo catchError do LoadingState). O botão "Tentar novamente"
/// emite [GameEvent.loaded], que em ErrorState é roteado de volta para
/// [LoadingState] (diferente do comportamento em LoadingState, onde loaded
/// leva ao Menu).
///
/// Side-effects: nenhum — apenas exibe overlay estático.
class ErrorState implements IGameState {
  final String message;

  ErrorState({required this.message});

  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('ErrorState entered: $message');
    game.showOverlay(QuizCrashGame.overlayError);
  }

  @override
  void exit(QuizCrashGame game) {
    game.hideOverlay(QuizCrashGame.overlayError);
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // Aguardando input do jogador; sem atualização por frame.
  }

  @override
  bool canTransitionTo(GameEvent event) {
    // loaded = retry (volta ao LoadingState); quit = voltar ao menu.
    return event == GameEvent.loaded || event == GameEvent.quit;
  }
}
